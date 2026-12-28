import 'package:flutter/material.dart';
import 'package:skilient/core/ui/ui.dart';

/// Someone's photo beside their name: TalkBack reads the name once, from the words.
class Face extends StatelessWidget {
  const Face({super.key, required this.name, this.url, this.size = 40});

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SkAvatar(name: name, imageUrl: url, size: size),
  );
}
