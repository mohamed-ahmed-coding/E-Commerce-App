import 'package:e_commerce_app/auth/cubit/auth_state.dart';
import 'package:e_commerce_app/auth/models/user_model.dart';
import 'package:e_commerce_app/auth/repo/user_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final UserRepository _userRepository = UserRepository();

  AuthCubit() : super(AuthInitial());

  // ─── Check Auth Status ─────────────────────────────────
  void checkAuthStatus() {
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        emit(AuthAuthenticated(user));
        emit(AuthSuccess(user));
      } else {
        emit(AuthUnauthenticated());
      }
    });
  }

  // ─── Sign Up ───────────────────────────────────────────
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
  }) async {
    emit(AuthLoading());
    try {
      // 1. Create user in Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user!;

      // 2. Save user data in Firestore
      await _userRepository.saveUser(
        UserModel(
          uid: user.uid,
          name: name.trim(),
          email: email.trim(),
          phone: phone.trim(),
          createdAt: DateTime.now(),
        ),
      );

      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapErrorToMessage(e.code)));
    } catch (e) {
      emit(AuthError('Unexpected error. Please try again.'));
    }
  }

  // ─── Login ─────────────────────────────────────────────
  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      emit(AuthAuthenticated(credential.user!));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapErrorToMessage(e.code)));
    } catch (e) {
      emit(AuthError('Unexpected error. Please try again.'));
    }
  }

  // ─── Google Sign In ────────────────────────────────────
  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        emit(AuthUnauthenticated());
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        emit(
          AuthError(
            'Google Sign-In is unavailable on this device. Please use a device with Google Play services or sign in with email.',
          ),
        );
        return;
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user!;

      // ✅ Check if user already exists in Firestore
      final exists = await _userRepository.userExists(user.uid);

      // Only save if it's the first time (new user)
      if (!exists) {
        await _userRepository.saveUser(
          UserModel(
            uid: user.uid,
            name: user.displayName ?? 'No Name',
            email: user.email ?? '',
            phone: user.phoneNumber ?? '',
            createdAt: DateTime.now(),
            image: user.photoURL ?? '',
          ),
        );
      }

      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_mapErrorToMessage(e.code)));
    } on PlatformException catch (e) {
      emit(
        AuthError(
          e.message ??
              'Google Sign-In failed on this device. Please try again on a device with Google Play services.',
        ),
      );
    } catch (e) {
      emit(
        AuthError(
          'Google Sign-In failed. Please try again on a device with Google Play services.',
        ),
      );
    }
  }

  // ─── Logout ────────────────────────────────────────────
  Future<void> logout() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    emit(AuthUnauthenticated());
  }

  // ─── Error Mapper ──────────────────────────────────────
  String _mapErrorToMessage(Object e) {
    final error = e.toString().toLowerCase();
    if (error.contains('network')) {
      return 'Network error. Please check your connection.';
    } else if (error.contains('cancel')) {
      return 'Sign-in was cancelled.';
    } else if (error.contains('sign_in_failed')) {
      return 'Sign-in failed. Please try again.';
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
