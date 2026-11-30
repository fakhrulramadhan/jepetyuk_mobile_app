import 'dart:io';

import 'package:camera/camera.dart' as camera_plugin;
import 'package:flutter/material.dart';

enum CameraLens { front, back, external }

class CameraDeviceInfo {
  const CameraDeviceInfo({required this.name, required this.lens});

  final String name;
  final CameraLens lens;
}

abstract interface class CameraDevice {
  CameraDeviceInfo get info;
  bool get isInitialized;
  Widget buildPreview();
  Future<void> initialize();
  Future<File> takePicture();
  Future<void> dispose();
}

abstract interface class CameraGateway {
  Future<List<CameraDevice>> availableCameras();
}

class PluginCameraGateway implements CameraGateway {
  const PluginCameraGateway();

  @override
  Future<List<CameraDevice>> availableCameras() async {
    final descriptions = await camera_plugin.availableCameras();
    return descriptions.map(_PluginCameraDevice.new).toList(growable: false);
  }
}

class _PluginCameraDevice implements CameraDevice {
  _PluginCameraDevice(camera_plugin.CameraDescription description)
    : _description = description,
      _controller = camera_plugin.CameraController(
        description,
        camera_plugin.ResolutionPreset.high,
        enableAudio: false,
      );

  final camera_plugin.CameraDescription _description;
  final camera_plugin.CameraController _controller;

  @override
  CameraDeviceInfo get info => CameraDeviceInfo(
    name: _description.name,
    lens: switch (_description.lensDirection) {
      camera_plugin.CameraLensDirection.front => CameraLens.front,
      camera_plugin.CameraLensDirection.back => CameraLens.back,
      camera_plugin.CameraLensDirection.external => CameraLens.external,
    },
  );

  @override
  bool get isInitialized => _controller.value.isInitialized;

  @override
  Widget buildPreview() => camera_plugin.CameraPreview(_controller);

  @override
  Future<void> initialize() => _controller.initialize();

  @override
  Future<File> takePicture() async {
    final image = await _controller.takePicture();
    return File(image.path);
  }

  @override
  Future<void> dispose() => _controller.dispose();
}
