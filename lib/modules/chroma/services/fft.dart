import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:freya/modules/chroma/interfaces/strategy.dart';
import 'package:freya/modules/chroma/models/result.dart';
import 'package:hoe/hoe.dart';

/// FFT-based chroma feature estimation.
///
/// ## Algorithm Overview
///
/// This implementation computes chroma features using a simplified FFT approach
/// based on the Discrete Fourier Transform (DFT). It maps spectral energy from
/// frequency bins to the 12 pitch classes of the chromatic scale.
///
/// ## Alternative Variations
///
/// The following variations can be implemented for different use cases:
///
/// 1. **CQT-based Chroma**: Uses Constant-Q Transform instead of FFT.
///    Better frequency resolution at low frequencies, more musical.
///
/// 2. **CENS (Chroma Energy Normalized Statistics)**: Adds temporal smoothing
///    and normalization for robust music matching.
///
/// 3. **HPCP (Harmonic Pitch Class Profile)**: Uses harmonic weighting and
///    whitening. Better for key detection and chord recognition.
///
/// 4. **Deep Chroma**: Uses neural networks for chroma extraction.
///    More robust to timbre variations.
///
/// 5. **Multi-resolution Chroma**: Combines chroma at different time scales.
///    Better for structure analysis.
class FreyaFFTChromaService
    implements HOEServiceInterface, FreyaChromaStrategyInterface {
  /// Creates a new [FreyaFFTChromaService] instance.
  ///
  /// - [referenceFrequency]: Reference frequency for A4.
  /// - [minFrequency]: Minimum frequency to consider.
  /// - [maxFrequency]: Maximum frequency to consider.
  FreyaFFTChromaService({
    this.referenceFrequency = 440.0,
    this.minFrequency = 65.0,
    this.maxFrequency = 2000.0,
  });

  /// Reference frequency for A4 in Hz.
  final double referenceFrequency;

  /// Minimum frequency to include in chroma calculation.
  final double minFrequency;

  /// Maximum frequency to include in chroma calculation.
  final double maxFrequency;

  static const int _numChroma = 12;

  /// Estimates chroma features from audio samples.
  ///
  /// - [samples]: Audio samples normalized to [-1.0, 1.0].
  /// - [sr]: The sample rate of the audio in Hz.
  ///
  /// Returns a [FreyaChromaResultModel] containing the 12 chroma features.
  @override
  FreyaChromaResultModel estimate(
    Float64List samples,
    int sr,
  ) {
    final int n = samples.length;
    final Float64List windowed = _applyHanningWindow(samples);
    final Float64List magnitudes = _computeMagnitudeSpectrum(windowed);
    final Float64List chroma = Float64List(_numChroma);
    final double frequencyResolution = sr / n;
    final int maxBin = n ~/ 2;

    for (int bin = 1; bin < maxBin; bin++) {
      final double frequency = bin * frequencyResolution;

      if (frequency < minFrequency || frequency > maxFrequency) {
        continue;
      }

      final int pitchClass = _frequencyToPitchClass(frequency);
      if (pitchClass >= 0 && pitchClass < _numChroma) {
        chroma[pitchClass] += magnitudes[bin] * magnitudes[bin];
      }
    }

    double maxEnergy = 0.0;
    for (int i = 0; i < _numChroma; i++) {
      if (chroma[i] > maxEnergy) {
        maxEnergy = chroma[i];
      }
    }

    int dominantPitchClass = 0;
    if (maxEnergy > 0) {
      for (int i = 0; i < _numChroma; i++) {
        chroma[i] /= maxEnergy;
        if (chroma[i] > chroma[dominantPitchClass]) {
          dominantPitchClass = i;
        }
      }
    }

    return FreyaChromaResultModel(
      features: chroma,
      dominantPitchClass: dominantPitchClass,
    );
  }

  /// Applies a Hanning window to the samples.
  ///
  /// - [samples]: The audio samples.
  ///
  /// Returns a [Float64List] with the windowed samples.
  Float64List _applyHanningWindow(Float64List samples) {
    final int n = samples.length;
    final Float64List windowed = Float64List(n);

    for (int i = 0; i < n; i++) {
      final double window = 0.5 * (1 - math.cos(2 * math.pi * i / (n - 1)));
      windowed[i] = samples[i] * window;
    }

    return windowed;
  }

  /// Computes the magnitude spectrum using DFT.
  ///
  /// - [samples]: The audio samples.
  ///
  /// Returns a [Float64List] containing the magnitude spectrum.
  Float64List _computeMagnitudeSpectrum(Float64List samples) {
    final int n = samples.length;
    final Float64List magnitudes = Float64List(n);
    final int maxBin = n ~/ 2;

    for (int k = 0; k < maxBin; k++) {
      double real = 0.0;
      double imag = 0.0;

      for (int m = 0; m < n; m++) {
        final double angle = -2 * math.pi * k * m / n;
        real += samples[m] * math.cos(angle);
        imag += samples[m] * math.sin(angle);
      }

      magnitudes[k] = math.sqrt(real * real + imag * imag);
    }

    return magnitudes;
  }

  /// Converts a frequency in Hz to a pitch class (0-11).
  ///
  /// - [frequency]: The frequency in Hz.
  ///
  /// Returns an [int] representing the pitch class.
  int _frequencyToPitchClass(double frequency) {
    if (frequency <= 0) {
      return -1;
    }

    final double semitones =
        12 * math.log(frequency / referenceFrequency) / math.ln2;

    int pitchClass = (semitones.round() + 9) % _numChroma;
    if (pitchClass < 0) {
      pitchClass += _numChroma;
    }

    return pitchClass;
  }
}
