import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:medivolts/infraestructure/model/camera_viewmodel.dart';
import 'package:provider/provider.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lector de KWh'),
      ),
      body: Center(
        child: Consumer<CameraViewModel>(
          builder: (context, cameraViewModel, child) {
            if (cameraViewModel.isCameraInitialized && cameraViewModel.cameraController != null) {
              return CameraPreview(cameraViewModel.cameraController!);
            }
            else {
              return ElevatedButton(
                onPressed: () async {
                  await cameraViewModel.initializeCamera();
                },
                child: const Text('Iniciar Cámara'),
              );
            }
          },
        ),
      ),
    );
  }
}