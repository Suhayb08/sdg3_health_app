import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

final _algorithm = Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: 210000,
  bits: 256,
);
Future<String> hashPassword(String password) async {
  final random = Random.secure();
  final salt = List<int>.generate(16, (_) => random.nextInt(256));
  final key = await _algorithm.deriveKey(
    secretKey: SecretKey(utf8.encode(password)),
    nonce: salt,
  );
  return '${base64Encode(salt)}:${base64Encode(await key.extractBytes())}';
}

Future<bool> verifyPassword(String password, String stored) async {
  final parts = stored.split(':');
  if (parts.length != 2) return false;
  final key = await _algorithm.deriveKey(
    secretKey: SecretKey(utf8.encode(password)),
    nonce: base64Decode(parts[0]),
  );
  final actual = await key.extractBytes();
  final expected = base64Decode(parts[1]);
  if (actual.length != expected.length) return false;
  var difference = 0;
  for (var i = 0; i < actual.length; i++) {
    difference |= actual[i] ^ expected[i];
  }
  return difference == 0;
}
