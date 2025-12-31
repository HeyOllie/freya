/// Base exception class for all Freya exceptions.
abstract class FreyaException implements Exception {
  /// Creates a new [FreyaException] instance.
  ///
  /// - [message]: The error message describing the exception.
  /// - [cause]: The underlying cause of this exception.
  /// - [stackTrace]: The stack trace associated with this exception.
  const FreyaException(
    this.message, {
    this.cause,
    this.stackTrace,
  });

  /// The error message.
  final String message;

  /// The underlying cause of this exception.
  final Object? cause;

  /// The stack trace associated with this exception.
  final StackTrace? stackTrace;

  /// Returns a string representation of the exception.
  @override
  String toString() => '$runtimeType: $message';
}
