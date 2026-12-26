import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/grading.dart';
import '../core/photo_processing.dart';

class GradingPage extends StatefulWidget {
  const GradingPage({super.key});
  @override
  State<GradingPage> createState() => _GradingPageState();
}

class _FaceState {
  ProcessedPhoto? photo;
  Centering? borders;
  DefectLevel corners = DefectLevel.none,
      edges = DefectLevel.none,
      surface = DefectLevel.none;
  bool reviewed = false;
  FaceAssessment get assessment => FaceAssessment(
    centering: borders,
    corners: corners,
    edges: edges,
    surface: surface,
  );
}

class _GradingPageState extends State<GradingPage> {
  final faces = [_FaceState(), _FaceState()];
  bool busy = false;

  Future<void> selectPhoto(int index) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    setState(() => busy = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        requestFullMetadata: false,
      );
      if (picked == null) return;
      final prepared = await compute(preparePhoto, await picked.readAsBytes());
      if (!mounted) return;
      final processed = await Navigator.of(context).push<ProcessedPhoto>(
        MaterialPageRoute(builder: (_) => CropPhotoPage(photo: prepared)),
      );
      if (processed != null && mounted) {
        setState(() {
          final face = faces[index];
          face.photo = processed;
          face.borders = processed.suggested;
          face.corners = face.edges = face.surface = DefectLevel.none;
          face.reviewed = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo leer la foto. Inténtalo de nuevo.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void showCrop(Uint8List bytes, String label) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: Image.memory(bytes, fit: BoxFit.contain),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget defectControl(
    String label,
    String guide,
    DefectLevel value,
    ValueChanged<DefectLevel> onChanged,
    List<Uint8List> crops,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.titleMedium),
      Text(guide),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < crops.length; i++)
            InkWell(
              onTap: () => showCrop(crops[i], label),
              child: Image.memory(
                crops[i],
                width: 68,
                height: 68,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
      DropdownButton<DefectLevel>(
        value: value,
        isExpanded: true,
        items: [
          for (final level in DefectLevel.values)
            DropdownMenuItem(value: level, child: Text(levelLabel(level))),
        ],
        onChanged: (v) {
          if (v != null) setState(() => onChanged(v));
        },
      ),
    ],
  );

  Widget facePanel(int index) {
    final face = faces[index], photo = face.photo;
    final label = index == 0 ? 'Frente' : 'Dorso';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleLarge),
            OutlinedButton.icon(
              onPressed: busy ? null : () => selectPhoto(index),
              icon: const Icon(Icons.camera_alt),
              label: Text(
                photo == null
                    ? 'Añadir foto del ${label.toLowerCase()}'
                    : 'Cambiar foto',
              ),
            ),
            if (photo != null) ...[
              if (face.borders != null)
                BorderEditor(
                  image: photo.preview,
                  value: face.borders!,
                  onChanged: (v) => setState(() {
                    face.borders = v;
                    face.reviewed = false;
                  }),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sin bordes medibles'),
                subtitle: const Text(
                  'Para cartas de arte completo o sin borde visible.',
                ),
                value: face.borders == null,
                onChanged: (v) => setState(() {
                  face.borders = v
                      ? null
                      : (photo.suggested ??
                            (left: .06, right: .06, top: .05, bottom: .05));
                  face.reviewed = false;
                }),
              ),
              if (face.borders != null)
                Text(
                  'Centrado máximo ${centeringPercent(face.borders!).toStringAsFixed(1)} / ${(100 - centeringPercent(face.borders!)).toStringAsFixed(1)}. Ajusta las líneas al borde interior.',
                ),
              defectControl(
                'Esquinas',
                'Busca blanqueamiento, redondeo o golpes.',
                face.corners,
                (v) {
                  face.corners = v;
                  face.reviewed = false;
                },
                photo.corners,
              ),
              defectControl(
                'Bordes',
                'Busca desconchados o desgaste en el canto.',
                face.edges,
                (v) {
                  face.edges = v;
                  face.reviewed = false;
                },
                photo.edges,
              ),
              defectControl(
                'Superficie',
                'Busca rayas, manchas, marcas o pliegues.',
                face.surface,
                (v) {
                  face.surface = v;
                  face.reviewed = false;
                },
                [photo.surface],
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('He revisado las líneas y los defectos'),
                value: face.reviewed,
                onChanged: (v) => setState(() => face.reviewed = v == true),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ready = !busy && faces.every((f) => f.photo != null && f.reviewed);
    return Scaffold(
      appBar: AppBar(title: const Text('Estimar estado PSA')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            'Estimación orientativa, sin validez oficial. Fotografía ambas caras sin funda, sobre fondo oscuro y liso, con luz uniforme y sin reflejos.',
          ),
          if (busy) const LinearProgressIndicator(),
          facePanel(0),
          facePanel(1),
          FilledButton(
            onPressed: ready
                ? () {
                    final estimate = GradingCalculator().estimate(
                      faces[0].assessment,
                      faces[1].assessment,
                    );
                    showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                          'Estimación PSA ${estimate.low}–${estimate.high}',
                        ),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Resultado orientativo. PSA determina la nota oficial.',
                              ),
                              for (final reason in estimate.reasons)
                                Text('• $reason'),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Revisar'),
                          ),
                          FilledButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pop(this.context, estimate);
                            },
                            child: const Text('Guardar estimación'),
                          ),
                        ],
                      ),
                    );
                  }
                : null,
            child: const Text('Calcular estimación'),
          ),
        ],
      ),
    );
  }
}

class CropPhotoPage extends StatefulWidget {
  final PreparedPhoto photo;
  const CropPhotoPage({super.key, required this.photo});
  @override
  State<CropPhotoPage> createState() => _CropPhotoPageState();
}

class _CropPhotoPageState extends State<CropPhotoPage> {
  final points = <PhotoPoint>[
    (x: .04, y: .04),
    (x: .96, y: .04),
    (x: .96, y: .96),
    (x: .04, y: .96),
  ];
  bool busy = false;
  String? error;
  Future<void> process() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await compute(processPhoto, (
        bytes: widget.photo.bytes,
        points: [...points],
      ));
      if (!mounted) return;
      if (result.qualityError != null) {
        setState(() => error = result.qualityError);
      } else {
        Navigator.pop(context, result);
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Recorte inválido. Ajusta las cuatro esquinas.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ajustar perspectiva')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Arrastra los cuatro puntos a las esquinas de la carta.'),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: widget.photo.width / widget.photo.height,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth, h = constraints.maxHeight;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Image.memory(
                            widget.photo.bytes,
                            fit: BoxFit.fill,
                          ),
                        ),
                        for (var i = 0; i < 4; i++)
                          Positioned(
                            left: points[i].x * w - 16,
                            top: points[i].y * h - 16,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanUpdate: (d) => setState(() {
                                points[i] = (
                                  x: (points[i].x + d.delta.dx / w)
                                      .clamp(0, 1)
                                      .toDouble(),
                                  y: (points[i].y + d.delta.dy / h)
                                      .clamp(0, 1)
                                      .toDouble(),
                                );
                              }),
                              child: const SizedBox(
                                width: 32,
                                height: 32,
                                child: Icon(
                                  Icons.control_point,
                                  color: Color(0xffffc107),
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (busy) const LinearProgressIndicator(),
          FilledButton(
            onPressed: busy ? null : process,
            child: const Text('Corregir y comprobar foto'),
          ),
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: const Text('Repetir foto'),
          ),
        ],
      ),
    ),
  );
}

class BorderEditor extends StatelessWidget {
  final Uint8List image;
  final Centering value;
  final ValueChanged<Centering> onChanged;
  const BorderEditor({
    super.key,
    required this.image,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Column(
    children: [
      AspectRatio(
        aspectRatio: 630 / 880,
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth, h = c.maxHeight;
            Widget line({
              double? left,
              double? right,
              double? top,
              double? bottom,
              double? width,
              double? height,
            }) => Positioned(
              left: left,
              right: right,
              top: top,
              bottom: bottom,
              width: width,
              height: height,
              child: const ColoredBox(color: Color(0xffffc107)),
            );
            return Stack(
              children: [
                Positioned.fill(child: Image.memory(image, fit: BoxFit.fill)),
                line(left: value.left * w, top: 0, bottom: 0, width: 2),
                line(right: value.right * w, top: 0, bottom: 0, width: 2),
                line(top: value.top * h, left: 0, right: 0, height: 2),
                line(bottom: value.bottom * h, left: 0, right: 0, height: 2),
              ],
            );
          },
        ),
      ),
      for (final (label, current, index) in [
        ('Izquierda', value.left, 0),
        ('Derecha', value.right, 1),
        ('Arriba', value.top, 2),
        ('Abajo', value.bottom, 3),
      ])
        Row(
          children: [
            SizedBox(width: 80, child: Text(label)),
            Expanded(
              child: Slider(
                min: .005,
                max: .25,
                value: current.clamp(.005, .25),
                onChanged: (v) => onChanged((
                  left: index == 0 ? v : value.left,
                  right: index == 1 ? v : value.right,
                  top: index == 2 ? v : value.top,
                  bottom: index == 3 ? v : value.bottom,
                )),
              ),
            ),
          ],
        ),
    ],
  );
}
