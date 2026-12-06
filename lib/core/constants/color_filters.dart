/// Predefined 4x5 color matrix presets for real-time image filtering.
/// Matrices follow Flutter's ColorFilter.matrix row-major 20-element format.
class FilterPresetData {
  const FilterPresetData({
    required this.id,
    required this.name,
    required this.matrix,
  });

  final String id;
  final String name;
  final List<double> matrix;
}

abstract final class ColorFilterPresets {
  static const FilterPresetData original = FilterPresetData(
    id: 'original',
    name: 'Original',
    matrix: <double>[
      1, 0, 0, 0, 0,
      0, 1, 0, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 0, 1, 0,
    ],
  );

  static const FilterPresetData grayscale = FilterPresetData(
    id: 'grayscale',
    name: 'Grayscale',
    matrix: <double>[
      0.2126, 0.7152, 0.0722, 0, 0,
      0.2126, 0.7152, 0.0722, 0, 0,
      0.2126, 0.7152, 0.0722, 0, 0,
      0,      0,      0,      1, 0,
    ],
  );

  static const FilterPresetData sepia = FilterPresetData(
    id: 'sepia',
    name: 'Sepia',
    matrix: <double>[
      0.393, 0.769, 0.189, 0, 0,
      0.349, 0.686, 0.168, 0, 0,
      0.272, 0.534, 0.131, 0, 0,
      0,     0,     0,     1, 0,
    ],
  );

  static const FilterPresetData vivid = FilterPresetData(
    id: 'vivid',
    name: 'Vivid',
    matrix: <double>[
      1.3,  -0.1, -0.1, 0, 0,
      -0.1, 1.3,  -0.1, 0, 0,
      -0.1, -0.1, 1.3,  0, 0,
      0,    0,    0,    1, 0,
    ],
  );

  static const FilterPresetData vintage = FilterPresetData(
    id: 'vintage',
    name: 'Vintage',
    matrix: <double>[
      0.9,  0.5,  0.1,  0, -20,
      0.3,  0.8,  0.1,  0, -10,
      0.2,  0.3,  0.5,  0, 10,
      0,    0,    0,    1, 0,
    ],
  );

  static const FilterPresetData warm = FilterPresetData(
    id: 'warm',
    name: 'Warm',
    matrix: <double>[
      1.15, 0,    0,    0, 12,
      0,    1.05, 0,    0, 5,
      0,    0,    0.85, 0, -10,
      0,    0,    0,    1, 0,
    ],
  );

  static const FilterPresetData cool = FilterPresetData(
    id: 'cool',
    name: 'Cool',
    matrix: <double>[
      0.85, 0,    0,    0, -10,
      0,    1.0,  0,    0, 0,
      0,    0,    1.2,  0, 15,
      0,    0,    0,    1, 0,
    ],
  );

  static const List<FilterPresetData> all = [
    original,
    grayscale,
    sepia,
    vivid,
    vintage,
    warm,
    cool,
  ];

  /// Combines a base 4x5 [baseMatrix] with [brightness] (-1.0..1.0) and
  /// [contrast] (0.5..1.5, default 1.0).
  static List<double> composeMatrix({
    required List<double> baseMatrix,
    required double brightness,
    required double contrast,
  }) {
    final bOffset = brightness * 255.0;
    final cTranslate = 128.0 * (1.0 - contrast);

    final result = List<double>.from(baseMatrix);
    for (var row = 0; row < 3; row++) {
      final idx = row * 5;
      result[idx] *= contrast;
      result[idx + 1] *= contrast;
      result[idx + 2] *= contrast;
      result[idx + 4] = (result[idx + 4] * contrast) + cTranslate + bOffset;
    }
    return result;
  }
}
