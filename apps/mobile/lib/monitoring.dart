import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:skilient/core/config/app_env.dart';

/// Starts the app, with crash reports when the build has a Sentry address (`SK_SENTRY_DSN`). As on the web (PRD 10),
/// Sentry never receives names, email addresses, what people write, tokens or query strings.
Future<void> runMonitored(AppEnv env, Future<void> Function() app) async {
  if (env.sentryDsn.isEmpty) return app();
  await SentryFlutter.init((options) {
    options
      ..dsn = env.sentryDsn
      ..environment = env.flavor.name
      ..sendDefaultPii = false
      ..maxBreadcrumbs = 30
      // Requests and their addresses, what is on screen, and what was tapped or printed all stay on the phone.
      ..captureFailedRequests = false
      ..recordHttpBreadcrumbs = false
      ..enablePrintBreadcrumbs = false
      ..attachScreenshot = false
      ..attachViewHierarchy = false
      ..enableUserInteractionBreadcrumbs = false
      ..enableUserInteractionTracing = false
      ..enableAutoNativeBreadcrumbs = false
      ..enableAutoPerformanceTracing = false
      ..beforeSend = ((event, hint) => scrubEvent(event))
      ..beforeBreadcrumb = ((crumb, hint) => crumb == null ? null : scrubBreadcrumb(crumb));
  }, appRunner: app);
}

/// Errors whose message is written by Dart or Flutter alone. Any other may quote what it failed on: a FormatException
/// holds the text it couldn't read, so only its type is sent.
const _ownWords = {'StateError', 'UnimplementedError', 'UnsupportedError', 'ConcurrentModificationError', 'RangeError', 'IndexError', 'AssertionError', 'LateError', 'TypeError', '_TypeError', 'FlutterError', 'TimeoutException'};

final _email = RegExp(r'[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}', caseSensitive: false);

/// A session token, a Firebase token, a share link's secret: anything long and unbroken.
final _long = RegExp(r'[A-Za-z0-9_\-.]{40,}');
final _query = RegExp(r'[?#]\S*');

@visibleForTesting
String scrubText(String text) {
  final line = text.split('\n').first.replaceAll(_email, '[email]').replaceAll(_long, '[long]').replaceAll(_query, '');
  return line.length > 200 ? line.substring(0, 200) : line;
}

@visibleForTesting
SentryEvent scrubEvent(SentryEvent event) {
  final user = event.user?.id;
  event
    ..user = user == null ? null : SentryUser(id: user)
    ..request = null
    // ignore: deprecated_member_use
    ..extra = null
    ..serverName = null;
  // Flutter's account of an error describes the widgets around it, with the text they show.
  event.contexts.remove('flutter_error_details');
  if (event.message case final message?) event.message = SentryMessage(scrubText(message.formatted));
  for (final exception in event.exceptions ?? const <SentryException>[]) {
    final value = exception.value;
    exception.value = value == null || !_ownWords.contains(exception.type) ? null : scrubText(value);
  }
  event.breadcrumbs = event.breadcrumbs?.map(scrubBreadcrumb).nonNulls.toList();
  return event;
}

/// Only the app coming to the front or leaving it. Every other kind can hold an address or what someone wrote.
@visibleForTesting
Breadcrumb? scrubBreadcrumb(Breadcrumb crumb) => switch (crumb.category) {
  'app.lifecycle' => Breadcrumb(category: crumb.category, data: {'state': crumb.data?['state']}, timestamp: crumb.timestamp),
  _ => null,
};
