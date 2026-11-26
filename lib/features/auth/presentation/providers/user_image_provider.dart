import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_vaccine_app/config/constants/environment.dart';

class PickedPhotoData {
  final Uint8List bytes;
  final String fileName;

  PickedPhotoData({
    required this.bytes,
    required this.fileName,
  });
}

final userImageProvider =
    StateNotifierProvider<UserImageNotifier, PickedPhotoData?>((ref) {
  return UserImageNotifier();
});

class UserImageNotifier extends StateNotifier<PickedPhotoData?> {
  UserImageNotifier() : super(null);

  final ImagePicker _picker = ImagePicker();
  final dio = Dio(
    BaseOptions(
      baseUrl: Environment.apiUrl,
    ),
  );

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final name = pickedFile.name.isNotEmpty
          ? pickedFile.name
          : 'profile_image.jpg';

      state = PickedPhotoData(
        bytes: bytes,
        fileName: name,
      );
    }
  }

  Future<bool> uploadImage(String token) async {
    if (state == null) return false;

    final extension = state!.fileName.split('.').last.toLowerCase();
    final subtype = (extension == 'png') ? 'png' : 'jpeg';

   final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        state!.bytes,
        filename: state!.fileName,
      ),
    }); 

    final response = await dio.post(
      '/api/Auth/update-user-photo-profile',
      data: formData,
      options: Options(
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to upload image');
    }

    return true;
  }

  void clearImage() {
    state = null;
  }
}