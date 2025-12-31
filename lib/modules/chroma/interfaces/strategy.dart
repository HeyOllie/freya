import 'dart:typed_data';

import 'package:freya/modules/chroma/models/result.dart';
import 'package:hoe/hoe.dart';

/// Abstract interface for chroma feature estimation algorithms.
abstract class FreyaChromaStrategyInterface implements HOEServiceInterface {
  /// Estimates chroma features from audio samples.
  ///
  /// - [samples]: Audio samples normalized to [-1.0, 1.0].
  /// - [sr]: The sample rate of the audio in Hz.
  ///
  /// Returns a [FreyaChromaResultModel] containing the 12 chroma features.
  FreyaChromaResultModel estimate(
    Float64List samples,
    int sr,
  );
}
