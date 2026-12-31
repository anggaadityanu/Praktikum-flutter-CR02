import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/tema.dart';
import '../controllers/auth_controller.dart';
import '../controllers/kegiatan_controller.dart';
import '../models/kegiatan.dart';
import '../utils/format.dart';

const _gayaJudulBagian = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w700,
  color: Color(0xFF1B2A24),
);

const _dekorasiKartu = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.all(Radius.circular(18)),
  boxShadow: [
    BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 4)),
  ],
);

class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key});

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final _kegiatan = Get.put(KegiatanController());

  @override
  void initState() {
    super.initState();
    _kegiatan.muatDaftar();
  }

  Future<void> _keluar() async {
    await Get.find<AuthController>().keluar();
    Get.offAllNamed('/login');
  }

  Future<void> _tambah() async {
    final tambah = await Get.toNamed('/tambah');
    if (tambah == true) _kegiatan.muatDaftar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambah,
        backgroundColor: warnaUtama,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _kegiatan.muatDaftar,
          child: Obx(() {
            final daftar = _kegiatan.daftar.toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                _header(),
                const SizedBox(height: 20),
                _ringkasan(daftar),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Transaksi terbaru', style: _gayaJudulBagian),
                    if (!_kegiatan.sedangMuat.value)
                      Text(
                        '${daftar.length} catatan',
                        style: const TextStyle(color: Colors.black45),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._isiDaftar(daftar),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TabungKu',
                style: TextStyle(color: warnaUtama, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 4),
              Text(
                'Kelola tabunganmu',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1B2A24),
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Keluar',
          onPressed: _keluar,
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
    );
  }

  Widget _ringkasan(List<Kegiatan> daftar) {
    var masuk = 0;
    var keluar = 0;
    for (final k in daftar) {
      if (k.tipe == Tipe.pemasukan) masuk += k.nominal;
      if (k.tipe == Tipe.pengeluaran) keluar += k.nominal;
    }
    return Row(
      children: [
        Expanded(
          child: _kartuRingkas(
            label: 'Pemasukan',
            nilai: masuk,
            warna: warnaPemasukan,
            ikon: Icons.arrow_downward_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _kartuRingkas(
            label: 'Pengeluaran',
            nilai: keluar,
            warna: warnaPengeluaran,
            ikon: Icons.arrow_upward_rounded,
          ),
        ),
      ],
    );
  }

  List<Widget> _isiDaftar(List<Kegiatan> daftar) {
    if (_kegiatan.sedangMuat.value && daftar.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 40),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_kegiatan.galat.value != null) {
      return [
        _Pesan(
          ikon: Icons.cloud_off_rounded,
          teks: _kegiatan.galat.value!,
          onCoba: _kegiatan.muatDaftar,
        ),
      ];
    }
    if (daftar.isEmpty) {
      return const [
        _Pesan(
          ikon: Icons.receipt_long_outlined,
          teks: 'Belum ada transaksi.\nTekan Tambah untuk mencatat yang pertama.',
        ),
      ];
    }
    return [
      for (final k in daftar)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _KartuKegiatan(
            kegiatan: k,
            onTap: () => Get.toNamed('/detail', arguments: k),
          ),
        ),
    ];
  }
}

Widget _kartuRingkas({
  required String label,
  required int nilai,
  required Color warna,
  required IconData ikon,
}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: _dekorasiKartu,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(ikon, size: 16, color: warna),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            rupiah(nilai),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: warna,
            ),
          ),
        ),
      ],
    ),
  );
}

class _KartuKegiatan extends StatelessWidget {
  final Kegiatan kegiatan;
  final VoidCallback onTap;

  const _KartuKegiatan({required this.kegiatan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final masuk = kegiatan.tipe == Tipe.pemasukan;
    final keluar = kegiatan.tipe == Tipe.pengeluaran;
    final warna = masuk
        ? warnaPemasukan
        : keluar
            ? warnaPengeluaran
            : Colors.blueGrey;
    final ikon = masuk
        ? Icons.arrow_downward_rounded
        : keluar
            ? Icons.arrow_upward_rounded
            : Icons.receipt_long_outlined;
    final awalan = masuk ? '+' : keluar ? '-' : '';
    final subjudul = kegiatan.kategori == '-'
        ? tanggalPendek(kegiatan.tanggal)
        : '${tanggalPendek(kegiatan.tanggal)} · ${kegiatan.kategori}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _dekorasiKartu,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: warna.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(ikon, color: warna),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kegiatan.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subjudul,
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                kegiatan.tipe == Tipe.tanpa
                    ? 'Catatan'
                    : '$awalan${rupiah(kegiatan.nominal)}',
                style: TextStyle(fontWeight: FontWeight.w700, color: warna),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pesan extends StatelessWidget {
  final IconData ikon;
  final String teks;
  final VoidCallback? onCoba;

  const _Pesan({required this.ikon, required this.teks, this.onCoba});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: warnaZamrud.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, size: 40, color: warnaUtama),
          ),
          const SizedBox(height: 16),
          Text(
            teks,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, height: 1.4),
          ),
          if (onCoba != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onCoba, child: const Text('Coba lagi')),
          ],
        ],
      ),
    );
  }
}