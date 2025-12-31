import 'package:flutter/foundation.dart';
import 'package:freya/modules/pitch/models/result.dart';
import 'package:hoe/hoe.dart';

/// Abstract interface for pitch estimation algorithms.
abstract class FreyaPitchStrategyInterface implements HOEServiceInterface {
  /// Estimates the fundamental frequency from audio samples.
  ///
  /// - [samples]: Audio samples normalized to [-1.0, 1.0].
  /// - [sr]: The sample rate of the audio in Hz.
  ///
  /// Returns a [FreyaPitchResultModel] with the estimated pitch and confidence.
  FreyaPitchResultModel estimate(
    Float64List samples,
    int sr,
  );
}
