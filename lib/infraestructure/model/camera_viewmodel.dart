import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraViewModel extends ChangeNotifier {

  CameraController? cameraController;
  bool isCameraInitialized = false;
  bool _isProcessingImage = false;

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
        if (_isProcessingImage) return; // Evita procesar múltiples imágenes al mismo tiempo
        _isProcessingImage = true;

        try {} catch (e) {
          print('Error al procesar la imagen: $e');
        } finally {
          _isProcessingImage = false;
        }
      });
    }
  }

}