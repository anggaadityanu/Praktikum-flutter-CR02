import 'package:get/get.dart';

import '../pages/daftar_page.dart';
import '../pages/detail_page.dart';
import '../pages/login_page.dart';
import '../pages/tambah_page.dart';

/// Nama rute di seluruh aplikasi. Dipakai dengan Get.toNamed / Get.offAllNamed.
abstract class Routes {
  static const login = '/login';
  static const daftar = '/daftar';
  static const detail = '/detail';
  static const tambah = '/tambah';
}

final daftarRute = <GetPage>[
  GetPage(name: Routes.login, page: () => const LoginPage()),
  GetPage(name: Routes.daftar, page: () => const DaftarPage()),
  GetPage(name: Routes.detail, page: () => const DetailPage()),
  GetPage(name: Routes.tambah, page: () => const TambahPage()),
];