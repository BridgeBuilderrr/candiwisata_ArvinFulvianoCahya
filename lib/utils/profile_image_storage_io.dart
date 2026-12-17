import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

Future<String> persistProfileImage(XFile image) async {
  final directory = await getApplicationSupportDirectory();
  final destination = File(
    '${directory.path}${Platform.pathSeparator}profile_image',
  );
  await File(image.path).copy(destination.path);
  return destination.path;
}

Future<bool> profileImageExists(String path) => File(path).exists();

ImageProvider<Object> profileImageProvider(String path) =>
    FileImage(File(path));
