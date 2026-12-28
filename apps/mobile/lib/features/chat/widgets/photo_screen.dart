import 'package:flutter/material.dart';
import 'package:skilient/core/ui/ui.dart';

/// One chat photo over the whole screen, to pinch and move.
void showPhoto(BuildContext context, ImageProvider photo) => Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute(builder: (_) => PhotoScreen(photo), fullscreenDialog: true)).ignore();

class PhotoScreen extends StatelessWidget {
  const PhotoScreen(this.photo, {super.key});

  final ImageProvider photo;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Colors.white),
      leading: IconButton(icon: const Icon(Ph.x), tooltip: 'Close', onPressed: () => Navigator.pop(context)),
    ),
    body: InteractiveViewer(
      maxScale: 5,
      child: SizedBox.expand(
        child: Image(
          image: photo,
          fit: BoxFit.contain,
          semanticLabel: 'Photo in this chat',
          errorBuilder: (_, _, _) => const Center(child: Icon(Ph.imageBroken, size: 32, color: Colors.white70)),
        ),
      ),
    ),
  );
}
