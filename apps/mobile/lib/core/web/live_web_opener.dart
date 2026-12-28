import 'package:flutter/services.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/web/web_opener.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows an address: in a Custom Tab over the app, or in the browser. False when the phone has nothing for it.
typedef LaunchPage = Future<bool> Function(Uri url, {required bool overApp});

class LiveWebOpener implements WebOpener {
  LiveWebOpener(this.webUrl, {LaunchPage launch = _launch}) : _show = launch;

  final Uri webUrl;
  final LaunchPage _show;

  static Future<bool> _launch(Uri url, {required bool overApp}) => launchUrl(url, mode: overApp ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication);

  @override
  Future<void> open(String path) async {
    final url = webUrl.resolve(path);
    // `//other.site` and full addresses resolve away from our site: only paths on it open here.
    if ((url.scheme, url.host, url.port) != (webUrl.scheme, webUrl.host, webUrl.port)) return;
    await _open(url, overApp: true);
  }

  @override
  Future<void> openExternal(Uri url) async {
    // Only ever over https: an old http link in a post opens as the same address there.
    final secure = url.isScheme('http') && !url.hasPort ? url.replace(scheme: 'https') : url;
    if (!secure.isScheme('https') || secure.host.isEmpty) return;
    await _open(secure, overApp: false);
  }

  Future<void> _open(Uri url, {required bool overApp}) async {
    try {
      if (await _show(url, overApp: overApp)) return;
    } on PlatformException {
      // The same as nothing to open it with.
    }
    throw const ApiFailure(kind: FailureKind.refused, service: 'app', reason: 'no_browser', message: 'This phone has no browser to open that page.');
  }
}
