/// Opens skilient.com in a Custom Tab, for everything the app has no screen for (docs/mobile/plan.md, "Context").
abstract interface class WebOpener {
  /// [path] is an in-site path such as `/openings`; the person signs in there on their own.
  Future<void> open(String path);

  /// Another site's address (a link in a post), in the browser.
  Future<void> openExternal(Uri url);
}
