import 'package:netflix_app/model/account.dart';

/// A login or saving problem, with a message that can be shown as it is.
class AccountException implements Exception {
  final String message;
  const AccountException(this.message);

  @override
  String toString() => message;
}

/// The lists that are saved separately for every profile.
enum ProfileList { watchLater, progress }

/// Where accounts and their lists are stored. The app uses
/// FirebaseAccountBackend once Firebase is set up, and LocalAccountBackend
/// (this phone only) until then.
abstract class AccountBackend {
  /// True when "Forgot password" can send an email.
  bool get canResetPassword;

  /// The account that is still signed in from last time, if any.
  Future<Account?> restore();

  Future<Account> signUp(String email, String password);
  Future<Account> signIn(String email, String password);
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);

  /// Saves the plan and profiles.
  Future<void> save(Account account);

  Future<List<Map<String, dynamic>>> loadList(
    String accountId,
    String profileId,
    ProfileList list,
  );

  Future<void> saveList(
    String accountId,
    String profileId,
    ProfileList list,
    List<Map<String, dynamic>> items,
  );

  Future<void> deleteLists(String accountId, String profileId);
}
