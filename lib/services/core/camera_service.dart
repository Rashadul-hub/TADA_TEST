import 'package:image_picker/image_picker.dart';

class CameraService {
  static final ImagePicker _picker = ImagePicker();

  /// Captures an image from the camera and returns the file path.
  static Future<String?> capturePhoto({
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    int imageQuality = 85,
  }) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: preferredCameraDevice,
        imageQuality: imageQuality,
      );
      return photo?.path;
    } catch (e) {
      print('Error capturing photo: $e');
      return null;
    }
  }

  /// Picks an image from the gallery and returns the file path.
  static Future<String?> pickFromGallery({
    int imageQuality = 85,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: imageQuality,
      );
      return image?.path;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }
}
