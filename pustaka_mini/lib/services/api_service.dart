// File: lib/services/api_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book_model.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  @override
  String toString() => message;
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Sesi berakhir. Silakan login kembali.');
}

abstract class _PrefKeys {
  static const String authToken = 'auth_token';
}

// ── Konstanta mock — ubah ke false jika sudah pakai API nyata ──
const bool _useMock = false;
const String _mockToken = 'mock_jwt_token_dev';

class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:3000/v1';

  // ─── Token Management ─────────────────────────────────────────────────────

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_PrefKeys.authToken, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_PrefKeys.authToken);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_PrefKeys.authToken);
  }

  Future<Map<String, String>> _buildAuthHeaders() async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw const UnauthorizedException();
    return {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.authorizationHeader: 'Bearer $token',
    };
  }

  // ─── Mock Data ────────────────────────────────────────────────────────────

  List<BookModel> _getMockBooks() {
    return [
      BookModel(id: 1, judul: 'Bumi Manusia', penulis: 'Pramoedya Ananta Toer',
          kategori: 'Fiksi',
          urlCoverBuku: 'https://picsum.photos/seed/bumi/200/300'),
      BookModel(id: 2, judul: 'Sapiens', penulis: 'Yuval Noah Harari',
          kategori: 'Non-Fiksi',
          urlCoverBuku: 'https://picsum.photos/seed/sapiens/200/300'),
      BookModel(id: 3, judul: 'Laskar Pelangi', penulis: 'Andrea Hirata',
          kategori: 'Fiksi',
          urlCoverBuku: 'https://picsum.photos/seed/laskar/200/300'),
      BookModel(id: 4, judul: 'Atomic Habits', penulis: 'James Clear',
          kategori: 'Non-Fiksi',
          urlCoverBuku: 'https://picsum.photos/seed/atomic/200/300'),
      BookModel(id: 5, judul: 'Pulang', penulis: 'Tere Liye',
          kategori: 'Fiksi',
          urlCoverBuku: 'https://picsum.photos/seed/pulang/200/300'),
      BookModel(id: 6, judul: 'Ikigai', penulis: 'Héctor García',
          kategori: 'Non-Fiksi',
          urlCoverBuku: 'https://picsum.photos/seed/ikigai/200/300'),
    ];
  }

  // ─── API Calls ────────────────────────────────────────────────────────────

  Future<void> login({
    required String username,
    required String password,
  }) async {
    // ── Mock bypass ──────────────────────────────────────────────────────────
    if (_useMock) {
      await Future.delayed(const Duration(seconds: 1)); // Simulasi network delay
      if (username == 'admin' && password == 'admin123') {
        await saveToken(_mockToken);
        return;
      } else {
        throw const ApiException('Username atau password salah.');
      }
    }
    // ── Kode HTTP nyata (aktif jika _useMock = false) ─────────────────────
    final uri = Uri.parse('$_baseUrl/login');
    try {
      final response = await http
          .post(uri,
              headers: {HttpHeaders.contentTypeHeader: 'application/json'},
              body: jsonEncode({'username': username, 'password': password}))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final token = body['token'] as String?;
        if (token == null || token.isEmpty) {
          throw const ApiException('Token tidak valid dari server.');
        }
        await saveToken(token);
      } else if (response.statusCode == 401) {
        throw const ApiException('Username atau password salah.');
      } else {
        throw ApiException('Login gagal. Kode error: ${response.statusCode}');
      }
    } on SocketException {
      throw const ApiException('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Terjadi kesalahan tak terduga: $e');
    }
  }

  Future<List<BookModel>> getBooks() async {
    // ── Mock bypass ──────────────────────────────────────────────────────────
    if (_useMock) {
      await Future.delayed(const Duration(seconds: 1)); // Simulasi network delay
      final token = await getToken();
      if (token == _mockToken) return _getMockBooks();
      throw const UnauthorizedException();
    }
    // ── Kode HTTP nyata (aktif jika _useMock = false) ─────────────────────
    final uri = Uri.parse('$_baseUrl/books');
    try {
      final headers = await _buildAuthHeaders();
      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
        return jsonList
            .map((item) => BookModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 401) {
        throw const UnauthorizedException();
      } else {
        throw ApiException('Gagal memuat buku. Kode error: ${response.statusCode}');
      }
    } on SocketException {
      throw const ApiException('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Terjadi kesalahan tak terduga: $e');
    }
  }
}