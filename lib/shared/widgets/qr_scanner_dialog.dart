import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_colors.dart';

/// Opens a fullscreen QR/barcode scanner.
/// Returns the scanned barcode string, or null if cancelled.
Future<String?> showQrScanner(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _QrScannerSheet(),
  );
}

class _QrScannerSheet extends StatefulWidget {
  const _QrScannerSheet();

  @override
  State<_QrScannerSheet> createState() => _QrScannerSheetState();
}

class _QrScannerSheetState extends State<_QrScannerSheet> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false,
  );
  bool _detected = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_detected) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;
    _detected = true;
    Navigator.of(context).pop(barcode!.rawValue);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      height: size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white30,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Scan Barcode / QR Code',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: ValueListenableBuilder(
                    valueListenable: _controller,
                    builder: (_, value, __) => Icon(
                      value.torchState == TorchState.on
                          ? Icons.flash_on
                          : Icons.flash_off,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: _controller.toggleTorch,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          // Camera view
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                ),
                // Scan overlay
                CustomPaint(
                  size: Size(size.width * 0.7, size.width * 0.7),
                  painter: _ScanOverlayPainter(),
                ),
                Positioned(
                  bottom: 24,
                  child: Text(
                    'Arahkan kamera ke barcode produk',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    const cornerLen = 24.0;
    final r = Rect.fromLTWH(0, 0, size.width, size.height);

    // Draw corners
    // Top-left
    canvas.drawLine(r.topLeft, r.topLeft.translate(cornerLen, 0), paint);
    canvas.drawLine(r.topLeft, r.topLeft.translate(0, cornerLen), paint);
    // Top-right
    canvas.drawLine(r.topRight, r.topRight.translate(-cornerLen, 0), paint);
    canvas.drawLine(r.topRight, r.topRight.translate(0, cornerLen), paint);
    // Bottom-left
    canvas.drawLine(
        r.bottomLeft, r.bottomLeft.translate(cornerLen, 0), paint);
    canvas.drawLine(
        r.bottomLeft, r.bottomLeft.translate(0, -cornerLen), paint);
    // Bottom-right
    canvas.drawLine(
        r.bottomRight, r.bottomRight.translate(-cornerLen, 0), paint);
    canvas.drawLine(
        r.bottomRight, r.bottomRight.translate(0, -cornerLen), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
