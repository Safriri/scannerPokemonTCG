import 'package:material_ui/material_ui.dart';

import '../core/pricing.dart';
import '../core/grading.dart';
import '../core/tcgdex_client.dart';
import '../data/library_database.dart';
import 'confirmation_page.dart';
import 'grading_page.dart';
import 'graded_prices_panel.dart';

class CardDetailPage extends StatefulWidget {
  final LibraryItem item;
  final LibraryDatabase database;
  final TcgdexClient catalog;
  const CardDetailPage({
    super.key,
    required this.item,
    required this.database,
    required this.catalog,
  });
  @override
  State<CardDetailPage> createState() => _CardDetailPageState();
}

class _CardDetailPageState extends State<CardDetailPage> {
  late var card = widget.item.card;
  late GradeEstimate? estimate = widget.item.estimate;
  bool loading = false;
  String? error;

  Future<void> refresh() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final updated = await widget.catalog.detail(card.id, refresh: true);
      await widget.database.updateCard(updated, widget.item.variant);
      if (mounted) setState(() => card = updated);
    } on CatalogException catch (e) {
      if (mounted) setState(() => error = e.toString());
    } catch (_) {
      if (mounted) setState(() => error = 'No se pudo actualizar la carta.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String comparison(double? difference, double? percent) {
    if (difference == null) return 'Sin datos';
    final sign = difference > 0 ? '+' : '';
    final pct = percent == null
        ? ''
        : ' (${percent > 0 ? '+' : ''}${percent.toStringAsFixed(1)} %)';
    return '$sign${formatEuro(difference)}$pct';
  }

  Future<void> grade() async {
    final result = await Navigator.of(context).push<GradeEstimate>(
      MaterialPageRoute(builder: (_) => const GradingPage()),
    );
    if (result == null || !mounted) return;
    try {
      await widget.database.saveEstimate(card.id, widget.item.variant, result);
      if (mounted) setState(() => estimate = result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar la estimación.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = PriceComparison.forCard(
      card,
      widget.item.variant,
      saved: widget.item.savedPrice,
    );
    final m = p.metrics;
    final date = p.updated?.toLocal();
    return Scaffold(
      appBar: AppBar(title: Text(card.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: CardImage(image: card.image, width: 160, height: 224)),
          Text(
            '${card.setName} · ${card.localId} · ${variantLabel(widget.item.variant)}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          Text(
            'Precios de Cardmarket',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final (label, value) in [
            ('Precio actual', p.current),
            ('Tendencia', m?.trend),
            ('Mínimo', m?.low),
            ('Media 24 h', m?.avg1),
            ('Media 7 días', m?.avg7),
            ('Media 30 días', m?.avg30),
            ('Al guardar', widget.item.savedPrice),
          ])
            ListTile(title: Text(label), trailing: Text(formatEuro(value))),
          ListTile(
            title: const Text('Cambio desde que se guardó'),
            trailing: Text(
              comparison(p.differenceFromSaved, p.percentFromSaved),
            ),
          ),
          ListTile(
            title: const Text('Cambio frente a 30 días'),
            trailing: Text(
              comparison(p.differenceFromMonth, p.percentFromMonth),
            ),
          ),
          if (widget.item.variant.name == 'reverse')
            const Text(
              'El precio reverse depende de los datos por variante que facilite TCGdex.',
            ),
          Text(
            date == null
                ? 'Fecha del dato desconocida'
                : 'Dato actualizado el ${date.day}/${date.month}/${date.year}',
          ),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          FilledButton.icon(
            onPressed: loading ? null : refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualizar precios'),
          ),
          if (loading) const LinearProgressIndicator(),
          const Divider(),
          Text(
            'Estado PSA orientativo',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (estimate != null) ...[
            Text('PSA ${estimate!.low}–${estimate!.high}'),
            for (final reason in estimate!.reasons) Text('• $reason'),
          ],
          OutlinedButton(
            onPressed: grade,
            child: Text(
              estimate == null ? 'Estimar estado' : 'Revisar estimación',
            ),
          ),
          const Divider(),
          GradedPricesPanel(
            card: card,
            variant: widget.item.variant,
            estimate: estimate,
            catalog: widget.catalog,
          ),
        ],
      ),
    );
  }
}
