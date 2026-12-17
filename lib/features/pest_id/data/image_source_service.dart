import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

enum PestPhotoSource { camera, gallery }

/// Reads a photo from the camera or gallery. The bytes stay on the device.
abstract class PestPhotoPicker {
  const PestPhotoPicker();

  Future<Uint8List?> pick(PestPhotoSource source);

  /// Recovers a photo when Android closes the app while the camera or gallery
  /// is open. Other platforms return null.
  Future<Uint8List?> recover() async => null;
}

class PluginPestPhotoPicker extends PestPhotoPicker {
  const PluginPestPhotoPicker();

  static final ImagePicker _picker = ImagePicker();

  /// Android 13–15 only open the system photo picker when this is set.
  /// Android 16+ uses it automatically. The legacy gallery intent can return
  /// without the chosen image.
  static void _useAndroidPhotoPicker() {
    final ImagePickerPlatform implementation = ImagePickerPlatform.instance;
    if (implementation is ImagePickerAndroid) {
      implementation.useAndroidPhotoPicker = true;
    }
  }

  @override
  Future<Uint8List?> pick(PestPhotoSource source) async {
    _useAndroidPhotoPicker();
    final ImageSource imageSource = _imageSource(source);
    try {
      return await _read(
        _picker.pickImage(
          source: imageSource,
          imageQuality: 80,
          maxWidth: 640,
          maxHeight: 640,
          requestFullMetadata: false,
        ),
      );
    } on StateError {
      if (imageSource != ImageSource.camera) {
        rethrow;
      }
      return _read(
        _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
          maxWidth: 640,
          maxHeight: 640,
          requestFullMetadata: false,
        ),
      );
    }
  }

  /// Desktop builds have no system camera. Capture then uses the file picker.
  ImageSource _imageSource(PestPhotoSource source) {
    if (source == PestPhotoSource.gallery) {
      return ImageSource.gallery;
    }
    if (_picker.supportsImageSource(ImageSource.camera)) {
      return ImageSource.camera;
    }
    return ImageSource.gallery;
  }

  @override
  Future<Uint8List?> recover() async {
    try {
      final LostDataResponse response = await _picker.retrieveLostData();
      if (response.isEmpty) {
        return null;
      }
      final PlatformException? error = response.exception;
      if (error != null) {
        throw error;
      }
      final List<XFile>? files = response.files;
      final XFile? file = files != null && files.isNotEmpty
          ? files.last
          : response.file;
      return await _readBytes(file);
    } on UnimplementedError {
      return null;
    }
  }

  Future<Uint8List?> _read(Future<XFile?> selection) async {
    return _readBytes(await selection);
  }

  Future<Uint8List?> _readBytes(XFile? file) async {
    if (file == null) {
      return null;
    }
    final Uint8List bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      return null;
    }
    return bytes;
  }
}

final pestPhotoPickerProvider = Provider<PestPhotoPicker>(
  (Ref ref) => const PluginPestPhotoPicker(),
);
