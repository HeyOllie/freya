import 'dart:async';

import 'package:freya/modules/recorder/enums/state.dart';
import 'package:freya/modules/recorder/models/samples.dart';

/// Abstract interface for audio streaming implementations.
abstract class FreyaRecorderStrategyInterface {
  /// Sample rate of the audio stream in Hz.
  int get sr;

  /// Number of samples per audio buffer.
  int get bufferSize;

  /// Duration of each audio buffer in seconds.
  double get bufferDuration;

  /// Current lifecycle state of the audio streamer.
  FreyaRecorderState get recorderState;

  /// Whether the audio streamer is currently streaming.
  bool get isStreaming;

  /// Stream of audio samples.
  Stream<FreyaRecorderSamplesModel> get audioStream;

  /// Initializes the audio streamer.
  Future<void> init();

  /// Starts or resumes audio streaming.
  Future<void> stream();

  /// Pauses audio streaming.
  Future<void> pause();

  /// Stops and disposes the audio streamer.
  Future<void> dispose();
}
