typedef Centering = ({double left, double right, double top, double bottom});

double _imbalance(double a, double b) =>
    (a + b) <= 0 ? 100 : (a > b ? a : b) / (a + b) * 100;
double centeringPercent(Centering b) {
  final horizontal = _imbalance(b.left, b.right);
  final vertical = _imbalance(b.top, b.bottom);
  return horizontal > vertical ? horizontal : vertical;
}

enum DefectLevel { none, tiny, light, moderate, strong }

class FaceAssessment {
  final Centering? centering;
  final DefectLevel corners, edges, surface;
  const FaceAssessment({
    this.centering,
    this.corners = DefectLevel.none,
    this.edges = DefectLevel.none,
    this.surface = DefectLevel.none,
  });
}

class GradeEstimate {
  final int low, high;
  final List<String> reasons;
  const GradeEstimate(this.low, this.high, this.reasons);
  Map<String, dynamic> toJson() => {
    'low': low,
    'high': high,
    'reasons': reasons,
  };
  factory GradeEstimate.fromJson(Map<String, dynamic> json) => GradeEstimate(
    json['low'] as int,
    json['high'] as int,
    List<String>.from(json['reasons'] as List),
  );
}

class GradingCalculator {
  // Conservative front thresholds from PSA's published grading standards.
  static const frontLimits = {
    10: 55.0,
    9: 60.0,
    8: 65.0,
    7: 70.0,
    6: 80.0,
    5: 85.0,
    4: 85.0,
    3: 90.0,
    2: 90.0,
    1: 90.0,
  };

  int centeringCap(Centering b, {required bool back}) {
    final ratio = centeringPercent(b);
    for (final entry in frontLimits.entries) {
      final limit = back ? (entry.key == 10 ? 75.0 : 90.0) : entry.value;
      if (ratio <= limit + 0.000001) return entry.key;
    }
    return 1;
  }

  GradeEstimate estimate(FaceAssessment front, FaceAssessment back) {
    var cap = 10;
    final reasons = <String>[];
    void limit(int value, String reason) {
      if (value < cap) cap = value;
      reasons.add(reason);
    }

    for (final (label, face, isBack) in [
      ('Frente', front, false),
      ('Dorso', back, true),
    ]) {
      if (face.centering == null) {
        reasons.add('$label: centrado no medible.');
      } else {
        final ratio = centeringPercent(face.centering!);
        final maxGrade = centeringCap(face.centering!, back: isBack);
        limit(
          maxGrade,
          '$label: centrado ${ratio.toStringAsFixed(1)} %, limita a $maxGrade.',
        );
      }
      for (final (part, level) in [
        ('esquinas', face.corners),
        ('bordes', face.edges),
        ('superficie', face.surface),
      ]) {
        final grade = switch (level) {
          DefectLevel.none => 10,
          DefectLevel.tiny => 9,
          DefectLevel.light => 8,
          DefectLevel.moderate => 6,
          DefectLevel.strong => 4,
        };
        if (grade < 10) {
          limit(grade, '$label: $part con defectos ${levelLabel(level)}.');
        }
      }
    }
    // A one-point interval reflects the uncertainty of a guided visual estimate.
    return GradeEstimate((cap - 1).clamp(1, 10), cap, reasons);
  }
}

String levelLabel(DefectLevel level) => switch (level) {
  DefectLevel.none => 'sin defectos visibles',
  DefectLevel.tiny => 'mínimos',
  DefectLevel.light => 'leves',
  DefectLevel.moderate => 'moderados',
  DefectLevel.strong => 'fuertes',
};
