import 'package:material_ui/material_ui.dart';

import '../data/library_database.dart';
import '../core/pricing.dart';
import 'confirmation_page.dart';
import 'graded_settings_page.dart';

enum LibrarySort { name, date, price }

double? currentPrice(LibraryItem item) =>
    PriceComparison.forCard(item.card, item.variant).current;

class LibraryPage extends StatefulWidget {
  final LibraryDatabase database;
  final VoidCallback onScan;
  final ValueChanged<LibraryItem>? onOpen;
  const LibraryPage({
    super.key,
    required this.database,
    required this.onScan,
    this.onOpen,
  });
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late final stream = widget.database.watchItems();
  String query = '';
  LibrarySort sort = LibrarySort.name;

  Future<void> _remove(LibraryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar carta'),
        content: Text('¿Eliminar ${item.card.name} de la biblioteca?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.database.removeCard(item.card.id, item.variant);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Mi biblioteca'),
      actions: [
        IconButton(
          tooltip: 'Ajustes',
          icon: const Icon(Icons.settings),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const GradedSettingsPage()),
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: widget.onScan,
      icon: const Icon(Icons.document_scanner),
      label: const Text('Escanear'),
    ),
    body: StreamBuilder<List<LibraryItem>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('No se pudo abrir la biblioteca.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snapshot.data!;
        final items = all
            .where(
              (e) => '${e.card.name} ${e.card.setName} ${e.card.localId}'
                  .toLowerCase()
                  .contains(query.toLowerCase().trim()),
            )
            .toList();
        items.sort(
          (a, b) => switch (sort) {
            LibrarySort.name => a.card.name.compareTo(b.card.name),
            LibrarySort.date => b.addedAt.compareTo(a.addedAt),
            LibrarySort.price => (currentPrice(b) ?? -1).compareTo(
              currentPrice(a) ?? -1,
            ),
          },
        );
        final value = libraryValue(
          all.map((e) => (price: currentPrice(e), quantity: e.quantity)),
        );
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                'Valor de la biblioteca · ${formatEuro(value.total)}${value.missing > 0 ? ' · ${value.missing} sin datos' : ''}',
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Buscar en biblioteca',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => query = v),
              ),
            ),
            Row(
              children: [
                const SizedBox(width: 16),
                const Text('Ordenar por'),
                const SizedBox(width: 12),
                DropdownButton<LibrarySort>(
                  value: sort,
                  items: const [
                    DropdownMenuItem(
                      value: LibrarySort.name,
                      child: Text('Nombre'),
                    ),
                    DropdownMenuItem(
                      value: LibrarySort.date,
                      child: Text('Fecha'),
                    ),
                    DropdownMenuItem(
                      value: LibrarySort.price,
                      child: Text('Precio'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => sort = v);
                  },
                ),
              ],
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        all.isEmpty
                            ? 'Tu biblioteca está vacía. Escanea tu primera carta.'
                            : 'No hay resultados.',
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            mainAxisExtent: 250,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => widget.onOpen?.call(item),
                            child: Column(
                              children: [
                                Expanded(
                                  child: CardImage(
                                    image: item.card.image,
                                    width: 110,
                                    height: 145,
                                  ),
                                ),
                                Text(
                                  item.card.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${variantLabel(item.variant)} · x${item.quantity}',
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(formatEuro(currentPrice(item))),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: 'Eliminar',
                                      onPressed: () => _remove(item),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );
}
