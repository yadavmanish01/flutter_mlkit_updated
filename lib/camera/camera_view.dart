import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraView extends StatefulWidget {
  const CameraView({super.key});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? _controller;

  List<CameraDescription> _cameras = [];

  bool _isLoading = true;

  // Flag to prevent processing multiple frames at the same time
  bool _isProcessingFrame = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  /// Initializes camera and starts image stream
  Future<void> _initializeCamera() async {
    try {
      // Get available cameras
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        throw Exception("No cameras available");
      }

      // Create controller for back camera
      _controller = CameraController(
        _cameras[0],
        ResolutionPreset.medium, // medium is better for streaming performance
        enableAudio: false,
      );

      // Initialize controller
      await _controller!.initialize();

      // Start image stream AFTER initialization
      await _startImageStream();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Camera init error: $e");
    }
  }

  /// Starts camera image stream (continuous frames)
  Future<void> _startImageStream() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    // Prevent starting stream multiple times
    if (_controller!.value.isStreamingImages) return;

    await _controller!.startImageStream((CameraImage image) async {
      // Avoid processing next frame until current is done
      if (_isProcessingFrame) return;

      _isProcessingFrame = true;

      try {
        // This is where you process each frame
        // Example: send image to ML model (face detection, etc.)

        _processCameraImage(image);

      } catch (e) {
        debugPrint("Frame processing error: $e");
      } finally {
        _isProcessingFrame = false;
      }
    });
  }

  /// Example function to process each frame
  void _processCameraImage(CameraImage image) {
    // CameraImage contains:
    // - image.width
    // - image.height
    // - image.planes (YUV data)

    // You can convert this to InputImage (ML Kit)
    // or TensorImage (TFLite)

    debugPrint("Frame received: ${image.width} x ${image.height}");
  }

  /// Stop stream when needed (important for switching camera or dispose)
  Future<void> _stopImageStream() async {
    if (_controller != null && _controller!.value.isStreamingImages) {
      await _controller!.stopImageStream();
    }
  }

  @override
  void dispose() {
    _stopImageStream();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SizedBox.expand(
        child: CameraPreview(_controller!),
      ),
    );
  }
}