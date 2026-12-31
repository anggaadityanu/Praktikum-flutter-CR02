import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/routes.dart';
import 'app/tema.dart';
import 'controllers/auth_controller.dart';

void main() {
  // Didaftarkan sebelum aplikasi jalan, agar bisa dipakai di halaman mana pun.
  Get.put(AuthController(), permanent: true);
  runApp(const TabungKuApp());
}

class TabungKuApp extends StatelessWidget {
  const TabungKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TabungKu',
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      initialRoute: Routes.login,
      getPages: daftarRute,
    );
  }
}