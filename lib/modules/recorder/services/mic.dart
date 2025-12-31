import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:freya/modules/recorder/enums/state.dart';
import 'package:freya/modules/recorder/exceptions/recorder.dart';
import 'package:freya/modules/recorder/interfaces/strategy.dart';
import 'package:freya/modules/recorder/models/samples.dart';
import 'package:record/record.dart';

/// Captures audio from the device microphone and streams normalized samples.
///
/// Uses the `record` package for cross-platform microphone access.
/// Converts PCM 16-bit little-endian audio to normalized [-1.0, 1.0] floats.
/// Uses a broadcast stream to support multiple listeners.
///
/// Throws [FreyaRecorderException] on invalid state transitions or
/// permission denial.
class FreyaMicRecorderService implements FreyaRecorderStrategyInterface {
  /// Creates a new [FreyaMicRecorderService] instance.
  ///
  /// - [sr]: Sample rate in Hz.
  /// - [bufferSize]: Number of samples per buffer.
  FreyaMicRecorderService({
    required this.sr,
    required this.bufferSize,
  });

  /// Sample rate in Hz.
  @override
  final int sr;

  /// Number of samples per buffer.
  @override
  final int bufferSize;

  /// Buffer duration in seconds.
  @override
  double get bufferDuration => bufferSize / sr;

  /// Current lifecycle state of the streamer.
  @override
  FreyaRecorderState recorderState = FreyaRecorderState.ready;

  /// Whether the recorder is currently streaming.
  @override
  bool get isStreaming => recorderState == FreyaRecorderState.streaming;

  /// The audio recorder instance from the record package.
  final AudioRecorder _audioRecorder = AudioRecorder();

  /// The subscription to the audio recorder stream.
  StreamSubscription<Uint8List>? _audioRecorderSubscription;

  /// The controller for the audio stream.
  final StreamController<FreyaRecorderSamplesModel> _audioController =
      StreamController<FreyaRecorderSamplesModel>.broadcast();

  /// Stream of normalized audio samples in range [-1.0, 1.0].
  @override
  Stream<FreyaRecorderSamplesModel> get audioStream => _audioController.stream;

  /// Requests microphone permission and initializes the streamer.
  @override
  Future<void> init() async {
    if (recorderState != FreyaRecorderState.ready &&
        recorderState != FreyaRecorderState.error) {
      recorderState = FreyaRecorderState.error;
      throw FreyaRecorderException(
        'Initialization failed: recorder is not in ready state. '
        'Current state: $recorderState',
      );
    }

    final bool hasPermission = await _audioRecorder.hasPermission();

    if (!hasPermission) {
      recorderState = FreyaRecorderState.error;
      throw FreyaRecorderException('Microphone permission denied');
    }

    recorderState = FreyaRecorderState.initialized;
  }

  /// Starts audio recording stream.
  ///
  /// Sets state to [FreyaRecorderState.streaming].
  /// Throws [FreyaRecorderException] if not in initialized/paused state.
  @override
  Future<void> stream() async {
    if (recorderState != FreyaRecorderState.initialized &&
        recorderState != FreyaRecorderState.paused) {
      recorderState = FreyaRecorderState.error;
      throw FreyaRecorderException(
        'Cannot stream: recorder must be in initialized or paused state. '
        'Current state: $recorderState',
      );
    }

    final Stream<Uint8List> audioRecorderStream = await _audioRecorder
        .startStream(
          RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: sr,
            numChannels: 1,
          ),
        );

    _audioRecorderSubscription = audioRecorderStream.listen(
      _onAudioData,
      onError: _onError,
    );

    recorderState = FreyaRecorderState.streaming;
  }

  /// Stops recording and sets state to paused.
  ///
  /// Throws [FreyaRecorderException] if not in streaming/paused state.
  @override
  Future<void> pause() async {
    if (recorderState != FreyaRecorderState.streaming &&
        recorderState != FreyaRecorderState.paused) {
      recorderState = FreyaRecorderState.error;
      throw FreyaRecorderException(
        'Cannot pause: streamer must be in streaming or paused state. '
        'Current state: $recorderState',
      );
    }

    await _cancelRecordSubscription();
    await _audioRecorder.stop();
    recorderState = FreyaRecorderState.paused;
  }

  /// Releases all resources and resets state to ready.
  ///
  /// Must be called when the streamer is no longer needed.
  @override
  Future<void> dispose() async {
    await _cancelRecordSubscription();
    await _audioRecorder.stop();
    await _audioRecorder.dispose();
    await _audioController.close();
    recorderState = FreyaRecorderState.ready;
  }

  /// Cancels the audio recorder subscription.
  Future<void> _cancelRecordSubscription() async {
    await _audioRecorderSubscription?.cancel();
    _audioRecorderSubscription = null;
  }

  /// Handles incoming audio data from the recorder.
  ///
  /// - [raw]: The raw audio bytes.
  void _onAudioData(Uint8List raw) {
    final FreyaRecorderSamplesModel audioSamples = FreyaRecorderSamplesModel(
      raw: raw,
      sr: sr,
    );
    _audioController.add(audioSamples);
  }

  /// Handles errors from the audio recorder stream.
  ///
  /// - [error]: The error object.
  void _onError(Object error) {
    recorderState = FreyaRecorderState.error;
    _audioController.addError(error);
  }
}
