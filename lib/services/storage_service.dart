import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Uploads a profile image to 'users/profile_images/{userId}.jpg'
  /// Returns the download URL, or null if the upload failed.
  Future<String?> uploadProfileImage(String userId, XFile imageFile) async {
    try {
      final Uint8List fileBytes = await imageFile.readAsBytes();
      final Reference ref = _storage.ref().child('users/profile_images/$userId.jpg');
      
      // Specify content type so it renders correctly in browsers instead of downloading
      final SettableMetadata metadata = SettableMetadata(contentType: 'image/jpeg');

      final UploadTask uploadTask = ref.putData(fileBytes, metadata);
      final TaskSnapshot snapshot = await uploadTask;
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('StorageService uploadProfileImage error: $e');
      return null;
    }
  }

  /// Uploads a product image to 'products/images/{fileName}'
  /// Returns the download URL, or null if the upload failed.
  Future<String?> uploadProductImage(String fileName, XFile imageFile) async {
    try {
      final Uint8List fileBytes = await imageFile.readAsBytes();
      
      // Keep original file extension or default to .jpg
      final String fileExtension = imageFile.name.split('.').last;
      final String finalFileName = fileName.contains('.') ? fileName : '$fileName.$fileExtension';

      final Reference ref = _storage.ref().child('products/images/$finalFileName');
      final SettableMetadata metadata = SettableMetadata(contentType: 'image/jpeg');

      final UploadTask uploadTask = ref.putData(fileBytes, metadata);
      final TaskSnapshot snapshot = await uploadTask;
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('StorageService uploadProductImage error: $e');
      return null;
    }
  }
}
