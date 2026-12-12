import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' show Locale, ThemeMode;
import 'package:get/get.dart';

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
  CollectionReference<Map<String, dynamic>> get _couponClaimsRef =>
      _firestore.collection(ApiEndpoints.firebaseCollectionCouponClaims);

  static bool _isSyntheticAuthEmail(String? value) =>
      value != null && value.trim().toLowerCase().endsWith('@raibus.app');

  static String _phoneClaimId(String phone) =>
      normalizeBdPhone(phone).replaceAll('+', '');

  static String _emailClaimId(String email) =>
      'email_${email.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}';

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
  /// Enforces that both [phone] and [email] are not already used by another account.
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
      try {
        await _assertPhoneAndEmailUnused(
          uid: user.uid,
          phone: normalizeBdPhone(phone),
          email: email.trim(),
        );
        await user.updateDisplayName(name.trim());
        await _ensureUserDocument(
          user: user,
          name: name.trim(),
          phone: normalizeBdPhone(phone),
          email: email.trim(),
        );
        await syncProfileToLocal(user.uid);
      } catch (e) {
        await user.delete();
        rethrow;
      }
    }
    return result;
  }

  /// Signs in with phone number and password (no CAPTCHA).
  Future<UserCredential> signInWithPhonePassword({
    required String phone,
    required String password,
  }) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: phoneToAuthEmail(phone),
      password: password,
    );
    final user = result.user;
    if (user != null) {
      await _ensureUserDocument(
        user: user,
        phone: normalizeBdPhone(phone),
      );
      await syncProfileToLocal(user.uid);
    }
    return result;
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
      try {
        await _assertPhoneAndEmailUnused(
          uid: user.uid,
          phone: normalizeBdPhone(phone),
          email: email.trim(),
        );
        await user.updateDisplayName(name.trim());
        await _ensureUserDocument(
          user: user,
          name: name.trim(),
          phone: normalizeBdPhone(phone),
          email: email.trim(),
        );
        await syncProfileToLocal(user.uid);
      } catch (e) {
        await user.delete();
        rethrow;
      }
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
    final cleanEmail = (email != null &&
            email.trim().isNotEmpty &&
            !_isSyntheticAuthEmail(email))
        ? email.trim()
        : ((user.email != null && !_isSyntheticAuthEmail(user.email))
            ? user.email!.trim()
            : '');
    final cleanPhone = (phone != null && phone.trim().isNotEmpty)
        ? phone.trim()
        : (user.phoneNumber ?? '');

    if (!snapshot.exists) {
      final claimInfo = await _readPreviousCouponClaims(
        phone: cleanPhone,
        email: cleanEmail,
      );
      await docRef.set({
        'uid': user.uid,
        'name': (name != null && name.isNotEmpty)
            ? name
            : (user.displayName ?? AppSettingsService.defaultName),
        'phone': cleanPhone,
        'email': cleanEmail,
        'photoUrl': user.photoURL,
        'role': 'user',
        'themeMode': 'system',
        'language': AppSettingsService.localeToString(
          Get.locale ?? const Locale('en', 'US'),
        ),
        if (claimInfo.blocked) 'newUserCouponBlocked': true,
        if (claimInfo.usage.isNotEmpty) 'couponUsage': claimInfo.usage,
        'createdAt': now,
        'updatedAt': now,
      });
      await _registerActiveClaims(
        uid: user.uid,
        phone: cleanPhone,
        email: cleanEmail,
      );
      return;
    }
    final updates = <String, dynamic>{
      'updatedAt': now,
      if (name != null && name.isNotEmpty) 'name': name,
      if (cleanPhone.isNotEmpty) 'phone': cleanPhone,
      if (cleanEmail.isNotEmpty) 'email': cleanEmail,
    };
    if (updates.length > 1) await docRef.update(updates);
    await _registerActiveClaims(
      uid: user.uid,
      phone: cleanPhone,
      email: cleanEmail,
    );
  }

  Future<void> _assertPhoneAndEmailUnused({
    required String uid,
    required String phone,
    required String email,
  }) async {
    if (phone.isNotEmpty) {
      final phoneSnap = await _couponClaimsRef.doc(_phoneClaimId(phone)).get();
      final existingUid = phoneSnap.data()?['activeUid'] as String?;
      if (existingUid != null && existingUid.isNotEmpty && existingUid != uid) {
        throw FirebaseAuthException(
          code: 'phone-already-in-use',
          message:
              'This phone number is already registered. Please login instead.',
        );
      }
    }
    if (email.isNotEmpty && !_isSyntheticAuthEmail(email)) {
      final emailSnap = await _couponClaimsRef.doc(_emailClaimId(email)).get();
      final existingUid = emailSnap.data()?['activeUid'] as String?;
      if (existingUid != null && existingUid.isNotEmpty && existingUid != uid) {
        throw FirebaseAuthException(
          code: 'email-already-in-use',
          message:
              'This email address is already registered. Please login instead.',
        );
      }
    }
  }

  Future<void> _registerActiveClaims({
    required String uid,
    required String phone,
    required String email,
  }) async {
    final now = FieldValue.serverTimestamp();
    try {
      if (phone.isNotEmpty) {
        await _couponClaimsRef.doc(_phoneClaimId(phone)).set({
          'activeUid': uid,
          'phone': phone,
          'updatedAt': now,
        }, SetOptions(merge: true));
      }
      if (email.isNotEmpty && !_isSyntheticAuthEmail(email)) {
        await _couponClaimsRef.doc(_emailClaimId(email)).set({
          'activeUid': uid,
          'email': email.toLowerCase(),
          'updatedAt': now,
        }, SetOptions(merge: true));
      }
    } on FirebaseException {
      // Do not block sign-in if claim index update fails.
    }
  }

  Future<({bool blocked, Map<String, int> usage})> _readPreviousCouponClaims({
    required String phone,
    required String email,
  }) async {
    try {
      final docIds = <String>[
        if (phone.isNotEmpty) _phoneClaimId(phone),
        if (email.isNotEmpty) _emailClaimId(email),
      ];
      for (final id in docIds) {
        final snap = await _couponClaimsRef.doc(id).get();
        final data = snap.data();
        if (data == null) continue;
        final blocked = data['newUserCouponBlocked'] == true;
        final rawUsage = data['couponUsage'];
        final usage = <String, int>{};
        if (rawUsage is Map) {
          rawUsage.forEach((k, v) {
            usage['$k'] = (v as num?)?.toInt() ?? 0;
          });
        }
        if (blocked || usage.isNotEmpty) {
          return (blocked: blocked, usage: usage);
        }
      }
    } on FirebaseException {
      // Ignore if rules block reading claims.
    }
    return (blocked: false, usage: const <String, int>{});
  }

  /// Updates the current user's profile fields (including Cloudinary photoUrl).
  Future<void> updateUserDocument({
    String? name,
    String? phone,
    String? photoUrl,
    String? themeMode,
    String? language,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _ensureUserDocument(user: user);
    final updates = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
      if (name != null) 'name': name.trim(),
      if (phone != null) 'phone': phone.trim(),
      if (photoUrl != null) 'photoUrl': photoUrl.trim(),
      if (themeMode != null) 'themeMode': themeMode.trim(),
      if (language != null) 'language': language.trim(),
    };
    try {
      await _usersRef.doc(user.uid).update(updates);
    } on FirebaseException {
      // Fallback without preference fields if older Firestore rules reject them.
      updates.remove('themeMode');
      updates.remove('language');
      if (updates.length > 1) {
        await _usersRef.doc(user.uid).update(updates);
      }
    }
  }

  /// Fetches Firestore user data and caches it in [AppSettingsService].
  Future<void> syncProfileToLocal(String uid) async {
    final snapshot = await _usersRef.doc(uid).get();
    final data = snapshot.data();
    final settings = AppSettingsService();
    if (data != null) {
      final name = (data['name'] as String?) ?? AppSettingsService.defaultName;
      final phone = (data['phone'] as String?) ?? AppSettingsService.defaultPhone;
      final photoUrl = data['photoUrl'] as String?;
      await settings.saveUserProfile(name: name, phone: phone);
      await settings.saveUserPhoto(photoUrl);

      final remoteTheme = data['themeMode'] as String?;
      if (remoteTheme != null && remoteTheme.isNotEmpty) {
        await settings.saveThemeMode(
          AppSettingsService.parseThemeMode(remoteTheme),
          uid: uid,
        );
      }
      final remoteLang = data['language'] as String?;
      if (remoteLang != null && remoteLang.isNotEmpty) {
        await settings.saveLocale(
          AppSettingsService.parseLocale(remoteLang),
          uid: uid,
        );
      }
    }

    final resolvedTheme = await settings.getThemeMode(uid: uid);
    final resolvedLocale = await settings.getLocale(uid: uid);
    Get.changeThemeMode(resolvedTheme);
    Get.updateLocale(resolvedLocale);
  }

  /// Records coupon claim history, deletes Firestore profile & Auth account.
  Future<void> deleteCurrentAccount({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Please login again.',
      );
    }

    if (password != null && password.isNotEmpty && user.email != null) {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(cred);
    }

    final uid = user.uid;
    final userDoc = await _usersRef.doc(uid).get();
    final userData = userDoc.data();
    final phone = (userData?['phone'] as String?) ?? user.phoneNumber ?? '';
    final email = (userData?['email'] as String?) ?? '';
    final couponUsage = userData?['couponUsage'];

    await _saveDeletedAccountClaims(
      phone: phone,
      email: email,
      couponUsage: couponUsage is Map ? couponUsage : const {},
    );

    await _usersRef.doc(uid).delete();
    await user.delete();

    final settings = AppSettingsService();
    await settings.clearUserProfile();
    await settings.clearUserPreferences(uid);
    Get.changeThemeMode(ThemeMode.system);
    Get.updateLocale(await settings.getLocale());
  }

  Future<void> _saveDeletedAccountClaims({
    required String phone,
    required String email,
    required Map<dynamic, dynamic> couponUsage,
  }) async {
    final payload = <String, dynamic>{
      'newUserCouponBlocked': true,
      'activeUid': FieldValue.delete(),
      if (couponUsage.isNotEmpty) 'couponUsage': couponUsage,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      if (phone.trim().isNotEmpty) {
        await _couponClaimsRef
            .doc(_phoneClaimId(phone))
            .set({...payload, 'phone': phone.trim()}, SetOptions(merge: true));
      }
      if (email.trim().isNotEmpty && !_isSyntheticAuthEmail(email)) {
        await _couponClaimsRef.doc(_emailClaimId(email)).set(
          {...payload, 'email': email.trim().toLowerCase()},
          SetOptions(merge: true),
        );
      }
    } on FirebaseException {
      // Do not block account deletion if claim write fails.
    }
  }

  Future<void> signOut() async {
    await AppSettingsService().clearUserProfile();
    Get.changeThemeMode(ThemeMode.system);
    await _auth.signOut();
  }
}
