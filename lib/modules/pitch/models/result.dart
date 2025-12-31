import 'package:hoe/hoe.dart';

/// Result of pitch estimation.
class FreyaPitchResultModel implements HOEModelInterface {
  /// Creates a new [FreyaPitchResultModel] instance.
  ///
  /// - [pitch]: Estimated fundamental frequency in Hz, or -1 if no pitch.
  /// - [confidence]: Confidence level of the estimation (0.0 to 1.0).
  const FreyaPitchResultModel({
    required this.pitch,
    required this.confidence,
  });

  /// The estimated fundamental frequency in Hz, or -1 if no pitch detected.
  final double pitch;

  /// Confidence level of the pitch estimation (0.0 to 1.0).
  final double confidence;

  /// Returns a string representation of the model.
  @override
  String toString() {
    return 'FreyaPitchResultModel(pitch: $pitch, confidence: $confidence)';
  }
}
