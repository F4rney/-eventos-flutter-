import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/evento.dart';
import '../models/palestrante.dart';
import '../models/participante.dart';

class ApiService {
  final String baseUrl;
  final http.Client client;
  final Map<String, String> _headers = {'Content-Type': 'application/json'};

  ApiService({required this.baseUrl, http.Client? client}) : client = client ?? http.Client();

  Future<List<Evento>> fetchEventos() async {
    final uri = Uri.parse('$baseUrl/api/eventos');
    try {
      final res = await client.get(uri);
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        return list.map((e) => Evento.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<Evento> createEvento(Evento evento) async {
    final uri = Uri.parse('$baseUrl/api/eventos');
    final res = await client.post(uri, headers: _headers, body: jsonEncode(evento.toJson()));
    if (res.statusCode == 201 || res.statusCode == 200) {
      return Evento.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    } else {
      throw Exception('Erro ao criar evento: ${res.statusCode}');
    }
  }

  Future<List<Palestrante>> fetchPalestrantes() async {
    final uri = Uri.parse('$baseUrl/api/palestrantes');
    try {
      final res = await client.get(uri);
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        return list.map((e) => Palestrante.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<List<Participante>> fetchParticipantes() async {
    final uri = Uri.parse('$baseUrl/api/participantes');
    try {
      final res = await client.get(uri);
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        return list.map((e) => Participante.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<Palestrante> createPalestrante(Palestrante palestrante) async {
    final uri = Uri.parse('$baseUrl/api/palestrantes');
    final res = await client.post(uri, headers: _headers, body: jsonEncode(palestrante.toJson()));
    if (res.statusCode == 201 || res.statusCode == 200) {
      return Palestrante.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    } else {
      throw Exception('Erro ao criar palestrante: ${res.statusCode}');
    }
  }

  Future<Participante> createParticipante(Participante participante) async {
    final uri = Uri.parse('$baseUrl/api/participantes');
    final res = await client.post(uri, headers: _headers, body: jsonEncode(participante.toJson()));
    if (res.statusCode == 201 || res.statusCode == 200) {
      return Participante.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    } else {
      throw Exception('Erro ao criar participante: ${res.statusCode}');
    }
  }

  Future<Evento> updateEvento(int id, Evento evento) async {
    final uri = Uri.parse('$baseUrl/api/eventos/$id');
    final res = await client.put(uri, headers: _headers, body: jsonEncode(evento.toJson()));
    if (res.statusCode == 200) {
      return Evento.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    } else {
      throw Exception('Erro ao atualizar evento: ${res.statusCode}');
    }
  }

  Future<void> deleteEvento(int id) async {
    final uri = Uri.parse('$baseUrl/api/eventos/$id');
    final res = await client.delete(uri);
    if (res.statusCode != 204) {
      throw Exception('Erro ao deletar evento: ${res.statusCode}');
    }
  }

  Future<Palestrante> updatePalestrante(int id, Palestrante palestrante) async {
    final uri = Uri.parse('$baseUrl/api/palestrantes/$id');
    final res = await client.put(uri, headers: _headers, body: jsonEncode(palestrante.toJson()));
    if (res.statusCode == 200) {
      return Palestrante.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    } else {
      throw Exception('Erro ao atualizar palestrante: ${res.statusCode}');
    }
  }

  Future<void> deletePalestrante(int id) async {
    final uri = Uri.parse('$baseUrl/api/palestrantes/$id');
    final res = await client.delete(uri);
    if (res.statusCode != 204) {
      throw Exception('Erro ao deletar palestrante: ${res.statusCode}');
    }
  }

  Future<Participante> updateParticipante(int id, Participante participante) async {
    final uri = Uri.parse('$baseUrl/api/participantes/$id');
    final res = await client.put(uri, headers: _headers, body: jsonEncode(participante.toJson()));
    if (res.statusCode == 200) {
      return Participante.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    } else {
      throw Exception('Erro ao atualizar participante: ${res.statusCode}');
    }
  }

  Future<void> deleteParticipante(int id) async {
    final uri = Uri.parse('$baseUrl/api/participantes/$id');
    final res = await client.delete(uri);
    if (res.statusCode != 204) {
      throw Exception('Erro ao deletar participante: ${res.statusCode}');
    }
  }
}
