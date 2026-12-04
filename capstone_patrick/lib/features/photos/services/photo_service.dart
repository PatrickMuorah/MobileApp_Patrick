import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class PhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<File?> takePhoto() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) return null;

      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'event_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final targetFile = File(p.join(dir.path, fileName));
      
      final savedFile = await File(picked.path).copy(targetFile.path);
      return savedFile;
    } catch (e) {
      return null;
    }
  }

  Future<void> deletePhoto(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }
}