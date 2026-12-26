import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../core/card.dart' as model;
import '../core/graded_prices.dart';
import '../core/grading.dart';
import '../core/pricing.dart';
import '../core/tcgdex_client.dart';
import '../data/graded_settings.dart';
import 'graded_settings_page.dart';

class GradedPricesPanel extends StatefulWidget {
  final model.Card card;
  final model.CardVariant variant;
  final GradeEstimate? estimate;
  final TcgdexClient catalog;
  const GradedPricesPanel({
    super.key,
    required this.card,
    required this.variant,
    required this.estimate,
    required this.catalog,
  });
  @override
  State<GradedPricesPanel> createState() => _GradedPricesPanelState();
}

class _GradedPricesPanelState extends State<GradedPricesPanel> {
  final client = http.Client();
  final cache = PreferencesGradedCache();
  final settings = GradedSettings();
  late final provider = PokemonPriceTracker(client, cache);
  late final exchange = EcbExchangeService(client, cache);
  GradedCandidate? candidate;
  ExchangeRate? rate;
  String? message;
  bool busy = false;

  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final key = await settings.readKey();
      if (key == null || key.isEmpty) {
        throw const GradedPriceException('Añade tu clave en Ajustes.');
      }
      final english = await widget.catalog.detail(
        widget.card.id,
        language: 'en',
      );
      final candidates = await provider.find(english, key);
      if (!mounted) return;
      if (candidates.isEmpty) {
        setState(() {
          candidate = null;
          message = 'Sin datos para esta expansión y número.';
        });
        return;
      }
      final selectedKey = 'graded.selected.${widget.card.id}';
      final saved = await cache.read(selectedKey);
      GradedCandidate? selected;
      for (final c in candidates) {
        if (c.id == saved) selected = c;
      }
      if (!mounted) return;
      selected ??= await showDialog<GradedCandidate>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmar coincidencia'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Carta buscada: ${english.name} · ${english.setName} · ${english.localId}',
                ),
                const Text('Elige solo si coinciden la expansión y el número.'),
                for (final c in candidates)
                  ListTile(
                    title: Text('${c.name} · ${c.number}'),
                    subtitle: Text('${c.setName} · ${c.printing}'),
                    onTap: () => Navigator.pop(context, c),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      );
      if (selected == null || !mounted) return;
      if (saved != selected.id &&
          !sameExpansion(selected.setName, english.setName)) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Revisar expansión'),
            content: Text(
              'Los nombres difieren. Confirma únicamente si ${selected!.setName} corresponde a ${english.setName}.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Confirmar expansión'),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
      }
      await cache.write(selectedKey, selected.id);
      final currentRate = await exchange.getRate();
      if (mounted) {
        setState(() {
          candidate = selected;
          rate = currentRate;
        });
      }
    } on GradedPriceException catch (e) {
      if (mounted) setState(() => message = e.message);
    } on CatalogException catch (e) {
      if (mounted) setState(() => message = e.toString());
    } catch (_) {
      if (mounted) {
        setState(() => message = 'No se pudieron consultar los precios.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  bool get printingMatches {
    final printing = candidate?.printing.toLowerCase() ?? '';
    return switch (widget.variant) {
      model.CardVariant.normal => printing == 'normal',
      model.CardVariant.holo =>
        printing.contains('holo') && !printing.contains('reverse'),
      model.CardVariant.reverse => printing.contains('reverse'),
    };
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Ventas graduadas', style: Theme.of(context).textTheme.titleLarge),
      const Text(
        'eBay mediante PokemonPriceTracker · USD. Solo impresión principal.',
      ),
      Text(
        'Sin gradear · Cardmarket ${formatEuro(PriceComparison.forCard(widget.card, widget.variant).current)}',
      ),
      if (widget.estimate != null && widget.estimate!.high < 8)
        const Text('Para la nota estimada: Sin datos (inferior a 8).'),
      if (candidate != null) ...[
        Text(
          '${candidate!.setName} · ${candidate!.number} · ${candidate!.printing}',
        ),
        if (!printingMatches)
          const Text(
            'La impresión principal puede diferir de esta variante. Sin datos para la variante elegida.',
          ),
        for (final grade in [8, 9, 10])
          Builder(
            builder: (context) {
              final sale = printingMatches ? candidate!.sales[grade] : null;
              final price = sale?.median;
              final count = sale?.count;
              final highlighted =
                  widget.estimate != null &&
                  grade >= widget.estimate!.low &&
                  grade <= widget.estimate!.high;
              return ListTile(
                tileColor: highlighted
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                title: Text('PSA $grade'),
                subtitle: price == null || count == null || count <= 0
                    ? const Text('Sin datos')
                    : Text(
                        '$count ventas · última ${sale!.lastSale == null ? 'sin fecha' : _date(sale.lastSale!)}'
                        '${count < 3 ? ' · Pocas ventas' : ''}',
                      ),
                trailing: price == null || count == null || count <= 0
                    ? null
                    : Text(
                        '${price.toStringAsFixed(2)} USD${rate == null ? '' : '\n≈ ${formatEuro(rate!.toEuro(price))}'}',
                        textAlign: TextAlign.end,
                      ),
              );
            },
          ),
        Text(
          rate == null
              ? 'Tipo de cambio no disponible.'
              : 'Tipo de referencia BCE del ${_date(rate!.date)}.',
        ),
      ],
      if (message != null) Text(message!),
      if (busy) const LinearProgressIndicator(),
      OutlinedButton(
        onPressed: busy ? null : load,
        child: Text(
          candidate == null
              ? 'Consultar ventas'
              : 'Consultar caché o actualizar',
        ),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const GradedSettingsPage()),
        ),
        child: const Text('Ajustes de API'),
      ),
    ],
  );
  String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
