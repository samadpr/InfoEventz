import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:info_eventz/utils/theme.dart';

class QRScannerWidget extends StatefulWidget {
  final Function(String) onScan;

  const QRScannerWidget({super.key, required this.onScan});

  @override
  State<QRScannerWidget> createState() => _QRScannerWidgetState();
}

class _QRScannerWidgetState extends State<QRScannerWidget>
    with WidgetsBindingObserver {
  late MobileScannerController controller;
  bool isScanned = false;
  bool isTorchOn = false;
  bool isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeController();
  }

  void _initializeController() {
    controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );

    // Add a small delay to ensure camera is ready
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          isCameraInitialized = true;
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!controller.value.isInitialized) {
      return;
    }

    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        // Restart the scanner when the app is resumed
        controller.start();
      case AppLifecycleState.inactive:
        // Stop the scanner when the app is inactive
        controller.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              isTorchOn ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
            ),
            onPressed: _toggleTorch,
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera preview
          if (isCameraInitialized)
            MobileScanner(
              controller: controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) {
                return _buildErrorWidget(error.toString());
              },
            )
          else
            _buildLoadingWidget(),

          // Overlay with scan area - FIXED VERSION
          _buildOverlay(),

          // Instructions
          _buildInstructions(),

          // Bottom controls
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      color: Colors.black,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            SizedBox(height: 16),
            Text(
              'Initializing Camera...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Camera Error',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Unable to access camera. Please check permissions.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[400], fontSize: 14),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  // FIXED: Modified overlay to show camera view inside cutout
  Widget _buildOverlay() {
    return CustomPaint(
      painter: QRScannerOverlayPainter(
        borderColor: AppTheme.primaryColor,
        borderRadius: 12,
        borderLength: 40,
        borderWidth: 4,
        cutOutSize: MediaQuery.of(context).size.width * 0.7,
        overlayColor: Colors.black.withOpacity(0.5),
      ),
      child: Container(),
    );
  }

  Widget _buildInstructions() {
    return Positioned(
      top: MediaQuery.of(context).size.height * 0.15,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Position QR code within the frame',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildControlButton(
              icon: isTorchOn ? Icons.flash_on : Icons.flash_off,
              label: 'Flash',
              onTap: _toggleTorch,
            ),
            _buildControlButton(
              icon: Icons.flip_camera_ios,
              label: 'Flip',
              onTap: _switchCamera,
            ),
            _buildControlButton(
              icon: Icons.close,
              label: 'Cancel',
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (!isScanned && mounted) {
      final List<Barcode> barcodes = capture.barcodes;
      for (final barcode in barcodes) {
        if (barcode.rawValue != null && barcode.rawValue!.isNotEmpty) {
          setState(() {
            isScanned = true;
          });

          // Provide haptic feedback
          // HapticFeedback.lightImpact();

          // Call the callback
          widget.onScan(barcode.rawValue!);

          // Close the scanner
          Navigator.pop(context);
          break;
        }
      }
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await controller.toggleTorch();
      if (mounted) {
        setState(() {
          isTorchOn = !isTorchOn;
        });
      }
    } catch (e) {
      _showSnackBar('Failed to toggle flash');
    }
  }

  Future<void> _switchCamera() async {
    try {
      await controller.switchCamera();
    } catch (e) {
      _showSnackBar('Failed to switch camera');
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.primaryColor,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }
}

// FIXED: Changed from ShapeBorder to CustomPainter to properly show camera view
class QRScannerOverlayPainter extends CustomPainter {
  final Color borderColor;
  final double borderWidth;
  final Color overlayColor;
  final double borderRadius;
  final double borderLength;
  final double cutOutSize;

  const QRScannerOverlayPainter({
    this.borderColor = Colors.white,
    this.borderWidth = 3.0,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 80),
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutSize = 250,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final borderOffset = borderWidth / 2;
    final cutOutWidth = cutOutSize;
    final cutOutHeight = cutOutSize;

    final cutOutRect = Rect.fromLTWH(
      width / 2 - cutOutWidth / 2,
      height / 2 - cutOutHeight / 2,
      cutOutWidth,
      cutOutHeight,
    );

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final overlayPaint = Paint()..color = overlayColor;

    // Create path for overlay with cutout
    final overlayPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, width, height))
      ..addRRect(
        RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)),
      )
      ..fillType = PathFillType.evenOdd;

    // Draw overlay background (this leaves the cutout transparent for camera view)
    canvas.drawPath(overlayPath, overlayPaint);

    // Draw corner borders
    _drawCornerBorders(
      canvas,
      cutOutRect,
      borderPaint,
      borderLength,
      borderRadius,
    );
  }

  void _drawCornerBorders(
    Canvas canvas,
    Rect rect,
    Paint paint,
    double borderLength,
    double borderRadius,
  ) {
    final path = Path();

    // Top left corner
    path.moveTo(rect.left, rect.top + borderLength);
    path.lineTo(rect.left, rect.top + borderRadius);
    if (borderRadius > 0) {
      path.arcToPoint(
        Offset(rect.left + borderRadius, rect.top),
        radius: Radius.circular(borderRadius),
      );
    }
    path.lineTo(rect.left + borderLength, rect.top);

    // Top right corner
    path.moveTo(rect.right - borderLength, rect.top);
    path.lineTo(rect.right - borderRadius, rect.top);
    if (borderRadius > 0) {
      path.arcToPoint(
        Offset(rect.right, rect.top + borderRadius),
        radius: Radius.circular(borderRadius),
      );
    }
    path.lineTo(rect.right, rect.top + borderLength);

    // Bottom right corner
    path.moveTo(rect.right, rect.bottom - borderLength);
    path.lineTo(rect.right, rect.bottom - borderRadius);
    if (borderRadius > 0) {
      path.arcToPoint(
        Offset(rect.right - borderRadius, rect.bottom),
        radius: Radius.circular(borderRadius),
      );
    }
    path.lineTo(rect.right - borderLength, rect.bottom);

    // Bottom left corner
    path.moveTo(rect.left + borderLength, rect.bottom);
    path.lineTo(rect.left + borderRadius, rect.bottom);
    if (borderRadius > 0) {
      path.arcToPoint(
        Offset(rect.left, rect.bottom - borderRadius),
        radius: Radius.circular(borderRadius),
      );
    }
    path.lineTo(rect.left, rect.bottom - borderLength);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
