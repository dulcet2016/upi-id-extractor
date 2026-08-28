// Create app icon: dart create_icon.dart
import 'dart:io';
import 'dart:ui' as ui;

void main() async {
  const size = 512;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  
  canvas.drawColor(const ui.Color(0xFFF8F4FF), ui.BlendMode.src);
  
  final paint = ui.Paint()
    ..color = const ui.Color(0xFFAB8CE3);
  
  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      const ui.Rect.fromLTWH(100, 100, 312, 312),
      const ui.Radius.circular(60),
    ),
    paint,
  );
  
  paint.color = const ui.Color(0xFFFFFFFF);
  
  // QR Blocks
  const blockSize = 32;
  const margin = 140;
  
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      canvas.drawRect(
        ui.Rect.fromLTWH(
          margin + i * blockSize * 3,
          margin + j * blockSize * 3,
          blockSize,
          blockSize,
        ),
        paint,
      );
    }
  }
  
  canvas.drawLine(
    const ui.Offset(180, 256),
    const ui.Offset(336, 256),
    paint..strokeWidth = 8,
  );
  
  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  
  Directory('assets').createSync(recursive: true);
  final file = File('assets/icon.png');
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  
  print('Icon saved to assets/icon.png');
}
