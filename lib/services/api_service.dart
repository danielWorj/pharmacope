import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiService {
  // Android émulateur → 10.0.2.2 | Appareil physique → IP de ta machine
  static const String _baseUrl = 'http://10.0.2.2:5000/api';

  // ── Détection ──────────────────────────────────────────
  Future<DetectionResult> detecterPlante(File imageFile) async {
    final uri = Uri.parse('$_baseUrl/detection');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode != 200) {
      throw Exception('Erreur PlantNet: ${response.body}');
    }
    return DetectionResult.fromJson(jsonDecode(response.body));
  }

  // ── Plantes ────────────────────────────────────────────
  Future<List<Plante>> getPlantes() async {
    final res = await http.get(Uri.parse('$_baseUrl/plantes'));
    return (jsonDecode(res.body) as List).map((p) => Plante.fromJson(p)).toList();
  }

  Future<Plante> getPlanteById(int id) async {
    final res = await http.get(Uri.parse('$_baseUrl/plantes/$id'));
    return Plante.fromJson(jsonDecode(res.body));
  }

  Future<Plante> createPlante(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/plantes'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return Plante.fromJson(jsonDecode(res.body));
  }

  Future<Plante> updatePlante(int id, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse('$_baseUrl/plantes/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return Plante.fromJson(jsonDecode(res.body));
  }

  Future<void> deletePlante(int id) async {
    await http.delete(Uri.parse('$_baseUrl/plantes/$id'));
  }

  // ── Maladies ───────────────────────────────────────────
  Future<List<Maladie>> getMaladies() async {
    final res = await http.get(Uri.parse('$_baseUrl/maladies'));
    return (jsonDecode(res.body) as List).map((m) => Maladie.fromJson(m)).toList();
  }

  Future<Maladie> getMaladieById(int id) async {
    final res = await http.get(Uri.parse('$_baseUrl/maladies/$id'));
    return Maladie.fromJson(jsonDecode(res.body));
  }

  Future<List<Plante>> getPlantesByMaladie(int maladieId) async {
    final res = await http.get(Uri.parse('$_baseUrl/maladies/$maladieId/plantes'));
    return (jsonDecode(res.body) as List).map((p) => Plante.fromJson(p)).toList();
  }
}