import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/card.dart' as model;
import '../core/scan_parser.dart';
import '../core/tcgdex_client.dart';

class ScanService {
  final TcgdexClient catalog;
  final ScanParser parser;
  final TextRecognizer recognizer;
  ScanService(this.catalog, {ScanParser? parser, TextRecognizer? recognizer})
    : parser = parser ?? ScanParser(),
      recognizer =
          recognizer ?? TextRecognizer(script: TextRecognitionScript.latin);

  Future<List<model.Card>> identify(String path) async {
    final text = await recognizer.processImage(InputImage.fromFilePath(path));
    final lines = [
      for (final block in text.blocks)
        for (final line in block.lines)
          OcrLine(
            line.text,
            left: line.boundingBox.left,
            top: line.boundingBox.top,
            right: line.boundingBox.right,
            bottom: line.boundingBox.bottom,
          ),
    ];
    return searchCandidates(parser.parse(lines));
  }

  Future<List<model.Card>> searchCandidates(ParsedCardText parsed) async {
    var cards = await catalog.search(name: parsed.name, number: parsed.number);
    if (cards.isEmpty && parsed.name != null && parsed.number != null) {
      cards = await catalog.search(name: parsed.name);
    }
    if (cards.isEmpty && parsed.number != null && parsed.name != null) {
      cards = await catalog.search(number: parsed.number);
    }
    if (parsed.total != null && cards.isNotEmpty) {
      try {
        cards = await catalog.withSetCounts(cards);
      } on CatalogException {
        // El escaneo sigue disponible si no se puede cargar el catálogo.
      }
    }
    return parser.rank(parsed, cards);
  }

  Future<void> close() => recognizer.close();
}

class ScannerPage extends StatefulWidget {
  final TcgdexClient catalog;
  final Future<void> Function(List<model.Card>) onCandidates;
  final bool initializeCamera;
  const ScannerPage({
    super.key,
    required this.catalog,
    required this.onCandidates,
    this.initializeCamera = true,
  });
  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> with WidgetsBindingObserver {
  CameraController? _camera;
  ScanService? _scanner;
  bool _busy = false;
  String? _message;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.initializeCamera) _openCamera();
  }

  Future<void> _openCamera() async {
    final generation = ++_generation;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('NoCamera', 'No hay cámara disponible.');
      }
      final selected =
          cameras
              .where((c) => c.lensDirection == CameraLensDirection.back)
              .firstOrNull ??
          cameras.first;
      final controller = CameraController(
        selected,
        ResolutionPreset.high,
        enableAudio: false,
      );
      try {
        await controller.initialize();
      } catch (_) {
        await controller.dispose();
        rethrow;
      }
      if (!mounted || generation != _generation) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _message = null;
      });
    } on Exception catch (e) {
      if (!mounted || generation != _generation) return;
      final denied =
          e is CameraException && e.code.startsWith('CameraAccessDenied');
      setState(
        () => _message = denied
            ? 'Permiso de cámara denegado. Puedes usar la galería o buscar manualmente.'
            : 'No se pudo abrir la cámara. Usa la galería o la búsqueda manual.',
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.initializeCamera) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _generation++;
      final old = _camera;
      _camera = null;
      old?.dispose();
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed && _camera == null) {
      _openCamera();
    }
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    _camera?.dispose();
    _scanner?.close();
    super.dispose();
  }

  Future<void> _deliver(List<model.Card> cards) async {
    if (!mounted) return;
    if (cards.isEmpty) {
      setState(
        () => _message =
            'No se encontraron cartas. Prueba otra foto o la búsqueda manual.',
      );
    } else {
      await widget.onCandidates(cards.take(50).toList());
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } on CatalogException catch (e) {
      if (mounted) setState(() => _message = e.toString());
    } on Exception {
      if (mounted) {
        setState(
          () => _message = 'No se pudo procesar la imagen. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _identify(XFile file) async {
    _scanner ??= ScanService(widget.catalog);
    await _deliver(await _scanner!.identify(file.path));
  }

  void _capture() => _run(() async {
    final controller = _camera;
    final file = controller != null && controller.value.isInitialized
        ? await controller.takePicture()
        : await ImagePicker().pickImage(source: ImageSource.camera);
    if (file != null) await _identify(file);
  });

  void _gallery() => _run(() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (file != null) await _identify(file);
  });

  Future<void> _manual() async {
    var name = '';
    var number = '';
    final query = await showDialog<(String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buscar carta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: (value) => name = value,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              onChanged: (value) => number = value,
              decoration: const InputDecoration(
                labelText: 'Número de colección',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (name, number)),
            child: const Text('Buscar'),
          ),
        ],
      ),
    );
    if (query != null && mounted) {
      _run(
        () async => _deliver(
          await widget.catalog.search(name: query.$1, number: query.$2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear carta')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (camera != null && camera.value.isInitialized)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: CameraPreview(camera),
                        ),
                      )
                    else
                      const Center(
                        child: Icon(Icons.photo_camera_outlined, size: 72),
                      ),
                    IgnorePointer(
                      child: FractionallySizedBox(
                        widthFactor: .72,
                        child: AspectRatio(
                          aspectRatio: 0.714,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xffefb52e),
                                width: 3,
                              ),
                              borderRadius: BorderRadius.all(
                                Radius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_busy) const LinearProgressIndicator(),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_message!, textAlign: TextAlign.center),
              ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('Encuadra la carta completa para leer su texto.'),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _busy ? null : _capture,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Fotografiar'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _gallery,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galería'),
                ),
                TextButton(
                  onPressed: _busy ? null : _manual,
                  child: const Text('Buscar manualmente'),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
