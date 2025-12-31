/// Represents the lifecycle state of an audio streamer.
enum FreyaRecorderState {
  /// Initial state before initialization.
  ready,

  /// Streamer is initialized and ready to stream.
  initialized,

  /// Actively streaming audio data.
  streaming,

  /// Streaming paused, can be resumed.
  paused,

  /// An error occurred.
  error
  ;

  /// Returns a string representation of the state.
  @override
  String toString() => 'FreyaRecorderState.$name';
}
