import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';

late List<CameraDescription> cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const UPIQRApp());
}

class UPIQRApp extends StatelessWidget {
  const UPIQRApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UPI QR Scanner',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFFF8F4FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F4FF),
          elevation: 0,
        ),
      ),
      home: const ScannerScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _controller;
  bool _isScanning = false;
  String _upiId = '';
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      _controller = CameraController(
        cameras[0],
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await _controller!.initialize();
      setState(() {});
    }
  }

  Future<void> _startScanning() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      await _initCamera();
      return;
    }

    setState(() => _isScanning = true);
    final barcodeScanner = BarcodeScanner();

    _controller!.startImageStream((image) async {
      if (!_isScanning) return;

      final inputImage = InputImage.fromBytes(
        bytes: image.planes[0].bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.nv21,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final barcodes = await barcodeScanner.processImage(inputImage);
      for (final barcode in barcodes) {
        final data = barcode.rawValue ?? '';
        if (data.contains('@')) {
          await _stopScanning();
          final upi = _extractUPI(data);
          if (upi.isNotEmpty) {
            setState(() {
              _upiId = upi;
              _history.add(upi);
            });
            Fluttertoast.showToast(msg: "UPI ID found!");
            barcodeScanner.close();
            return;
          }
        }
      }
    });
  }

  String _extractUPI(String data) {
    final patterns = [
      RegExp(r'[\w.\-+]+@[\w.\-]+'),
      RegExp(r'pa=([^&]+)', caseSensitive: false),
      RegExp(r'PA:([^&\s]+)', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(data);
      if (match != null) {
        return match.group(1) ?? match.group(0) ?? '';
      }
    }
    return '';
  }

  Future<void> _stopScanning() async {
    setState(() => _isScanning = false);
    await _controller?.stopImageStream();
  }

  Future<void> _copyUPI() async {
    if (_upiId.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: _upiId));
      Fluttertoast.showToast(msg: "Copied to clipboard!");
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "UPI QR Scanner",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Camera Preview
              Container(
                height: 280,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.deepPurple[100]!),
                ),
                child: _controller != null && _controller!.value.isInitialized
                    ? CameraPreview(_controller!)
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, size: 60),
                            SizedBox(height: 10),
                            Text("Camera Ready"),
                          ],
                        ),
                      ),
              ),

              const SizedBox(height: 20),

              // Scan Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isScanning ? _stopScanning : _startScanning,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isScanning ? Colors.redAccent : Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isScanning ? "Stop Scanning" : "Start Scanning",
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Result Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  border: Border.all(color: Colors.deepPurple[100]!),
                ),
                child: Column(
                  children: [
                    const Text(
                      "Scanned Result",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 10),

                    SelectableText(
                      _upiId.isEmpty ? "No UPI scanned yet" : _upiId,
                      style: TextStyle(
                        fontSize: _upiId.isEmpty ? 18 : 22,
                        fontWeight:
                            _upiId.isEmpty ? FontWeight.normal : FontWeight.bold,
                        color: _upiId.isEmpty ? Colors.grey : Colors.purple[800],
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _upiId.isEmpty ? null : _copyUPI,
                          icon: const Icon(Icons.copy, size: 20),
                          label: const Text("Copy"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[700],
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 15),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() => _upiId = '');
                          },
                          icon: const Icon(Icons.clear, size: 20),
                          label: const Text("Clear"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[700],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Info Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.green),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Works 100% offline - No internet required",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
