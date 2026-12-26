import 'package:flutter/foundation.dart';
import 'package:netflix_app/model/account.dart';
import 'package:netflix_app/model/plan.dart';
import 'package:netflix_app/services/account_backend.dart';
import 'package:netflix_app/services/local_account_backend.dart';
import 'package:netflix_app/services/my_list_service.dart';
import 'package:netflix_app/services/watch_progress_service.dart';

enum SessionStage { signedOut, choosingPlan, choosingProfile, watching }

/// Who is using the app right now: the account, its plan and the open profile.
/// AuthGate shows the right screen for each [stage].
class Session extends ChangeNotifier {
  Session._();
  static final Session instance = Session._();

  AccountBackend backend = LocalAccountBackend();

  Account? _account;
  Profile? _profile;

  Account? get account => _account;
  Profile? get profile => _profile;

  /// The plan in use. Only read it after a plan has been chosen.
  Plan get plan => _account?.plan ?? Plan.basic;

  SessionStage get stage {
    if (_account == null) return SessionStage.signedOut;
    if (_account!.plan == null) return SessionStage.choosingPlan;
    if (_profile == null) return SessionStage.choosingProfile;
    return SessionStage.watching;
  }

  /// Extra profiles stay saved after a move to a smaller plan, but only the
  /// first few can be opened.
  bool canOpen(Profile profile) =>
      _account!.profiles.indexWhere((p) => p.id == profile.id) <
      plan.maxProfiles;

  bool get canAddProfile => _account!.profiles.length < plan.maxProfiles;

  Future<void> restore() async {
    _account = await backend.restore();
    notifyListeners();
  }

  Future<void> signUp(String email, String password) async {
    _account = await backend.signUp(_clean(email), password);
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _account = await backend.signIn(_clean(email), password);
    notifyListeners();
  }

  Future<void> sendPasswordReset(String email) =>
      backend.sendPasswordReset(_clean(email));

  Future<void> signOut() async {
    await backend.signOut();
    _closeProfile();
    _account = null;
    notifyListeners();
  }

  /// Pass null to cancel the plan.
  Future<void> setPlan(Plan? plan) async {
    await _update(_account!.withPlan(plan));
    final open = _profile;
    if (open != null && (plan == null || !canOpen(open))) {
      _closeProfile();
      notifyListeners();
    }
  }

  Future<void> addProfile(String name, int colorIndex) async {
    if (!canAddProfile) return;
    final profile = Profile(
      id: DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      name: name,
      colorIndex: colorIndex,
    );
    await _update(_account!.withProfiles([..._account!.profiles, profile]));
  }

  Future<void> renameProfile(Profile profile, String name) => _update(
        _account!.withProfiles([
          for (final p in _account!.profiles)
            if (p.id == profile.id)
              Profile(id: p.id, name: name, colorIndex: p.colorIndex)
            else
              p,
        ]),
      );

  Future<void> deleteProfile(Profile profile) async {
    await _update(
      _account!.withProfiles(
        _account!.profiles.where((p) => p.id != profile.id).toList(),
      ),
    );
    await backend.deleteLists(_account!.id, profile.id);
  }

  Future<void> openProfile(Profile profile) async {
    final id = _account!.id;
    await MyListService.instance.open(backend, id, profile.id);
    await WatchProgressService.instance.open(backend, id, profile.id);
    _profile = profile;
    notifyListeners();
  }

  void switchProfile() {
    _closeProfile();
    notifyListeners();
  }

  Future<void> _update(Account account) async {
    await backend.save(account);
    _account = account;
    notifyListeners();
  }

  void _closeProfile() {
    MyListService.instance.close();
    WatchProgressService.instance.close();
    _profile = null;
  }

  static String _clean(String email) => email.trim().toLowerCase();
}
