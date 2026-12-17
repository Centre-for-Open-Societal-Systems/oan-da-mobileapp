import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A signed consent PDF chosen by the farmer.
class ConsentFormFile {
  const ConsentFormFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

abstract class ConsentFormPicker {
  Future<ConsentFormFile?> pickPdf();
}

class FileConsentFormPicker implements ConsentFormPicker {
  const FileConsentFormPicker();

  @override
  Future<ConsentFormFile?> pickPdf() async {
    final PlatformFile? file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const <String>['pdf'],
    );
    if (file == null) {
      return null;
    }
    final String name = file.name.trim();
    if (!name.toLowerCase().endsWith('.pdf')) {
      return null;
    }
    final Uint8List bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      return null;
    }
    return ConsentFormFile(name: name, bytes: bytes);
  }
}

final consentFormPickerProvider = Provider<ConsentFormPicker>(
  (Ref ref) => const FileConsentFormPicker(),
);
