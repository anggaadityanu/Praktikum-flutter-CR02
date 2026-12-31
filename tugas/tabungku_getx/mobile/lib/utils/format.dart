/// Mengubah angka menjadi format rupiah, misalnya 50000 menjadi "Rp 50.000".
String rupiah(int nilai) {
  final teks = nilai.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < teks.length; i++) {
    buffer.write(teks[i]);
    final sisa = teks.length - i - 1;
    if (sisa > 0 && sisa % 3 == 0) buffer.write('.');
  }
  return 'Rp ${buffer.toString()}';
}

const _namaBulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Misalnya "25 Des 2026".
String tanggalPendek(DateTime t) => '${t.day} ${_namaBulan[t.month - 1]} ${t.year}';