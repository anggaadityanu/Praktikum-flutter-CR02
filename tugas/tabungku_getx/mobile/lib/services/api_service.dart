import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/kegiatan.dart';

/// Alamat API. Lewat --dart-define=API_URL=... saat flutter run.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

const batasWaktu = Duration(seconds: 10);

/// Galat yang sudah diberi pesan ramah untuk ditampilkan ke pengguna.
class GalatApi implements Exception {
  final String pesan;
  final bool tokenKedaluwarsa;

  const GalatApi(this.pesan, {this.tokenKedaluwarsa = false});

  @override
  String toString() => pesan;
}

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Login memakai form: field `username` berisi email.
  /// Login tidak memakai token, jadi 401 di sini artinya password salah.
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _kirim(
      () => _client.post(
        Uri.parse('$apiUrl/auth/login'),
        body: {'username': email, 'password': password},
      ),
      pakaiToken: false,
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<Kegiatan>> ambilKegiatan(String token) async {
    final res = await _kirim(
      () => _client.get(
        Uri.parse('$apiUrl/kegiatan'),
        headers: _header(token),
      ),
    );
    final daftar = jsonDecode(res.body) as List<dynamic>;
    return daftar
        .map((j) => Kegiatan.dariJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<Kegiatan> ambilDetail(String token, int id) async {
    final res = await _kirim(
      () => _client.get(
        Uri.parse('$apiUrl/kegiatan/$id'),
        headers: _header(token),
      ),
    );
    return Kegiatan.dariJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Kegiatan> tambahKegiatan(
    String token, {
    required String judul,
    required DateTime tanggal,
    required Tipe tipe,
    required int nominal,
    required String kategori,
  }) async {
    final res = await _kirim(
      () => _client.post(
        Uri.parse('$apiUrl/kegiatan'),
        headers: {..._header(token), 'Content-Type': 'application/json'},
        body: jsonEncode({
          'judul': judul,
          'tanggal': _tanggalTeks(tanggal),
          'selesai': false,
          'tipe': tipe.name,
          'nominal': nominal,
          'kategori': kategori,
        }),
      ),
    );
    return Kegiatan.dariJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Map<String, String> _header(String token) => {'Authorization': 'Bearer $token'};

  String _tanggalTeks(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-'
      '${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

  /// Menjalankan satu permintaan dan menerjemahkan galat jaringan serta status HTTP.
  Future<http.Response> _kirim(
    Future<http.Response> Function() kirim, {
    bool pakaiToken = true,
  }) async {
    try {
      final res = await kirim().timeout(batasWaktu);
      if (res.statusCode >= 200 && res.statusCode < 300) return res;
      throw _galatDariStatus(res, pakaiToken);
    } on SocketException {
      throw const GalatApi('Tidak ada koneksi ke server. Periksa internet kamu.');
    } on http.ClientException {
      throw const GalatApi('Tidak ada koneksi ke server. Periksa internet kamu.');
    } on TimeoutException {
      throw GalatApi('Server tidak merespons ($apiUrl). Coba lagi sebentar lagi.');
    }
  }

  GalatApi _galatDariStatus(http.Response res, bool pakaiToken) {
    String? detail;
    try {
      final body = jsonDecode(res.body);
      if (body is Map && body['detail'] is String) {
        detail = body['detail'] as String;
      }
    } catch (_) {
      // Badan respons bukan JSON; pakai pesan umum di bawah.
    }

    if (res.statusCode == 401 && pakaiToken) {
      return const GalatApi(
        'Sesi kamu sudah berakhir. Silakan masuk lagi.',
        tokenKedaluwarsa: true,
      );
    }
    if (res.statusCode == 401) {
      return GalatApi(detail ?? 'Email atau password salah.');
    }
    if (res.statusCode == 422) {
      return const GalatApi('Data yang dikirim tidak valid.');
    }
    if (res.statusCode >= 500) {
      return GalatApi('Server sedang bermasalah (${res.statusCode}). Coba lagi nanti.');
    }
    return GalatApi(detail ?? 'Permintaan gagal (${res.statusCode}).');
  }
}