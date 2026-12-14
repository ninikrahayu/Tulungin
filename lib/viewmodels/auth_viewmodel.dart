import 'package:firebase_auth/firebase_auth.dart';
import '../data.dart';
import '../models.dart';

class AuthViewModel {
  Stream<User?> get authStateChanges => TulunginAuth.changes;

  Future<void> signIn(String email, String password) async {
    await TulunginAuth.signIn(email, password);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String address,
  }) async {
    await TulunginAuth.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
      address: address,
    );
  }

  Future<void> signInWithGoogle() async {
    await TulunginAuth.signInWithGoogle();
  }

  Future<void> signOut() async {
    await TulunginAuth.signOut();
  }

  Future<void> saveProfile(UserProfile profile) async {
    await TulunginAuth.saveProfile(profile);
  }

  Future<void> sendVerificationEmail() async {
    await TulunginAuth.sendVerificationEmail();
  }

  Future<bool> refreshEmailVerification() async {
    return await TulunginAuth.refreshEmailVerification();
  }
}
