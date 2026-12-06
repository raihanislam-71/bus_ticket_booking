import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/api_endpoints.dart';
import 'app_settings_service.dart';

/// Centralized Firebase Authentication and user profile sync service.
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection(ApiEndpoints.firebaseCollectionUsers);

  /// Formats a Bangladeshi phone number (e.g. `017...`) to E.164 (`+88017...`).
  static String normalizeBdPhone(String phone) {
    final cleaned = phone.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (cleaned.startsWith('+')) return cleaned;
    if (cleaned.startsWith('880')) return '+$cleaned';
    if (cleaned.startsWith('0')) return '+88$cleaned';
    return '+880$cleaned';
  }

  /// Deterministic Firebase Auth email for password login via phone number.
  static String phoneToAuthEmail(String phone) {
    final normalized = normalizeBdPhone(phone).replaceAll('+', '');
    return '$normalized@raibus.app';
  }

  /// Registers a regular user with phone + password (no CAPTCHA).
  Future<UserCredential> registerWithPhonePassword({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: phoneToAuthEmail(phone),
      password: password,
    );
    final user = result.user;
    if (user != null) {
      await user.updateDisplayName(name.trim());
      await _ensureUserDocument(
        user: user,
        name: name.trim(),
        phone: normalizeBdPhone(phone),
        email: email.trim(),
      );
      await syncProfileToLocal(user.uid);
    }
    return result;
  }

  /// Signs in with phone number and password (no CAPTCHA).
  Future<UserCredential> signInWithPhonePassword({
    required String phone,
    required String password,
  }) async {
    return signInWithEmail(
      email: phoneToAuthEmail(phone),
      password: password,
    );
  }

  /// Sends a 6-digit SMS OTP using Firebase Phone Authentication.
  Future<void> sendPhoneOtp({
    required String phone,
    int? resendToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String message) onError,
    required void Function(PhoneAuthCredential credential) onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: normalizeBdPhone(phone),
      forceResendingToken: resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: onAutoVerified,
      verificationFailed: (e) => onError(e.message ?? 'OTP verification failed.'),
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  /// Signs in with an SMS OTP code and ensures the user document exists.
  Future<UserCredential> verifyOtpAndSignIn({
    required String verificationId,
    required String smsCode,
    String? fullName,
    String? phone,
    String? email,
    String? password,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    return signInWithPhoneCredential(
      credential: credential,
      fullName: fullName,
      phone: phone,
      email: email,
      password: password,
    );
  }

  /// Signs in with a [PhoneAuthCredential] (manual or auto-retrieved).
  Future<UserCredential> signInWithPhoneCredential({
    required PhoneAuthCredential credential,
    String? fullName,
    String? phone,
    String? email,
    String? password,
  }) async {
    final result = await _auth.signInWithCredential(credential);
    final user = result.user;
    if (user != null) {
      if (password != null && password.isNotEmpty && phone != null) {
        await _linkPhonePassword(user, phone, password);
      }
      await _ensureUserDocument(
        user: user,
        name: fullName,
        phone: phone ?? user.phoneNumber,
        email: email,
      );
      await syncProfileToLocal(user.uid);
    }
    return result;
  }

  Future<void> _linkPhonePassword(
    User user,
    String phone,
    String password,
  ) async {
    try {
      final cred = EmailAuthProvider.credential(
        email: phoneToAuthEmail(phone),
        password: password,
      );
      await user.linkWithCredential(cred);
    } on FirebaseAuthException {
      // Ignore if email/password provider is already linked to this user.
    }
  }

  Future<void> updatePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Please login again.',
      );
    }
    if ((user.email == null || user.email!.isEmpty) &&
        user.phoneNumber != null &&
        user.phoneNumber!.isNotEmpty) {
      await _linkPhonePassword(user, user.phoneNumber!, newPassword);
      return;
    }
    await user.updatePassword(newPassword);
  }

  /// Signs in with email and password (user-only app).
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = result.user;
    if (user != null) {
      await _ensureUserDocument(user: user, email: email.trim());
      await syncProfileToLocal(user.uid);
    }
    return result;
  }

  /// Registers a new regular user with email and password.
  Future<UserCredential> registerWithEmail({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = result.user;
    if (user != null) {
      await user.updateDisplayName(name.trim());
      await _ensureUserDocument(
        user: user,
        name: name.trim(),
        phone: normalizeBdPhone(phone),
        email: email.trim(),
      );
      await syncProfileToLocal(user.uid);
    }
    return result;
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Updates password for the currently signed-in email user.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Please login again.',
      );
    }
    final email = user.email;
    if (email != null && email.isNotEmpty) {
      final cred = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);
    }
    await user.updatePassword(newPassword);
  }

  Future<void> _ensureUserDocument({
    required User user,
    String? name,
    String? phone,
    String? email,
  }) async {
    final docRef = _usersRef.doc(user.uid);
    final snapshot = await docRef.get();
    final now = FieldValue.serverTimestamp();
    if (!snapshot.exists) {
      await docRef.set({
        'uid': user.uid,
        'name': (name != null && name.isNotEmpty)
            ? name
            : (user.displayName ?? AppSettingsService.defaultName),
        'phone': (phone != null && phone.isNotEmpty)
            ? phone
            : (user.phoneNumber ?? ''),
        'email': email ?? user.email ?? '',
        'photoUrl': user.photoURL,
        'role': 'user',
        'createdAt': now,
        'updatedAt': now,
      });
      return;
    }
    final updates = <String, dynamic>{
      'updatedAt': now,
      if (name != null && name.isNotEmpty) 'name': name,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      if (email != null && email.isNotEmpty) 'email': email,
    };
    if (updates.length > 1) await docRef.update(updates);
  }

  /// Updates the current user's profile fields (including Cloudinary photoUrl).
  Future<void> updateUserDocument({
    String? name,
    String? phone,
    String? photoUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _ensureUserDocument(user: user);
    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
      if (name != null) 'name': name.trim(),
      if (phone != null) 'phone': phone.trim(),
      if (photoUrl != null) 'photoUrl': photoUrl.trim(),
    };
    await _usersRef.doc(user.uid).update(updates);
  }

  /// Fetches Firestore user data and caches it in [AppSettingsService].
  Future<void> syncProfileToLocal(String uid) async {
    final snapshot = await _usersRef.doc(uid).get();
    final data = snapshot.data();
    if (data == null) return;
    final settings = AppSettingsService();
    final name = (data['name'] as String?) ?? AppSettingsService.defaultName;
    final phone = (data['phone'] as String?) ?? AppSettingsService.defaultPhone;
    final photoUrl = data['photoUrl'] as String?;
    await settings.saveUserProfile(name: name, phone: phone);
    if (photoUrl != null && photoUrl.isNotEmpty) {
      await settings.saveUserPhoto(photoUrl);
    }
  }

  Future<void> signOut() => _auth.signOut();
}
