/// What to do with an incoming request while background receive may be on.
enum BackgroundReceiveChoice {
  /// The app is in front, or the setting is off. The usual receive path runs.
  usual,

  /// A favorite whose quick-save rules all matched. Accept without a page.
  silent,

  /// Show a notification and let the user decide. Quick save does not accept.
  ask,

  /// The flow already has this name. Decline without a dialog.
  declineDuplicate,
}

/// [quickSave] is the value after the existing quick-save rules, including an unmatched flow.
/// [duplicate] is set only when a matched flow refuses a name that is already in its folder.
BackgroundReceiveChoice backgroundReceiveChoice({
  required bool enabled,
  required bool inBackground,
  required bool isFavorite,
  required bool quickSave,
  required bool duplicate,
}) {
  if (!enabled || !inBackground) {
    return BackgroundReceiveChoice.usual;
  }
  if (duplicate) {
    return BackgroundReceiveChoice.declineDuplicate;
  }
  if (isFavorite && quickSave) {
    return BackgroundReceiveChoice.silent;
  }
  return BackgroundReceiveChoice.ask;
}
