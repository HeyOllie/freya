import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:freya/models/result.dart';
import 'package:freya/modules/chroma/services/fft.dart';
import 'package:freya/modules/pitch/services/yin.dart';
import 'package:freya/modules/recorder/exceptions/recorder.dart';
import 'package:freya/modules/recorder/services/mic.dart';
import 'package:freya/services/freya.dart';

/// Controller for managing audio streaming and analysis state.
class FreyaExampleController with ChangeNotifier {
  /// Creates a new [FreyaExampleController] instance.
  FreyaExampleController();

  /// The Freya service instance.
  final FreyaService _freyaService = FreyaService(
    pitchStrategy: FreyaYINPitchService(),
    chromaStrategy: FreyaFFTChromaService(),
  );

  /// Whether to process audio samples for analysis.
  bool get shouldProcessAnalysis => _freyaService.shouldProcessAnalysis;

  /// The microphone audio recorder service.
  final FreyaMicRecorderService _micRecorderService = FreyaMicRecorderService(
    sr: 44100,
    bufferSize: 4096,
  );

  /// Whether the mic recorder is currently streaming.
  bool get isMicRecorderStreaming => _micRecorderService.isStreaming;

  /// The current audio analysis result.
  FreyaResultModel? currentFreyaResult;

  /// Whether the controller is currently initialized.
  bool isInitialized = false;

  /// Subscription to the audio stream.
  StreamSubscription<FreyaResultModel?>? _audioStreamSubscription;

  /// Initializes the controller and microphone streamer.
  Future<void> init() async {
    try {
      await _micRecorderService.init();
    } on FreyaRecorderException catch (e) {
      debugPrint('FreyaRecorderException: $e');
    }

    isInitialized = true;
    notifyListeners();
  }

  /// Starts or resumes audio streaming.
  Future<void> stream() async {
    await _micRecorderService.stream();

    _audioStreamSubscription = _freyaService
        .processAudioStream(_micRecorderService.audioStream)
        .listen((FreyaResultModel? freyaResult) {
          currentFreyaResult = freyaResult;
          notifyListeners();
        });

    notifyListeners();
  }

  /// Pauses audio streaming.
  Future<void> pause() async {
    await _audioStreamSubscription?.cancel();
    _audioStreamSubscription = null;
    await _micRecorderService.pause();
    currentFreyaResult = null;
    notifyListeners();
  }

  /// Sets whether to process audio samples for analysis.
  ///
  /// - [shouldProcessAnalysis]: Whether to process analysis.
  void setShouldProcessAnalysis({
    required bool shouldProcessAnalysis,
  }) {
    _freyaService.shouldProcessAnalysis = shouldProcessAnalysis;
    notifyListeners();
  }

  /// Disposes the controller and releases resources.
  @override
  Future<void> dispose() async {
    await _audioStreamSubscription?.cancel();
    await _micRecorderService.dispose();
    super.dispose();
  }
}
