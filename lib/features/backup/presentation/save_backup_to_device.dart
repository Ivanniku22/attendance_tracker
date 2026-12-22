import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Opens the phone's "Save as" screen so the user can choose where to keep
/// the backup. Returns true if it was saved, false if they cancelled.
Future<bool> saveBackupToDevice({
  required String fileName,
  required String json,
}) async {
  final bytes = Uint8List.fromList(utf8.encode(json));

  final saved = await FilePicker.saveFile(
    fileName: fileName,
    bytes: bytes,
  );

  return saved != null;
}