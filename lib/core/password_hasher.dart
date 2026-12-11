import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hash ពាក្យសម្ងាត់ជាមួយ salt ចៃដន្យ ហើយធ្វើម្តងទៀត ១០ ០០០ ដង
/// ដើម្បីកុំរក្សាទុកពាក្យសម្ងាត់ដើមក្នុង database។
class PasswordHasher {
  static const _iterations = 10000;

  static String generateSalt() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  static String hash(String password, String salt) {
    final saltBytes = utf8.encode(salt);
    var digest = sha256.convert([...saltBytes, ...utf8.encode(password)]);
    for (var i = 1; i < _iterations; i++) {
      digest = sha256.convert([...digest.bytes, ...saltBytes]);
    }
    return digest.toString();
  }
}
