import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:netflix_app/model/account.dart';
import 'package:netflix_app/services/account_backend.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps accounts on this phone only. Good for trying the app out; use Firebase
/// for accounts that work on every device.
class LocalAccountBackend implements AccountBackend {
  static const _currentKey = "account_current";

  /// Password hashing rounds. Tests lower this to run quickly.
  final int hashRounds;

  LocalAccountBackend({this.hashRounds = 50000});

  @override
  bool get canResetPassword => false;

  static String _loginKey(String email) => "account_login_$email";
  static String _accountKey(String id) => "account_data_$id";
  static String _listKey(String id, String profileId, ProfileList list) =>
      "account_list_${id}_${profileId}_${list.name}";

  @override
  Future<Account?> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_currentKey);
    if (email == null) return null;
    final login = prefs.getString(_loginKey(email));
    if (login == null) return null;
    final id = (json.decode(login) as Map<String, dynamic>)["id"] as String;
    return _read(prefs, id, email);
  }

  @override
  Future<Account> signUp(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_loginKey(email))) {
      throw const AccountException(
        "An account with this email already exists. Sign in instead.",
      );
    }

    final salt = _randomBytes(16);
    final id = base64Url.encode(_randomBytes(12));
    final hash = await _hash(password, salt, hashRounds);
    final account = Account(id: id, email: email);

    await save(account);
    await prefs.setString(
      _loginKey(email),
      json.encode({
        "id": id,
        "salt": base64.encode(salt),
        "hash": hash,
        "rounds": hashRounds,
      }),
    );
    await prefs.setString(_currentKey, email);
    return account;
  }

  @override
  Future<Account> signIn(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_loginKey(email));
    if (raw == null) {
      throw const AccountException(
        "No account with this email on this phone. Create one first.",
      );
    }
    final login = json.decode(raw) as Map<String, dynamic>;
    final hash = await _hash(
      password,
      base64.decode(login["salt"] as String),
      login["rounds"] as int,
    );
    if (hash != login["hash"]) {
      throw const AccountException("That password isn't right. Try again.");
    }
    await prefs.setString(_currentKey, email);
    return _read(prefs, login["id"] as String, email);
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentKey);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    throw const AccountException("Password reset needs an online account.");
  }

  @override
  Future<void> save(Account account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _accountKey(account.id),
      json.encode(account.toJson()),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> loadList(
    String accountId,
    String profileId,
    ProfileList list,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_listKey(accountId, profileId, list));
    return (raw ?? const [])
        .map((s) => json.decode(s) as Map<String, dynamic>)
        .toList();
  }

  @override
  Future<void> saveList(
    String accountId,
    String profileId,
    ProfileList list,
    List<Map<String, dynamic>> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _listKey(accountId, profileId, list),
      items.map(json.encode).toList(),
    );
  }

  @override
  Future<void> deleteLists(String accountId, String profileId) async {
    final prefs = await SharedPreferences.getInstance();
    for (final list in ProfileList.values) {
      await prefs.remove(_listKey(accountId, profileId, list));
    }
  }

  Account _read(SharedPreferences prefs, String id, String email) {
    final raw = prefs.getString(_accountKey(id));
    return Account.fromJson(
      raw == null ? const {} : json.decode(raw) as Map<String, dynamic>,
      id: id,
      email: email,
    );
  }

  static Uint8List _randomBytes(int count) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(count, (_) => random.nextInt(256)),
    );
  }

  static Future<String> _hash(String password, List<int> salt, int rounds) =>
      compute(_pbkdf2, (password, salt, rounds));
}

/// PBKDF2-HMAC-SHA256 with one 32-byte block, so the password itself is never
/// saved.
String _pbkdf2((String, List<int>, int) input) {
  final (password, salt, rounds) = input;
  final hmac = Hmac(sha256, utf8.encode(password));
  var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final result = Uint8List.fromList(block);
  for (var i = 1; i < rounds; i++) {
    block = hmac.convert(block).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= block[j];
    }
  }
  return base64.encode(result);
}
