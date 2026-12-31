import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Menyimpan token JWT secara terenkripsi (Keystore di Android, Keychain di iOS).
class TokenStore {
  static const _kunciAccess = 'access_token';
  static const _kunciRefresh = 'refresh_token';

  final _storage = const FlutterSecureStorage();

  Future<void> simpan(String access, String refresh) async {
    await _storage.write(key: _kunciAccess, value: access);
    await _storage.write(key: _kunciRefresh, value: refresh);
  }

  Future<String?> bacaAccess() => _storage.read(key: _kunciAccess);

  Future<String?> bacaRefresh() => _storage.read(key: _kunciRefresh);

  Future<void> hapus() async {
    await _storage.delete(key: _kunciAccess);
    await _storage.delete(key: _kunciRefresh);
  }
}