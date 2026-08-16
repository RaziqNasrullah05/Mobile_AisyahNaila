import 'dart:convert';
import 'package:crypto/crypto.dart';

class PasswordUtil {
  static String hash(String plainPassword) {
    final bytes = utf8.encode(plainPassword);
    return sha256.convert(bytes).toString();
  }

  static bool verify(String plainPassword, String hashedPassword) {
    return hash(plainPassword) == hashedPassword;
  }
}
