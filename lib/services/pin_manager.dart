import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinManager {
  static const _storage = FlutterSecureStorage();
  static const _keyHash = 'pin_hash';
  static const _keySalt = 'pin_salt';

  Future<bool> isPinSet() async {
    final hash = await _storage.read(key: _keyHash);
    return hash != null;
  }

  Future<void> setPin(String pin) async {
    final salt = _generarSal();
    final hash = _hashPin(pin, salt);
    await _storage.write(key: _keySalt, value: salt);
    await _storage.write(key: _keyHash, value: hash);
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(key: _keySalt);
    final storedHash = await _storage.read(key: _keyHash);
    if (salt == null || storedHash == null) return false;
    return _hashPin(pin, salt) == storedHash;
  }

  String _generarSal() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  String _hashPin(String pin, String saltBase64) {
    final salt = base64Decode(saltBase64);
    final bytes = [...salt, ...utf8.encode(pin)];
    return sha256.convert(bytes).toString();
  }
}