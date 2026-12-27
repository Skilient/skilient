import 'package:flutter/material.dart';
import 'package:skilient/core/ui/ui.dart';

/// Stands in for a screen that isn't built yet. No screen in a finished milestone may use it.
class ComingSoon extends StatelessWidget {
  const ComingSoon(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: const SkEmpty(title: 'Not built yet', icon: Ph.hammer),
  );
}
