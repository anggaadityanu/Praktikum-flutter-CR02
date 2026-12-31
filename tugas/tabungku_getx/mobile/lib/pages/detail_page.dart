import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/tema.dart';
import '../controllers/auth_controller.dart';
import '../models/kegiatan.dart';
import '../services/api_service.dart';
import '../utils/format.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final _api = ApiService();
  late final int _id;

  Kegiatan? _data;
  String? _galat;
  bool _muat = true;

  @override
  void initState() {
    super.initState();
    // Data ringkas dikirim dari daftar; detail lengkap diambil dari API.
    _id = (Get.arguments as Kegiatan).id;
    _ambil();
  }

  Future<void> _ambil() async {
    final token = Get.find<AuthController>().accessToken.value;
    if (token == null) {
      await Get.find<AuthController>().sesiBerakhir(
        'Sesi kamu sudah berakhir. Silakan masuk lagi.',
      );
      return;
    }

    setState(() {
      _muat = true;
      _galat = null;
    });
    try {
      final hasil = await _api.ambilDetail(token, _id);
      if (mounted) setState(() => _data = hasil);
    } on GalatApi catch (e) {
      if (e.tokenKedaluwarsa) {
        await Get.find<AuthController>().sesiBerakhir(e.pesan);
        return;
      }
      if (mounted) setState(() => _galat = e.pesan);
    } catch (_) {
      if (mounted) setState(() => _galat = 'Terjadi kesalahan tak terduga.');
    } finally {
      if (mounted) setState(() => _muat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail transaksi')),
      body: _muat
          ? const Center(child: CircularProgressIndicator())
          : _galat != null
              ? _tampilGalat()
              : _data == null
                  ? const SizedBox()
                  : _tampilDetail(_data!),
    );
  }

  Widget _tampilGalat() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: warnaZamrud.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_off_rounded, size: 40, color: warnaUtama),
            ),
            const SizedBox(height: 16),
            Text(
              _galat!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, height: 1.4),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _ambil, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }

  Widget _tampilDetail(Kegiatan k) {
    final warna = k.tipe == Tipe.pemasukan
        ? warnaPemasukan
        : k.tipe == Tipe.pengeluaran
            ? warnaPengeluaran
            : Colors.blueGrey;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Kartu utama: judul dan nominal.
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [warnaUtama, warnaZamrud],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _labelTipe(k.tipe),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                k.judul,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                k.tipe == Tipe.tanpa ? 'Tanpa nominal' : rupiah(k.nominal),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Kartu rincian.
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              _baris(Icons.calendar_today_outlined, 'Tanggal', tanggalPendek(k.tanggal)),
              if (k.tipe == Tipe.pengeluaran)
                _baris(Icons.label_outline_rounded, 'Kategori', k.kategori),
              _baris(
                Icons.flag_outlined,
                'Status',
                k.selesai ? 'Selesai' : 'Belum selesai',
              ),
              _baris(Icons.circle, 'Jenis', _labelTipe(k.tipe), iconWarna: warna),
            ],
          ),
        ),
      ],
    );
  }

  Widget _baris(IconData ikon, String label, String nilai, {Color? iconWarna}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(ikon, size: 20, color: iconWarna ?? warnaUtama),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.black54)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _labelTipe(Tipe t) {
    switch (t) {
      case Tipe.pemasukan:
        return 'Pemasukan';
      case Tipe.pengeluaran:
        return 'Pengeluaran';
      case Tipe.tanpa:
        return 'Tanpa uang';
    }
  }
}