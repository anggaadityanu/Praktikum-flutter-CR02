import 'package:get/get.dart';

import '../models/kegiatan.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

/// State daftar transaksi. Dibagikan antarhalaman lewat GetX.
class KegiatanController extends GetxController {
  KegiatanController({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  final daftar = <Kegiatan>[].obs;
  final sedangMuat = false.obs;
  final galat = RxnString();

  String? get _token => Get.find<AuthController>().accessToken.value;

  /// Mengambil daftar dari API. Galat ditampilkan lewat [galat].
  Future<void> muatDaftar() async {
    final token = _token;
    if (token == null) return;

    sedangMuat.value = true;
    galat.value = null;
    try {
      daftar.assignAll(await _api.ambilKegiatan(token));
    } on GalatApi catch (e) {
      if (e.tokenKedaluwarsa) {
        await Get.find<AuthController>().sesiBerakhir(e.pesan);
        return;
      }
      galat.value = e.pesan;
    } catch (_) {
      galat.value = 'Terjadi kesalahan tak terduga.';
    } finally {
      sedangMuat.value = false;
    }
  }

  /// Mengirim transaksi baru. Mengembalikan null bila berhasil, atau pesan galat.
  Future<String?> tambah({
    required String judul,
    required DateTime tanggal,
    required Tipe tipe,
    required int nominal,
    required String kategori,
  }) async {
    final token = _token;
    if (token == null) return 'Sesi habis, silakan masuk lagi.';

    try {
      await _api.tambahKegiatan(
        token,
        judul: judul,
        tanggal: tanggal,
        tipe: tipe,
        nominal: nominal,
        kategori: kategori,
      );
      return null;
    } on GalatApi catch (e) {
      if (e.tokenKedaluwarsa) {
        await Get.find<AuthController>().sesiBerakhir(e.pesan);
      }
      return e.pesan;
    } catch (_) {
      return 'Terjadi kesalahan tak terduga.';
    }
  }
}