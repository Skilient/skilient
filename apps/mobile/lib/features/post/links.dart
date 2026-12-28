import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const _tabs = {'/feed', '/events', '/chat', '/me'};

/// Opens one of web's paths: a tab in its place, any other screen over this one, and the website for a page the app
/// doesn't have (lib/router.dart).
void openPath(BuildContext context, String path) {
  if (_tabs.contains(Uri.parse(path).path)) {
    context.go(path);
  } else {
    unawaited(context.push(path));
  }
}

/// A context that is still there when a sheet has closed or a card has gone, to say how something ended.
BuildContext lastingContext(BuildContext context) => Navigator.of(context, rootNavigator: true).context;

/// The time every label on these screens is written against. A provider, so that a test can stop it.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);
