import 'dart:convert';
import 'package:http/http.dart' as http;

class PsgcUnit {
  final String code, name;
  PsgcUnit({required this.code, required this.name});
  factory PsgcUnit.fromJson(Map<String, dynamic> j) => PsgcUnit(code: j['code'], name: j['name']);
}

class PsgcService {
  static const _base = 'https://psgc.gitlab.io/api';
  static const _h = {'Accept': 'application/json'};

  Future<List<PsgcUnit>> getRegions() async {
    final r = await http.get(Uri.parse('$_base/regions/'), headers: _h);
    return (jsonDecode(r.body) as List).map((e) => PsgcUnit.fromJson(e)).toList();
  }

  Future<List<PsgcUnit>> getCitiesByRegion(String code) async {
    final r = await http.get(Uri.parse('$_base/regions/$code/cities-municipalities/'), headers: _h);
    return (jsonDecode(r.body) as List).map((e) => PsgcUnit.fromJson(e)).toList();
  }

  Future<List<PsgcUnit>> getBarangaysByCity(String code) async {
    final r = await http.get(Uri.parse('$_base/cities-municipalities/$code/barangays/'), headers: _h);
    return (jsonDecode(r.body) as List).map((e) => PsgcUnit.fromJson(e)).toList();
  }
}