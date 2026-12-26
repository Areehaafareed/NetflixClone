import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:netflix_app/model/account.dart';
import 'package:netflix_app/services/account_backend.dart';

/// Online accounts: Firebase Authentication for logins, Cloud Firestore for the
/// plan, profiles and lists. firestore.rules lets each person reach only their
/// own data.
class FirebaseAccountBackend implements AccountBackend {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> _accountDoc(String id) =>
      FirebaseFirestore.instance.collection("accounts").doc(id);

  DocumentReference<Map<String, dynamic>> _listDoc(
    String accountId,
    String profileId,
    ProfileList list,
  ) =>
      _accountDoc(accountId)
          .collection("lists")
          .doc("${profileId}_${list.name}");

  @override
  bool get canResetPassword => true;

  @override
  Future<Account?> restore() async {
    final user = await _auth.authStateChanges().first;
    return user == null ? null : _guard(() => _read(user));
  }

  @override
  Future<Account> signUp(String email, String password) => _guard(() async {
        final result = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        return Account(id: result.user!.uid, email: email);
      });

  @override
  Future<Account> signIn(String email, String password) => _guard(() async {
        final result = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return _read(result.user!);
      });

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  // Firestore keeps writes on the phone and sends them when it is online, and
  // its write futures only complete after the server answers. Not waiting for
  // them keeps the app usable offline.
  void _send(Future<void> write) {
    unawaited(write.catchError((Object e) => debugPrint("Not saved: $e")));
  }

  @override
  Future<void> save(Account account) async {
    _send(_accountDoc(account.id).set(account.toJson()));
  }

  @override
  Future<List<Map<String, dynamic>>> loadList(
    String accountId,
    String profileId,
    ProfileList list,
  ) =>
      _guard(() async {
        final doc = await _listDoc(accountId, profileId, list).get();
        final items = (doc.data()?["items"] as List<dynamic>?) ?? const [];
        return items.map((i) => Map<String, dynamic>.from(i as Map)).toList();
      });

  @override
  Future<void> saveList(
    String accountId,
    String profileId,
    ProfileList list,
    List<Map<String, dynamic>> items,
  ) async {
    _send(_listDoc(accountId, profileId, list).set({"items": items}));
  }

  @override
  Future<void> deleteLists(String accountId, String profileId) async {
    for (final list in ProfileList.values) {
      _send(_listDoc(accountId, profileId, list).delete());
    }
  }

  Future<Account> _read(User user) async {
    final doc = await _accountDoc(user.uid).get();
    return Account.fromJson(
      doc.data() ?? const {},
      id: user.uid,
      email: user.email ?? "",
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AccountException(_authMessage(e.code));
    } on FirebaseException catch (e) {
      throw AccountException(
        e.code == "unavailable"
            ? "You seem to be offline. Check your connection and try again."
            : "Couldn't load your account (${e.code}). Try again.",
      );
    }
  }

  static String _authMessage(String code) => switch (code) {
        "email-already-in-use" =>
          "An account with this email already exists. Sign in instead.",
        "invalid-email" => "That email address doesn't look right.",
        "weak-password" => "Choose a longer password.",
        "invalid-credential" ||
        "wrong-password" ||
        "user-not-found" =>
          "The email or password isn't right. Try again.",
        "too-many-requests" => "Too many tries. Wait a little, then try again.",
        "network-request-failed" =>
          "You seem to be offline. Check your connection and try again.",
        "operation-not-allowed" ||
        "configuration-not-found" =>
          "Email sign-in isn't turned on in the Firebase project yet.",
        _ => "Something went wrong ($code). Try again.",
      };
}
