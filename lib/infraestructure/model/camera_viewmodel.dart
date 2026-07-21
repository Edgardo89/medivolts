import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class CameraViewModel extends ChangeNotifier {
  CameraController? cameraController;
  bool isCameraInitialized = false;
  bool _isProcessingImage = false;
  final textRecognizer = TextRecognizer();

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();
    final camaraTrasera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
    );

    if (cameras.isNotEmpty) {
      cameraController = CameraController(
        camaraTrasera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await cameraController!.initialize();

      isCameraInitialized = true;
      notifyListeners();

      cameraController!.startImageStream((CameraImage image) async {
        // Aquí puedes procesar la imagen capturada en tiempo real
        if (_isProcessingImage) {
          return; // Evita procesar múltiples imágenes al mismo tiempo
        }
        _isProcessingImage = true;

        try {
          // Convertimos la imagen al formato correcto
          final inputImage = _convertirAInputImage(image);

          // Extraemos el texto
          final reconizedText = await textRecognizer.processImage(inputImage!);

          // Creamos el patron con el patron que diseñamos
          final regex = RegExp(r'\d{5}\.\d');

          // Le pedimos que busque el patron en el texto extraido
          final coincidencia = regex.firstMatch(reconizedText.text);

          if (coincidencia != null) {
            final kwhLeidos = coincidencia.group(0)!;
            notifyListeners(); // Notifica a los listeners que se ha actualizado el valor

            cameraController!
                .stopImageStream(); // Detenemos el stream de la cámara
          } else {
            print('No se encontró el patrón en el texto.');
          }
        } catch (e) {
          print('Error al procesar la imagen: $e');
        } finally {
          _isProcessingImage = false;
        }
      });
    }
  }

  InputImage? _convertirAInputImage(CameraImage image) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final Size imageSize = Size(
      image.width.toDouble(),
      image.height.toDouble(),
    );

    // Creamos los metadatos de la imagen para que ML Kit la entienda
    final metadata = InputImageMetadata(
      size: imageSize,
      rotation:
          InputImageRotation.rotation90deg, // Asumimos teléfono en vertical
      format: InputImageFormat.nv21, // Formato estándar
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }
}
