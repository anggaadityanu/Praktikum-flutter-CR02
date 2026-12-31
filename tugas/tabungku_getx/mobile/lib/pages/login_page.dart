import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/tema.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = Get.find<AuthController>();

  bool _sembunyikanPassword = true;
  String? _galat;

  @override
  void initState() {
    super.initState();
    // Kalau sesi berakhir, tampilkan pesannya lalu kosongkan agar tidak muncul lagi.
    _galat = _auth.pesanSesi.value;
    _auth.pesanSesi.value = null;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _galat = null);

    final galat = await _auth.masuk(_email.text.trim(), _password.text);
    if (!mounted) return;

    if (galat != null) {
      setState(() => _galat = galat);
      return;
    }
    Get.offAllNamed('/daftar');
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: warnaZamrud.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.savings_rounded, size: 40, color: warnaUtama),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Selamat datang',
                      style: tema.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Masuk untuk mengelola tabunganmu dengan lebih mudah.',
                      style: TextStyle(color: Colors.black54, height: 1.4),
                    ),
                    const SizedBox(height: 28),
                    if (_galat != null) ...[
                      _KotakGalat(teks: _galat!),
                      const SizedBox(height: 16),
                    ],
                    const _Label('Email'),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'masukan email',
                        prefixIcon: Icon(Icons.alternate_email_rounded),
                      ),
                      validator: (v) =>
                          (v == null || !v.contains('@')) ? 'Email tidak valid' : null,
                    ),
                    const SizedBox(height: 16),
                    const _Label('Kata sandi'),
                    TextFormField(
                      controller: _password,
                      obscureText: _sembunyikanPassword,
                      decoration: InputDecoration(
                        hintText: 'Masukkan kata sandi',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _sembunyikanPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(
                            () => _sembunyikanPassword = !_sembunyikanPassword,
                          ),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Kata sandi wajib diisi' : null,
                    ),
                    const SizedBox(height: 28),
                    Obx(
                      () => FilledButton(
                        onPressed: _auth.sedangMasuk.value ? null : _masuk,
                        child: _auth.sedangMasuk.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Masuk'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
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

class _KotakGalat extends StatelessWidget {
  final String teks;

  const _KotakGalat({required this.teks});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            child: Text(teks, style: const TextStyle(color: warnaPengeluaran)),
          ),
        ],
      ),
    );
  }
}