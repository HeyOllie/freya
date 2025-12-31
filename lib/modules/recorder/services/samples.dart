import 'dart:typed_data';

import 'package:freya/modules/recorder/models/samples.dart';
import 'package:hoe/hoe.dart';

/// Service for audio samples processing operations.
class FreyaRecorderSamplesService implements HOEServiceInterface {
  /// Creates a new [FreyaRecorderSamplesService] instance.
  FreyaRecorderSamplesService();

  /// Converts PCM 16-bit little-endian audio bytes to normalized [Float64List].
  ///
  /// - [recorderSamples]: The recorder samples to normalize.
  ///
  /// Returns a [Float64List] with samples in range [-1.0, 1.0].
  Float64List normalized(FreyaRecorderSamplesModel recorderSamples) {
    final ByteData byteData = ByteData.sublistView(recorderSamples.raw);
    final int sampleCount = recorderSamples.raw.length ~/ 2;
    final Float64List samples = Float64List(sampleCount);

    // Multiply by reciprocal is faster than division.
    const double scale = 1.0 / 32768.0;
    for (int i = 0; i < sampleCount; i++) {
      final int sample = byteData.getInt16(i * 2, Endian.little);
      samples[i] = sample.toDouble() * scale;
    }

    return samples;
  }
}
