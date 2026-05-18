import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';

import '../providers/crop_doctor_provider.dart';
import '../../../core/localization/app_strings.dart';
import 'result_screen.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  CameraController? _cameraController;
  final ImagePicker _picker = ImagePicker();
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.first,
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _cameraController!.initialize();
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      }
    } catch (e) {
      print("Error initializing camera: $e");
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _processImage(XFile image) async {
    final bytes = await image.readAsBytes();
    
    if (!mounted) return;

    // Navigate to results screen immediately to show loading
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(imageBytes: bytes)),
    );
    
    // Start analysis
    ref.read(cropDoctorProvider.notifier).analyzeImage(bytes);
  }

  Future<void> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    try {
      final XFile picture = await _cameraController!.takePicture();
      await _processImage(picture);
    } catch (e) {
      print("Error taking picture: $e");
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        await _processImage(image);
      }
    } catch (e) {
      print("Error picking image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(ref.watch(stringsProvider).t('crop_doctor')),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Camera Preview
          if (_isCameraInitialized)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.green)),

          // Scan Overlay
          Positioned.fill(
            child: CustomPaint(
              painter: ScannerOverlayPainter(),
            ),
          ),

          // Controls
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.photo_library, color: Colors.white, size: 30),
                    onPressed: _pickFromGallery,
                  ),
                  GestureDetector(
                    onTap: _takePicture,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.green, width: 4),
                        color: Colors.white.withOpacity(0.3),
                      ),
                      child: const Center(
                        child: Icon(Icons.camera_alt, color: Colors.white, size: 40),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.flash_on, color: Colors.white, size: 30),
                    onPressed: () {
                      // Toggle flash (mocked)
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.fill;

    // The whole screen with opacity
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // The cutout for scanning
    final cutoutWidth = size.width * 0.75;
    final cutoutHeight = cutoutWidth;
    final cutoutRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cutoutWidth,
      height: cutoutHeight,
    );

    paint.blendMode = BlendMode.clear;
    canvas.drawRRect(
      RRect.fromRectAndRadius(cutoutRect, const Radius.circular(20)),
      paint,
    );

    // Green scanning borders
    paint.blendMode = BlendMode.srcOver;
    paint.color = Colors.greenAccent;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 3;
    
    // Draw corners
    const double cornerLength = 30;
    
    // Top Left
    canvas.drawLine(cutoutRect.topLeft, cutoutRect.topLeft.translate(cornerLength, 0), paint);
    canvas.drawLine(cutoutRect.topLeft, cutoutRect.topLeft.translate(0, cornerLength), paint);
    
    // Top Right
    canvas.drawLine(cutoutRect.topRight, cutoutRect.topRight.translate(-cornerLength, 0), paint);
    canvas.drawLine(cutoutRect.topRight, cutoutRect.topRight.translate(0, cornerLength), paint);
    
    // Bottom Left
    canvas.drawLine(cutoutRect.bottomLeft, cutoutRect.bottomLeft.translate(cornerLength, 0), paint);
    canvas.drawLine(cutoutRect.bottomLeft, cutoutRect.bottomLeft.translate(0, -cornerLength), paint);
    
    // Bottom Right
    canvas.drawLine(cutoutRect.bottomRight, cutoutRect.bottomRight.translate(-cornerLength, 0), paint);
    canvas.drawLine(cutoutRect.bottomRight, cutoutRect.bottomRight.translate(0, -cornerLength), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
