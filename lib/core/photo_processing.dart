import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'grading.dart';

typedef PhotoPoint = ({double x, double y});
typedef PreparedPhoto = ({Uint8List bytes, int width, int height});
typedef ProcessedPhoto = ({
  Uint8List preview,
  List<Uint8List> corners,
  List<Uint8List> edges,
  Uint8List surface,
  Centering? suggested,
  String? qualityError,
});

PreparedPhoto preparePhoto(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Imagen no válida.');
  var image = img.bakeOrientation(decoded);
  if (math.max(image.width, image.height) > 1800) {
    final scale = 1800 / math.max(image.width, image.height);
    image = img.copyResize(
      image,
      width: (image.width * scale).round(),
      height: (image.height * scale).round(),
    );
  }
  return (
    bytes: Uint8List.fromList(img.encodeJpg(image, quality: 92)),
    width: image.width,
    height: image.height,
  );
}

ProcessedPhoto processPhoto(
  ({Uint8List bytes, List<PhotoPoint> points}) input,
) {
  final source = img.decodeImage(input.bytes);
  if (source == null || input.points.length != 4) {
    throw const FormatException('Imagen no válida.');
  }
  final image = rectifyCard(source, input.points);
  final quality = checkPhotoQuality(image);
  final w = image.width, h = image.height;
  Uint8List crop(double x, double y, double width, double height) =>
      Uint8List.fromList(
        img.encodeJpg(
          img.copyCrop(
            image,
            x: (x * w).round(),
            y: (y * h).round(),
            width: math.max(1, (width * w).round()),
            height: math.max(1, (height * h).round()),
          ),
          quality: 88,
        ),
      );
  return (
    preview: Uint8List.fromList(img.encodeJpg(image, quality: 92)),
    corners: [
      crop(0, 0, .19, .14),
      crop(.81, 0, .19, .14),
      crop(.81, .86, .19, .14),
      crop(0, .86, .19, .14),
    ],
    edges: [
      crop(.3, 0, .4, .06),
      crop(.94, .3, .06, .4),
      crop(.3, .94, .4, .06),
      crop(0, .3, .06, .4),
    ],
    surface: crop(.18, .22, .64, .56),
    suggested: suggestBorders(image),
    qualityError: quality,
  );
}

// Projective mapping from the output rectangle to the four user-selected corners.
img.Image rectifyCard(img.Image source, List<PhotoPoint> points) {
  if (points.length != 4) {
    throw const FormatException('Selecciona cuatro esquinas.');
  }
  final p = points
      .map((e) => (x: e.x * (source.width - 1), y: e.y * (source.height - 1)))
      .toList();
  double cross(int i) {
    final a = p[i], b = p[(i + 1) % 4], c = p[(i + 2) % 4];
    return (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x);
  }

  if (p.any((e) => !e.x.isFinite || !e.y.isFinite) ||
      points.any((e) => e.x < 0 || e.x > 1 || e.y < 0 || e.y > 1) ||
      List.generate(4, cross).any((v) => v <= 1)) {
    throw const FormatException(
      'Las esquinas deben formar un rectángulo sin cruzarse.',
    );
  }
  final x0 = p[0].x,
      y0 = p[0].y,
      x1 = p[1].x,
      y1 = p[1].y,
      x2 = p[2].x,
      y2 = p[2].y,
      x3 = p[3].x,
      y3 = p[3].y;
  final dx1 = x1 - x2, dx2 = x3 - x2, dx3 = x0 - x1 + x2 - x3;
  final dy1 = y1 - y2, dy2 = y3 - y2, dy3 = y0 - y1 + y2 - y3;
  final det = dx1 * dy2 - dx2 * dy1;
  if (det.abs() < .000001) throw const FormatException('Recorte inválido.');
  final g = (dx3 * dy2 - dx2 * dy3) / det, h = (dx1 * dy3 - dx3 * dy1) / det;
  final a = x1 - x0 + g * x1,
      b = x3 - x0 + h * x3,
      d = y1 - y0 + g * y1,
      e = y3 - y0 + h * y3;
  final result = img.Image(width: 630, height: 880);
  for (var y = 0; y < result.height; y++) {
    final v = y / (result.height - 1);
    for (var x = 0; x < result.width; x++) {
      final u = x / (result.width - 1), denominator = g * u + h * v + 1;
      final sx = ((a * u + b * v + x0) / denominator)
          .clamp(0, source.width - 1)
          .toDouble();
      final sy = ((d * u + e * v + y0) / denominator)
          .clamp(0, source.height - 1)
          .toDouble();
      final pixel = source.getPixelInterpolate(
        sx,
        sy,
        interpolation: img.Interpolation.linear,
      );
      result.setPixelRgb(x, y, pixel.r, pixel.g, pixel.b);
    }
  }
  return result;
}

String? checkPhotoQuality(img.Image image) {
  double gray(int x, int y) {
    final p = image.getPixel(x, y);
    return .299 * p.r + .587 * p.g + .114 * p.b;
  }

  double sum = 0, square = 0;
  int n = 0, clipped = 0;
  for (var y = 3; y < image.height - 3; y += 3) {
    for (var x = 3; x < image.width - 3; x += 3) {
      final lap =
          4 * gray(x, y) -
          gray(x - 3, y) -
          gray(x + 3, y) -
          gray(x, y - 3) -
          gray(x, y + 3);
      sum += lap;
      square += lap * lap;
      n++;
      final p = image.getPixel(x, y);
      if (p.r >= 250 && p.g >= 250 && p.b >= 250) clipped++;
    }
  }
  if (n == 0 || square / n - (sum / n) * (sum / n) < 35) {
    return 'La foto está borrosa. Repite la foto con buena luz.';
  }
  if (clipped / n > .22) {
    return 'Hay demasiadas zonas blancas saturadas. Evita reflejos y repite la foto.';
  }
  return null;
}

Centering? suggestBorders(img.Image image) {
  double? edge(bool horizontal, bool reverse) {
    final length = horizontal ? image.width : image.height;
    final cross = horizontal ? image.height : image.width;
    double best = 0;
    int bestIndex = 0;
    for (var i = (length * .025).round(); i < (length * .19).round(); i++) {
      final at = reverse ? length - 1 - i : i;
      double diff = 0;
      for (var j = (cross * .25).round(); j < (cross * .75).round(); j += 8) {
        final p = horizontal ? image.getPixel(at, j) : image.getPixel(j, at);
        final q = horizontal
            ? image.getPixel(at + 1, j)
            : image.getPixel(j, at + 1);
        diff += (p.r - q.r).abs() + (p.g - q.g).abs() + (p.b - q.b).abs();
      }
      if (diff > best) {
        best = diff;
        bestIndex = i;
      }
    }
    return best / (cross * .5 / 8) < 30 ? null : bestIndex / length;
  }

  final l = edge(true, false),
      r = edge(true, true),
      t = edge(false, false),
      b = edge(false, true);
  if (l == null || r == null || t == null || b == null) return null;
  return (left: l, right: r, top: t, bottom: b);
}
