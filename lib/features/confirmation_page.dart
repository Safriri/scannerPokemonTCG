import 'package:material_ui/material_ui.dart';

import '../core/card.dart' as model;
import '../core/tcgdex_client.dart';

typedef ConfirmedCard = ({model.Card card, model.CardVariant variant});

String variantLabel(model.CardVariant variant) => switch (variant) {
  model.CardVariant.normal => 'Normal',
  model.CardVariant.holo => 'Holo',
  model.CardVariant.reverse => 'Reverse',
};

class CardImage extends StatelessWidget {
  final String? image;
  final double width, height;
  const CardImage({
    super.key,
    required this.image,
    this.width = 52,
    this.height = 72,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: image == null
        ? const Icon(Icons.style_outlined)
        : Image.network(
            '$image/low.webp',
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(Icons.style_outlined),
          ),
  );
}

class ConfirmationPage extends StatelessWidget {
  final List<model.Card> cards;
  final TcgdexClient catalog;
  final ValueChanged<ConfirmedCard> onConfirmed;
  const ConfirmationPage({
    super.key,
    required this.cards,
    required this.catalog,
    required this.onConfirmed,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Confirmar carta')),
    body: ListView.builder(
      itemCount: cards.length,
      itemBuilder: (_, index) => _CandidateTile(
        key: ValueKey(cards[index].id),
        brief: cards[index],
        catalog: catalog,
        onConfirmed: onConfirmed,
      ),
    ),
  );
}

class _CandidateTile extends StatefulWidget {
  final model.Card brief;
  final TcgdexClient catalog;
  final ValueChanged<ConfirmedCard> onConfirmed;
  const _CandidateTile({
    super.key,
    required this.brief,
    required this.catalog,
    required this.onConfirmed,
  });
  @override
  State<_CandidateTile> createState() => _CandidateTileState();
}

class _CandidateTileState extends State<_CandidateTile> {
  late Future<model.Card> detail = widget.catalog.detail(widget.brief.id);
  @override
  Widget build(BuildContext context) => FutureBuilder<model.Card>(
    future: detail,
    builder: (context, snapshot) {
      final card = snapshot.data ?? widget.brief;
      return ListTile(
        leading: CardImage(image: card.image),
        title: Text(card.name),
        subtitle: Text(
          snapshot.hasError
              ? 'No se pudo cargar el detalle'
              : snapshot.hasData
              ? '${card.setName} · ${card.localId}'
              : 'Número ${card.localId} · Cargando expansión',
        ),
        trailing: snapshot.hasError
            ? IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Reintentar',
                onPressed: () => setState(
                  () => detail = widget.catalog.detail(
                    widget.brief.id,
                    refresh: true,
                  ),
                ),
              )
            : null,
        onTap: snapshot.hasData ? () => _choose(card) : null,
      );
    },
  );

  Future<void> _choose(model.Card card) async {
    final variants = model.CardVariant.values
        .where((v) => card.variants[v.name] == true)
        .toList();
    if (variants.isEmpty) variants.add(model.CardVariant.normal);
    var selected = variants.first;
    final result = await showModalBottomSheet<model.CardVariant>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CardImage(image: card.image, width: 110, height: 150),
                Text(card.name, style: Theme.of(context).textTheme.titleLarge),
                Text('${card.setName} · ${card.localId}'),
                DropdownButton<model.CardVariant>(
                  value: selected,
                  isExpanded: true,
                  items: [
                    for (final v in variants)
                      DropdownMenuItem(value: v, child: Text(variantLabel(v))),
                  ],
                  onChanged: (v) {
                    if (v != null) setSheetState(() => selected = v);
                  },
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, selected),
                  child: const Text('Confirmar carta'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result != null && mounted) {
      widget.onConfirmed((card: card, variant: result));
    }
  }
}
