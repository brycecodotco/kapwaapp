import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CloudinaryService {
  Future<String?> uploadPhoto(File file) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.cloudinary.com/v1_1/dy69mcc4/image/upload'),
    )
      ..fields['upload_preset'] = 'kapwaapp'
      ..files.add(await http.MultipartFile.fromPath('file', file.path));
    final res = await req.send();
    if (res.statusCode == 200) {
      return jsonDecode(await res.stream.bytesToString())['secure_url'];
    }
    return null;
  }
}