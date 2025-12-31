import 'package:flutter/foundation.dart';
import 'package:freya/models/result.dart';
import 'package:freya/modules/chroma/interfaces/strategy.dart';
import 'package:freya/modules/chroma/models/result.dart';
import 'package:freya/modules/pitch/interfaces/strategy.dart';
import 'package:freya/modules/pitch/models/result.dart';
import 'package:freya/modules/recorder/models/samples.dart';
import 'package:freya/modules/recorder/services/samples.dart';
import 'package:hoe/hoe.dart';

/// Main [FreyaService] class for audio analysis.
///
/// Provides methods for pitch estimation and chroma feature extraction
/// using pluggable strategy patterns for different algorithms.
class FreyaService implements HOEServiceInterface {
  /// Creates a new [FreyaService] instance.
  ///
  /// - [pitchStrategy]: Strategy for pitch (F0) estimation.
  /// - [chromaStrategy]: Strategy for chroma extraction.
  /// - [shouldProcessAnalysis]: Whether to process pitch/chroma.
  FreyaService({
    required FreyaPitchStrategyInterface pitchStrategy,
    required FreyaChromaStrategyInterface chromaStrategy,
    this.shouldProcessAnalysis = true,
  }) : _pitchStrategy = pitchStrategy,
       _chromaStrategy = chromaStrategy;

  /// Strategy for pitch estimation.
  final FreyaPitchStrategyInterface _pitchStrategy;

  /// Strategy for chroma estimation.
  final FreyaChromaStrategyInterface _chromaStrategy;

  /// Freya recorder samples service.
  final FreyaRecorderSamplesService _recorderSamplesService =
      FreyaRecorderSamplesService();

  /// Whether to process audio samples for pitch and chroma analysis.
  ///
  /// When `true`, the stream will emit [FreyaResultModel] with analysis data.
  /// When `false`, the stream will emit `null` for each audio buffer.
  bool shouldProcessAnalysis;

  /// Estimates the fundamental frequency (pitch) from audio samples.
  ///
  /// - [samples]: Audio samples normalized to [-1.0, 1.0].
  /// - [sr]: The sample rate of the audio in Hz.
  ///
  /// Returns a [FreyaPitchResultModel] with the estimated pitch and confidence.
  FreyaPitchResultModel estimatePitch(
    Float64List samples,
    int sr,
  ) {
    return _pitchStrategy.estimate(samples, sr);
  }

  /// Estimates chroma features from audio samples.
  ///
  /// - [samples]: Audio samples normalized to [-1.0, 1.0].
  /// - [sr]: The sample rate of the audio in Hz.
  ///
  /// Returns a [FreyaChromaResultModel] with the 12 chroma features.
  FreyaChromaResultModel estimateChroma(
    Float64List samples,
    int sr,
  ) {
    return _chromaStrategy.estimate(samples, sr);
  }

  /// Processes an audio stream, yielding analysis results for each buffer.
  ///
  /// - [stream]: The audio stream to process.
  ///
  /// Returns a [Stream] of [FreyaResultModel] or null if analysis is disabled.
  Stream<FreyaResultModel?> processAudioStream(
    Stream<FreyaRecorderSamplesModel> stream,
  ) {
    return stream.map((FreyaRecorderSamplesModel samples) {
      if (!shouldProcessAnalysis) {
        return null;
      }

      final Float64List normalized = _recorderSamplesService.normalized(
        samples,
      );

      final FreyaPitchResultModel pitchResult = estimatePitch(
        normalized,
        samples.sr,
      );

      final FreyaChromaResultModel chromaResult = estimateChroma(
        normalized,
        samples.sr,
      );

      return FreyaResultModel(
        recorderSamples: samples,
        pitchResult: pitchResult,
        chromaResult: chromaResult,
      );
    });
  }
}
