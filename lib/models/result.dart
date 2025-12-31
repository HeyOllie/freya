import 'package:freya/modules/chroma/models/result.dart';
import 'package:freya/modules/pitch/models/result.dart';
import 'package:freya/modules/recorder/models/samples.dart';
import 'package:hoe/interfaces/model.dart';

/// Combined result of audio analysis.
class FreyaResultModel implements HOEModelInterface {
  /// Creates a new [FreyaResultModel] instance.
  ///
  /// - [recorderSamples]: The audio samples.
  /// - [pitchResult]: The pitch estimation result.
  /// - [chromaResult]: The chroma features result.
  FreyaResultModel({
    required this.recorderSamples,
    required this.pitchResult,
    required this.chromaResult,
  });

  /// The audio samples.
  final FreyaRecorderSamplesModel recorderSamples;

  /// Timestamp of the result.
  final DateTime timestamp = DateTime.now();

  /// Duration of classification.
  Duration get duration => timestamp.difference(recorderSamples.timestamp);

  /// The pitch estimation result.
  final FreyaPitchResultModel pitchResult;

  /// The chroma features result.
  final FreyaChromaResultModel chromaResult;

  /// Returns a string representation of the model.
  @override
  String toString() {
    return 'FreyaResultModel(recorderSamples: $recorderSamples, timestamp: $timestamp, duration: $duration, pitchResult: $pitchResult, chromaResult: $chromaResult)';
  }
}
