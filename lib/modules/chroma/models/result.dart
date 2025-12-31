import 'package:flutter/foundation.dart';
import 'package:hoe/hoe.dart';

/// Result of chroma feature estimation.
///
/// Chroma features represent the energy distribution across the 12 pitch
/// classes (C, C#, D, D#, E, F, F#, G, G#, A, A#, B), independent of octave.
class FreyaChromaResultModel implements HOEModelInterface {
  /// Creates a new [FreyaChromaResultModel] instance.
  ///
  /// - [features]: 12-element array of chroma energies, one per pitch class.
  /// - [dominantPitchClass]: The index of the pitch class with highest energy.
  const FreyaChromaResultModel({
    required this.features,
    required this.dominantPitchClass,
  });

  /// The 12 chroma features (C, C#, D, D#, E, F, F#, G, G#, A, A#, B).
  /// Each value represents the energy of that pitch class, normalized to
  /// [0.0, 1.0].
  final Float64List features;

  /// The index of the dominant pitch class (0 = C, 1 = C#, ..., 11 = B).
  final int dominantPitchClass;

  /// Returns the name of the dominant pitch class.
  String get dominantPitchClassName => pitchClassNames[dominantPitchClass];

  /// Pitch class names for reference.
  static const List<String> pitchClassNames = <String>[
    'C',
    'C#',
    'D',
    'D#',
    'E',
    'F',
    'F#',
    'G',
    'G#',
    'A',
    'A#',
    'B',
  ];

  /// Returns a string representation of the model.
  @override
  String toString() {
    return 'FreyaChromaResultModel(features: $features, dominantPitchClass: $dominantPitchClass, dominantPitchClassName: $dominantPitchClassName)';
  }
}
