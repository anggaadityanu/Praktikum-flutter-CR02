/// Jenis transaksi, sama dengan nilai `tipe` di API.
enum Tipe { tanpa, pemasukan, pengeluaran }

class Kegiatan {
  final int id;
  final String judul;
  final DateTime tanggal;
  final bool selesai;
  final Tipe tipe;
  final int nominal;
  final String kategori;

  const Kegiatan({
    required this.id,
    required this.judul,
    required this.tanggal,
    required this.selesai,
    required this.tipe,
    required this.nominal,
    required this.kategori,
  });

  factory Kegiatan.dariJson(Map<String, dynamic> json) {
    return Kegiatan(
      id: json['id'] as int,
      judul: json['judul'] as String,
      tanggal: DateTime.parse(json['tanggal'] as String),
      selesai: json['selesai'] as bool,
      tipe: Tipe.values.byName(json['tipe'] as String),
      nominal: json['nominal'] as int,
      kategori: json['kategori'] as String,
    );
  }
}