/// The same rule as the receive screen's Open button: one line, and an absolute URI.
bool isReceiveMessageLink(String? message) {
  if (message == null) {
    return false;
  }
  final trimmed = message.trim();
  return !trimmed.contains(RegExp(r'\s')) && (Uri.tryParse(trimmed)?.isAbsolute ?? false);
}

/// A favorite copies [message] when the switch is on and the receive screen would show Copy.
/// A link stays on that screen. [message] is null when there is no copy preview.
bool shouldAutoAcceptMessage({required bool enabled, required String? message}) {
  return enabled && message != null && !isReceiveMessageLink(message);
}
