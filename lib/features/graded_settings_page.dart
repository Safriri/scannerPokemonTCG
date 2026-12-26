import 'package:material_ui/material_ui.dart';

import '../data/graded_settings.dart';

class GradedSettingsPage extends StatefulWidget {
  const GradedSettingsPage({super.key});
  @override
  State<GradedSettingsPage> createState() => _GradedSettingsPageState();
}

class _GradedSettingsPageState extends State<GradedSettingsPage> {
  final controller = TextEditingController();
  final settings = GradedSettings();
  bool configured = false, busy = true;
  String? message;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final key = await settings.readKey();
      if (mounted) setState(() => configured = key != null && key.isNotEmpty);
    } catch (_) {
      if (mounted) {
        setState(
          () => message = 'No se pudo acceder al almacenamiento seguro.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save({bool remove = false}) async {
    setState(() {
      busy = true;
      message = null;
    });
    try {
      if (remove) {
        await settings.deleteKey();
      } else {
        await settings.saveKey(controller.text);
      }
      controller.clear();
      if (mounted) {
        setState(() {
          configured = !remove;
          message = remove
              ? 'Clave eliminada.'
              : 'Clave guardada en el dispositivo.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => message = 'No se pudo guardar la configuración.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ajustes')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'PokemonPriceTracker',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Text(
          'Introduce tu clave personal para consultar ventas graduadas. El plan gratuito está limitado a 100 créditos diarios para uso personal.',
        ),
        const SizedBox(height: 12),
        Text(configured ? 'Clave configurada' : 'Sin clave configurada'),
        TextField(
          controller: controller,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(labelText: 'Clave de API'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: busy
              ? null
              : () {
                  if (controller.text.trim().isNotEmpty) save();
                },
          child: const Text('Guardar clave'),
        ),
        if (configured)
          TextButton(
            onPressed: busy ? null : () => save(remove: true),
            child: const Text('Eliminar clave'),
          ),
        if (busy) const LinearProgressIndicator(),
        if (message != null) Text(message!),
      ],
    ),
  );
}
