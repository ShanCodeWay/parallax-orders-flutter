/// An error with a message that is safe to show to the user.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Turns any error into text that is safe to show in the UI.
String friendlyMessage(
  Object error, {
  String fallback = 'Something went wrong. Please try again.',
}) =>
    error is AppException ? error.message : fallback;