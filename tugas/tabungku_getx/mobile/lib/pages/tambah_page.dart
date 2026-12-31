import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../app/tema.dart';
import '../controllers/kegiatan_controller.dart';
import '../models/kegiatan.dart';
import '../utils/format.dart';

const _kategoriPengeluaran = ['Makan', 'Transport', 'Belajar', 'Hiburan', 'Lainnya'];

const _ikonKategori = {
  'Makan': Icons.restaurant_outlined,
  'Transport': Icons.directions_bus_outlined,
  'Belajar': Icons.menu_book_outlined,
  'Hiburan': Icons.movie_outlined,
  'Lainnya': Icons.more_horiz_rounded,
};

class TambahPage extends StatefulWidget {
  const TambahPage({super.key});

  @override
  State<TambahPage> createState() => _TambahPageState();
}

class _TambahPageState extends State<TambahPage> {
  final _formKey = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _nominal = TextEditingController();
  final _kegiatan = Get.find<KegiatanController>();

  Tipe _tipe = Tipe.pengeluaran;
  DateTime _tanggal = DateTime.now();
  String _kategori = _kategoriPengeluaran.first;
  bool _kirim = false;
  String? _galat;

  @override
  void dispose() {
    _judul.dispose();
    _nominal.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final pilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (pilih != null) setState(() => _tanggal = pilih);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _kirim = true;
      _galat = null;
    });

    final nominal = _tipe == Tipe.tanpa ? 0 : int.parse(_nominal.text.trim());
    final kategori = _tipe == Tipe.pengeluaran ? _kategori : '-';

    final galat = await _kegiatan.tambah(
      judul: _judul.text.trim(),
      tanggal: _tanggal,
      tipe: _tipe,
      nominal: nominal,
      kategori: kategori,
    );
    if (!mounted) return;

    if (galat != null) {
      setState(() {
        _kirim = false;
        _galat = galat;
      });
      return;
    }
    // Kirim true ke halaman daftar agar daftarnya dimuat ulang.
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah transaksi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catat uangmu',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Isi detail transaksi dengan lengkap.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),

                  const _Label('Jenis transaksi'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in [Tipe.pengeluaran, Tipe.pemasukan, Tipe.tanpa])
                        ChoiceChip(
                          avatar: Icon(_ikonTipe(t), size: 18, color: warnaUtama),
                          label: Text(_labelTipe(t)),
                          selected: _tipe == t,
                          onSelected: (_) => setState(() => _tipe = t),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  const _Label('Judul'),
                  TextFormField(
                    controller: _judul,
                    maxLength: 100,
                    decoration: const InputDecoration(hintText: 'Contoh: Makan siang'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),

                  if (_tipe != Tipe.tanpa) ...[
                    const _Label('Nominal'),
                    TextFormField(
                      controller: _nominal,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        hintText: '0',
                        prefixText: 'Rp ',
                      ),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n <= 0) return 'Nominal harus lebih dari 0';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                  ],

                  const _Label('Tanggal'),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _pilihTanggal,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: warnaGaris),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, color: warnaUtama),
                          const SizedBox(width: 12),
                          Text(tanggalPendek(_tanggal)),
                          const Spacer(),
                          const Icon(Icons.keyboard_arrow_down_rounded),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_tipe == Tipe.pengeluaran) ...[
                    const _Label('Kategori'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final k in _kategoriPengeluaran)
                          ChoiceChip(
                            avatar: Icon(_ikonKategori[k], size: 18, color: warnaUtama),
                            label: Text(k),
                            selected: _kategori == k,
                            onSelected: (_) => setState(() => _kategori = k),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (_galat != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: warnaPengeluaran.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: warnaPengeluaran),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _galat!,
                              style: const TextStyle(color: warnaPengeluaran),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  FilledButton(
                    onPressed: _kirim ? null : _simpan,
                    child: _kirim
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Simpan transaksi'),
                  ),
                ],
              ),
            ),
          ),
        ),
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

  IconData _ikonTipe(Tipe t) {
    switch (t) {
      case Tipe.pemasukan:
        return Icons.arrow_downward_rounded;
      case Tipe.pengeluaran:
        return Icons.arrow_upward_rounded;
      case Tipe.tanpa:
        return Icons.receipt_long_outlined;
    }
  }
}

class _Label extends StatelessWidget {
  final String teks;

  const _Label(this.teks);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        teks,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1B2A24)),
      ),
    );
  }
}