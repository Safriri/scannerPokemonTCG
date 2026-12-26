import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

// Original artwork drawn in a unit square, with opaque backgrounds for iOS.
void main() {
  const size = 1024;
  final image = img.Image(width: size, height: size, numChannels: 3);
  bool rounded(
    double x,
    double y,
    double cx,
    double cy,
    double w,
    double h,
    double r,
  ) {
    final dx = (x - cx).abs() - w / 2 + r;
    final dy = (y - cy).abs() - h / 2 + r;
    return math.sqrt(
          math.pow(math.max(dx, 0), 2) + math.pow(math.max(dy, 0), 2),
        ) <=
        r;
  }

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final u = x / size, v = y / size;
      final glow = (1 - math.sqrt(math.pow(u - .25, 2) + math.pow(v - .18, 2)))
          .clamp(0, 1);
      var color = [
        18 + (12 * glow).round(),
        29 + (22 * glow).round(),
        48 + (28 * glow).round(),
      ];
      // The rear card is rotated around its centre.
      final dx = u - .49, dy = v - .49;
      final a = -.20;
      final rx = dx * math.cos(a) + dy * math.sin(a) + .49;
      final ry = -dx * math.sin(a) + dy * math.cos(a) + .49;
      if (rounded(rx, ry, .49, .49, .51, .70, .055)) color = [246, 183, 70];
      if (rounded(rx, ry, .49, .49, .48, .67, .045)) color = [170, 52, 65];
      if (rounded(u, v, .54, .52, .50, .69, .055)) color = [245, 239, 218];
      if (rounded(u, v, .54, .52, .46, .65, .043)) color = [208, 53, 65];
      if (rounded(u, v, .54, .48, .37, .39, .03)) color = [42, 63, 84];
      final radius = math.sqrt(math.pow(u - .54, 2) + math.pow(v - .48, 2));
      if (radius < .142) color = [246, 183, 70];
      if (radius < .117) color = [19, 34, 52];
      if (radius < .073) color = [74, 188, 192];
      if (radius < .039) color = [230, 250, 239];
      if (rounded(u, v, .54, .735, .29, .018, .008) ||
          rounded(u, v, .50, .775, .21, .015, .007)) {
        color = [245, 239, 218];
      }
      image.setPixelRgb(x, y, color[0], color[1], color[2]);
    }
  }
  void save(String path, int width) {
    final resized = width == size
        ? image
        : img.copyResize(image, width: width, height: width);
    File(path).writeAsBytesSync(img.encodePng(resized));
  }

  const android = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };
  for (final entry in android.entries) {
    save(
      'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
      entry.value,
    );
  }
  const dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
  final manifest =
      jsonDecode(File('$dir/Contents.json').readAsStringSync()) as Map;
  final written = <String>{};
  for (final item in manifest['images'] as List) {
    final name = item['filename'] as String?;
    if (name == null || !written.add(name)) continue;
    final width = double.parse((item['size'] as String).split('x').first);
    final scale = double.parse((item['scale'] as String).replaceAll('x', ''));
    save('$dir/$name', (width * scale).round());
  }
}
