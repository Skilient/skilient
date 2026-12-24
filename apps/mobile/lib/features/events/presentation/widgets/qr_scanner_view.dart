import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/skilient_theme.dart';

typedef QrBarcodeCallback = void Function(String rawValue);

typedef QrScannerBuilder = Widget Function(
  BuildContext context, {
  required bool active,
  required QrBarcodeCallback onDetect,
});

/// Injectable QR scanner widget builder so production uses CameraX via
/// `mobile_scanner` while widget tests can supply a deterministic stub scanner.
final qrScannerBuilderProvider = Provider<QrScannerBuilder>(
  (ref) => _defaultMobileScannerBuilder,
);

Widget _defaultMobileScannerBuilder(
  BuildContext context, {
  required bool active,
  required QrBarcodeCallback onDetect,
}) {
  return _CameraXQrScanner(active: active, onDetect: onDetect);
}

class _CameraXQrScanner extends StatefulWidget {
  const _CameraXQrScanner({
    required this.active,
    required this.onDetect,
  });

  final bool active;
  final QrBarcodeCallback onDetect;

  @override
  State<_CameraXQrScanner> createState() => _CameraXQrScannerState();
}

class _CameraXQrScannerState extends State<_CameraXQrScanner> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.normal,
  );

  @override
  void didUpdateWidget(covariant _CameraXQrScanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      if (widget.active) {
        _controller.start();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    if (!widget.active) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: c.surfaceSunk,
          borderRadius: SkilientRadii.tileBorder,
          border: Border.all(color: c.glassBorder),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(SkilientIcons.qrScanner, size: 32, color: c.muted),
            const SizedBox(height: 8),
            Text(
              'Camera paused',
              style: context.sklText.titleSmall?.copyWith(color: c.muted),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: SkilientRadii.tileBorder,
      child: SizedBox(
        height: 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                for (final barcode in capture.barcodes) {
                  final raw = barcode.rawValue;
                  if (raw != null && raw.trim().isNotEmpty) {
                    widget.onDetect(raw.trim());
                    break;
                  }
                }
              },
              errorBuilder: (context, error) {
                return Container(
                  color: c.surfaceSunk,
                  padding: const EdgeInsets.all(20),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(SkilientIcons.warning, size: 28, color: c.muted),
                      const SizedBox(height: 8),
                      Text(
                        'Camera unavailable. Use manual ticket code entry below.',
                        textAlign: TextAlign.center,
                        style: context.sklText.bodySmall?.copyWith(
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            IgnorePointer(
              child: Center(
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    borderRadius: SkilientRadii.wellBorder,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
