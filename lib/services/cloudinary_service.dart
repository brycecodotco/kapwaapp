import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  static const _cloudName = 'dy69mcc4';       
  static const _uploadPreset = 'kapwaapp'; 

  Future<String?> uploadPhoto(File file) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload'),
    )
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final res = await req.send();
    if (res.statusCode == 200) {
      return jsonDecode(await res.stream.bytesToString())['secure_url'];
    }
    return null;
  }

  Future<String?> uploadXFile(XFile file) async {
    final bytes = await file.readAsBytes();
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload'),
    )
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));

    final res = await req.send();
    if (res.statusCode == 200) {
      return jsonDecode(await res.stream.bytesToString())['secure_url'];
    }
    return null;
  }
}