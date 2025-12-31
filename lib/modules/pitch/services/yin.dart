import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:freya/modules/pitch/interfaces/strategy.dart';
import 'package:freya/modules/pitch/models/result.dart';

/// YIN algorithm implementation for pitch estimation.
///
/// ## Algorithm Overview
///
/// The YIN algorithm is a fundamental frequency (F0) estimation method
/// developed by Alain de Cheveigné and Hideki Kawahara (2002).
/// It is based on the autocorrelation method but with several refinements
/// to improve accuracy and robustness.
///
/// ## Alternative Variations
///
/// The following variations can be implemented for different use cases:
///
/// 1. **pYIN (Probabilistic YIN)**: Uses hidden Markov model smoothing
///    for improved tracking. Better for continuous pitch tracking.
///
/// 2. **YIN-FFT**: Uses FFT to compute the difference function more
///    efficiently. O(N log N) instead of O(N²). Better for real-time.
///
/// 3. **Adaptive Threshold YIN**: Dynamically adjusts the threshold based on
///    signal characteristics. Better for varying signal conditions.
///
/// 4. **Multi-channel YIN**: Processes multiple audio channels and combines
///    estimates. Better for stereo or multi-microphone setups.
class FreyaYINPitchService implements FreyaPitchStrategyInterface {
  /// Creates a new [FreyaYINPitchService] instance.
  ///
  /// - [threshold]: Absolute threshold for peak picking.
  /// - [minFrequency]: Minimum detectable frequency in Hz.
  /// - [maxFrequency]: Maximum detectable frequency in Hz.
  FreyaYINPitchService({
    this.threshold = 0.1,
    this.minFrequency = 80.0,
    this.maxFrequency = 1000.0,
  });

  /// Absolute threshold for the CMNDF.
  final double threshold;

  /// Minimum detectable frequency in Hz.
  final double minFrequency;

  /// Maximum detectable frequency in Hz.
  final double maxFrequency;

  /// Estimates the fundamental frequency from audio samples.
  ///
  /// - [samples]: Audio samples normalized to [-1.0, 1.0].
  /// - [sr]: The sample rate of the audio in Hz.
  ///
  /// Returns a [FreyaPitchResultModel] with the estimated pitch and confidence.
  @override
  FreyaPitchResultModel estimate(
    Float64List samples,
    int sr,
  ) {
    final int bufferSize = samples.length;
    final int halfBuffer = bufferSize ~/ 2;

    final int minLag = (sr / maxFrequency).floor();
    final int maxLag = math.min((sr / minFrequency).ceil(), halfBuffer);

    if (maxLag <= minLag || bufferSize < 2 * maxLag) {
      return const FreyaPitchResultModel(
        pitch: -1,
        confidence: 0,
      );
    }

    final Float64List cmndf = _computeCMNDF(samples, maxLag);

    int bestLag = -1;
    double bestValue = threshold;

    for (int tau = minLag; tau < maxLag; tau++) {
      if (cmndf[tau] < bestValue) {
        if (tau + 1 < maxLag && cmndf[tau] < cmndf[tau + 1]) {
          bestLag = tau;
          bestValue = cmndf[tau];
          break;
        }
      }
    }

    if (bestLag == -1) {
      double globalMin = double.infinity;
      for (int tau = minLag; tau < maxLag; tau++) {
        if (cmndf[tau] < globalMin) {
          globalMin = cmndf[tau];
          bestLag = tau;
        }
      }
      bestValue = globalMin;
    }

    if (bestLag == -1) {
      return const FreyaPitchResultModel(
        pitch: -1,
        confidence: 0,
      );
    }

    final double refinedLag = _parabolicInterpolation(cmndf, bestLag);
    final double frequency = sr / refinedLag;
    final double confidence = (1 - bestValue).clamp(0.0, 1.0);

    return FreyaPitchResultModel(
      pitch: frequency,
      confidence: confidence,
    );
  }

  /// Computes the Cumulative Mean Normalized Difference Function.
  ///
  /// - [samples]: The audio samples.
  /// - [maxLag]: The maximum lag value.
  ///
  /// Returns a [Float64List] containing the CMNDF values.
  Float64List _computeCMNDF(
    Float64List samples,
    int maxLag,
  ) {
    final Float64List cmndf = Float64List(maxLag);
    cmndf[0] = 1;

    double runningSum = 0.0;

    for (int tau = 1; tau < maxLag; tau++) {
      double diff = 0.0;
      for (int j = 0; j < maxLag; j++) {
        final double delta = samples[j] - samples[j + tau];
        diff += delta * delta;
      }

      runningSum += diff;
      cmndf[tau] = diff * tau / runningSum;
    }

    return cmndf;
  }

  /// Performs parabolic interpolation around the given index.
  ///
  /// - [data]: The data array.
  /// - [index]: The index to interpolate around.
  ///
  /// Returns a [double] representing the interpolated index.
  double _parabolicInterpolation(
    Float64List data,
    int index,
  ) {
    if (index <= 0 || index >= data.length - 1) {
      return index.toDouble();
    }

    final double s0 = data[index - 1];
    final double s1 = data[index];
    final double s2 = data[index + 1];

    final double denominator = 2 * (2 * s1 - s0 - s2);
    if (denominator.abs() < 1e-10) {
      return index.toDouble();
    }

    final double adjustment = (s0 - s2) / denominator;
    return index + adjustment;
  }
}
