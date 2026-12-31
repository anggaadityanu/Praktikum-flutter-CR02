import 'package:get/get.dart';

import '../services/api_service.dart';
import '../services/token_store.dart';

/// Status login aplikasi. Hidup selama aplikasi berjalan.
class AuthController extends GetxController {
  AuthController({ApiService? api, TokenStore? penyimpanan})
      : _api = api ?? ApiService(),
        _penyimpanan = penyimpanan ?? TokenStore();

  final ApiService _api;
  final TokenStore _penyimpanan;

  /// True selama permintaan login berjalan (untuk indikator loading).
  final sedangMasuk = false.obs;

  /// Access token yang sedang dipakai. Null berarti belum login.
  final accessToken = RxnString();

  /// Pesan yang ditampilkan di halaman Login, misalnya saat sesi berakhir.
  final pesanSesi = RxnString();

  /// Mengembalikan null bila berhasil, atau pesan galat untuk ditampilkan.
  Future<String?> masuk(String email, String password) async {
    sedangMasuk.value = true;
    try {
      final data = await _api.login(email, password);
      final access = data['access_token'] as String;
      final refresh = data['refresh_token'] as String;
      await _penyimpanan.simpan(access, refresh);
      accessToken.value = access;
      return null;
    } on GalatApi catch (e) {
      return e.pesan;
    } catch (_) {
      return 'Terjadi kesalahan tak terduga.';
    } finally {
      sedangMasuk.value = false;
    }
  }

  /// Dipanggil saat server menolak token: hapus sesi lalu kembali ke Login.
  Future<void> sesiBerakhir(String pesan) async {
    await _penyimpanan.hapus();
    accessToken.value = null;
    pesanSesi.value = pesan;
    Get.offAllNamed('/login');
  }

  Future<void> keluar() async {
    await _penyimpanan.hapus();
    accessToken.value = null;
  }
}