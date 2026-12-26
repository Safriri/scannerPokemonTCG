import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:scanner_pokemon_tcg/core/grading.dart';
import 'package:scanner_pokemon_tcg/core/photo_processing.dart';

void main() {
  final calculator = GradingCalculator();
  Centering ratio(double n) =>
      (left: n / 100, right: 1 - n / 100, top: .5, bottom: .5);
  test('Límites de centrado de frente y dorso', () {
    for (final (limit, grade) in [
      (55, 10),
      (60, 9),
      (65, 8),
      (70, 7),
      (80, 6),
      (85, 5),
      (90, 3),
    ]) {
      expect(
        calculator.centeringCap(ratio(limit.toDouble()), back: false),
        grade,
      );
      if (limit < 90) {
        expect(
          calculator.centeringCap(ratio(limit + .1), back: false),
          lessThan(grade),
        );
      }
    }
    expect(calculator.centeringCap(ratio(75), back: true), 10);
    expect(calculator.centeringCap(ratio(75.1), back: true), 9);
    expect(calculator.centeringCap(ratio(90), back: true), 9);
    expect(calculator.centeringCap(ratio(90.1), back: true), 1);
  });
  test('El peor defecto limita el rango y admite bordes no medibles', () {
    final estimate = calculator.estimate(
      const FaceAssessment(surface: DefectLevel.moderate),
      const FaceAssessment(corners: DefectLevel.light),
    );
    expect((estimate.low, estimate.high), (5, 6));
    expect(estimate.reasons, contains('Frente: centrado no medible.'));
    expect(GradeEstimate.fromJson(estimate.toJson()).high, 6);
  });
  test('Calidad rechaza desenfoque y saturación', () {
    final flat = img.Image(width: 100, height: 140);
    img.fill(flat, color: img.ColorRgb8(90, 90, 90));
    expect(checkPhotoQuality(flat), contains('borrosa'));
    final patterned = img.Image(width: 100, height: 140);
    for (final p in patterned) {
      final c = ((p.x ~/ 6 + p.y ~/ 6) % 2 == 0) ? 255 : 40;
      p.r = c;
      p.g = c;
      p.b = c;
    }
    expect(checkPhotoQuality(patterned), contains('saturadas'));
    for (final p in patterned) {
      if (p.r == 255) {
        p.r = 190;
        p.g = 190;
        p.b = 190;
      }
    }
    expect(checkPhotoQuality(patterned), isNull);
  });
  test('Rectificación valida las esquinas y produce una carta', () {
    final source = img.Image(width: 80, height: 100);
    expect(
      () => rectifyCard(source, [(x: 0.0, y: 0.0)]),
      throwsFormatException,
    );
    expect(
      () => rectifyCard(source, [
        (x: 0.0, y: 0.0),
        (x: 1.0, y: 1.0),
        (x: 1.0, y: 0.0),
        (x: 0.0, y: 1.0),
      ]),
      throwsFormatException,
    );
    final result = rectifyCard(source, [
      (x: 0.0, y: 0.0),
      (x: 1.0, y: 0.0),
      (x: 1.0, y: 1.0),
      (x: 0.0, y: 1.0),
    ]);
    expect((result.width, result.height), (630, 880));
  });
}
