import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

Future<String> persistProfileImage(XFile image) async {
  final bytes = await image.readAsBytes();
  return 'data:image/jpeg;base64,${base64Encode(bytes)}';
}

Future<bool> profileImageExists(String path) async =>
    path.startsWith('data:image/');

ImageProvider<Object> profileImageProvider(String path) {
  final encoded = path.substring(path.indexOf(',') + 1);
  return MemoryImage(base64Decode(encoded));
}
