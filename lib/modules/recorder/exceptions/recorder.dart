import 'package:freya/exceptions/freya.dart';

/// Exception thrown when an error occurs in the audio streamer.
class FreyaRecorderException extends FreyaException {
  /// Creates a new [FreyaRecorderException] instance.
  ///
  /// - [message]: The error message describing the exception.
  /// - [cause]: The underlying cause of this exception.
  /// - [stackTrace]: The stack trace associated with this exception.
  FreyaRecorderException(
    super.message, {
    super.cause,
    super.stackTrace,
  });
}
