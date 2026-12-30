enum PushPermission {
  notAsked,
  granted,
  denied,

  /// This build or phone can't receive pushes (no Firebase settings, no Google Play services).
  unavailable,
}

/// App pushes (docs/mobile/plan.md §6): Firebase carries them, encrypted to a key only this phone holds.
abstract interface class PushClient {
  Future<PushPermission> permission();

  /// Asks for permission if needed, makes the phone's key and registers it with notify.
  Future<PushPermission> enable();

  /// Unregisters this phone; also done at sign-out.
  Future<void> disable();

  /// The in-app path of each notification someone taps (`/chat/{id}`, `/post/{id}`), while the app runs.
  Stream<String> get opens;

  /// The path of the notification that started the app, once.
  Future<String?> initialOpen();

  /// The chat on screen, whose pushes aren't shown; null when none is.
  void setVisibleThread(String? threadId);

  /// Removes a chat's notifications from the shade, when it is opened.
  Future<void> clearThread(String threadId);
}
