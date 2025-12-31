import 'package:flutter/foundation.dart';
import 'package:hoe/hoe.dart';

/// Represents a batch of audio samples with a timestamp.
class FreyaRecorderSamplesModel implements HOEModelInterface {
  /// Creates a new [FreyaRecorderSamplesModel] instance.
  ///
  /// - [raw]: The raw audio samples.
  /// - [sr]: The sample rate of the audio samples.
  FreyaRecorderSamplesModel({
    required this.raw,
    required this.sr,
  });

  /// The audio samples.
  final Uint8List raw;

  /// The sample rate of the audio samples.
  final int sr;

  /// The length of the audio samples.
  int get length => raw.length;

  /// The duration of the audio samples.
  Duration get duration => Duration(milliseconds: (length / sr * 1000).toInt());

  /// The timestamp of the audio samples.
  final DateTime timestamp = DateTime.now();

  /// Returns a string representation of the model.
  @override
  String toString() {
    return 'FreyaRecorderSamplesModel(raw: $raw, sr: $sr, length: $length, duration: $duration, timestamp: $timestamp)';
  }
}
