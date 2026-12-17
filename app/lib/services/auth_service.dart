import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Role stored on the Firestore `users/{uid}` document.
enum UserRole { citizen, employee }

extension UserRoleX on UserRole {
  /// Value written to / read from Firestore.
  String get firestoreValue => name;

  String get label => this == UserRole.citizen ? 'Citizen' : 'Employee';
}

/// Signed-in user as the UI needs it: identity plus Firestore role.
class AuthUserProfile {
  const AuthUserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
}

/// User-facing auth failure. [message] is safe to show in the UI as-is.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Auth operations the screens depend on.
///
/// Screens take an optional [AuthService]; the real app injects
/// [FirebaseAuthService] from `main()`, tests inject a fake, so widget
/// tests never touch Firebase.
abstract class AuthService {
  /// Signs in and verifies the Firestore role matches [requiredRole]
  /// (the tab the user picked). On a missing profile or role mismatch
  /// the session is signed back out and an [AuthException] is thrown.
  Future<AuthUserProfile> signIn({
    required String email,
    required String password,
    required UserRole requiredRole,
  });

  /// Creates a citizen account: Firebase Auth user plus a
  /// `users/{uid}` document with role `citizen`.
  Future<AuthUserProfile> signUpCitizen({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  /// Profile of the persisted session, or null when signed out.
  /// A session whose profile document is missing/invalid is signed
  /// out and reported as an [AuthException].
  Future<AuthUserProfile?> restoreSession();
}

/// Builds a profile from a `users/{uid}` document, enforcing the
/// missing-document and role-mismatch rules. Pure, so it is unit
/// tested without Firebase.
AuthUserProfile profileFromUserDoc({
  required String uid,
  required String? authEmail,
  required Map<String, dynamic>? data,
  UserRole? requiredRole,
}) {
  if (data == null) {
    throw const AuthException(
      'Your account profile is missing, so we cannot sign you in. '
      'Please contact support or your department administrator.',
    );
  }
  final role = switch (data['role']) {
    'citizen' => UserRole.citizen,
    'employee' => UserRole.employee,
    _ => null,
  };
  if (role == null) {
    throw const AuthException(
      'Your account profile has no valid role, so we cannot sign you in. '
      'Please contact support or your department administrator.',
    );
  }
  if (requiredRole != null && role != requiredRole) {
    throw AuthException(
      'This account is registered as a ${role.label.toLowerCase()} account. '
      'Use the ${role.label} tab to sign in.',
    );
  }
  final name = (data['name'] as String?)?.trim() ?? '';
  final email = (data['email'] as String?)?.trim();
  return AuthUserProfile(
    uid: uid,
    name: name,
    email: (email == null || email.isEmpty) ? (authEmail ?? '') : email,
    role: role,
  );
}

/// Friendly UI message for a Firebase Auth error [code]. Pure and
/// unit tested.
String friendlyFirebaseAuthError(String code) {
  return switch (code) {
    'invalid-email' => 'Enter a valid email address.',
    'user-not-found' => 'No account found for this email. '
        'Check the email or create an account.',
    'wrong-password' ||
    'invalid-credential' =>
      'Incorrect email or password. Check your details and try again.',
    'email-already-in-use' =>
      'An account already exists for this email. Try signing in instead.',
    'weak-password' => 'That password is too weak. Use at least 6 characters.',
    'missing-password' => 'Enter your password.',
    'network-request-failed' =>
      'Network error. Check your connection and try again.',
    'too-many-requests' =>
      'Too many attempts. Wait a little while and try again.',
    'user-disabled' => 'This account has been disabled. '
        'Contact support or your department administrator.',
    'operation-not-allowed' =>
      'Email sign-in is not enabled for this app yet. Contact support.',
    _ => 'Something went wrong. Please try again.',
  };
}

String _friendlyFirestoreError(String code) {
  return switch (code) {
    'unavailable' ||
    'deadline-exceeded' =>
      'Network error. Check your connection and try again.',
    'permission-denied' => 'Your account does not have permission to do that. '
        'Contact support or your department administrator.',
    _ => 'Something went wrong. Please try again.',
  };
}

/// Real implementation backed by Firebase Auth + Cloud Firestore
/// (project fixly-39b04, Spark plan).
///
/// Constructing it does not touch Firebase: the SDK singletons are
/// resolved lazily inside each call, so pumping screens that default
/// to this service in tests is safe as long as no auth action runs.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _authOverride = auth,
        _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Future<AuthUserProfile> signIn({
    required String email,
    required String password,
    required UserRole requiredRole,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          'Sign-in failed. Please try again.',
        );
      }
      final doc = await _users.doc(user.uid).get();
      return profileFromUserDoc(
        uid: user.uid,
        authEmail: user.email,
        data: doc.data(),
        requiredRole: requiredRole,
      );
    } on AuthException {
      // Missing profile or wrong tab: do not leave a live session.
      await _signOutQuietly();
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthException(friendlyFirebaseAuthError(e.code));
    } on FirebaseException catch (e) {
      await _signOutQuietly();
      throw AuthException(_friendlyFirestoreError(e.code));
    }
  }

  @override
  Future<AuthUserProfile> signUpCitizen({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    User? user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      user = credential.user;
      if (user == null) {
        throw const AuthException(
          'Account creation failed. Please try again.',
        );
      }
      await _users.doc(user.uid).set({
        'name': trimmedName,
        'email': trimmedEmail,
        'role': UserRole.citizen.firestoreValue,
        'createdAt': FieldValue.serverTimestamp(),
      });
      // Best effort: the Firestore document is the source of truth.
      try {
        await user.updateDisplayName(trimmedName);
      } on FirebaseException {
        // Ignore; profile name already saved in Firestore.
      }
      return AuthUserProfile(
        uid: user.uid,
        name: trimmedName,
        email: trimmedEmail,
        role: UserRole.citizen,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(friendlyFirebaseAuthError(e.code));
    } on FirebaseException catch (e) {
      // Auth user exists but the profile write failed: roll the
      // account back so the user can retry with the same email.
      if (user != null) {
        try {
          await user.delete();
        } on FirebaseException {
          await _signOutQuietly();
        }
      }
      throw AuthException(
        'Your account could not be set up. '
        '${_friendlyFirestoreError(e.code)}',
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(friendlyFirebaseAuthError(e.code));
    } on FirebaseException catch (e) {
      throw AuthException(_friendlyFirestoreError(e.code));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseException catch (e) {
      throw AuthException(_friendlyFirestoreError(e.code));
    }
  }

  @override
  Future<AuthUserProfile?> restoreSession() async {
    final User? user;
    try {
      user = _auth.currentUser;
    } on FirebaseException catch (e) {
      throw AuthException(_friendlyFirestoreError(e.code));
    }
    if (user == null) return null;
    try {
      final doc = await _users.doc(user.uid).get();
      return profileFromUserDoc(
        uid: user.uid,
        authEmail: user.email,
        data: doc.data(),
      );
    } on AuthException {
      await _signOutQuietly();
      rethrow;
    } on FirebaseException catch (e) {
      throw AuthException(_friendlyFirestoreError(e.code));
    }
  }

  Future<void> _signOutQuietly() async {
    try {
      await _auth.signOut();
    } on FirebaseException {
      // Best effort only; the original error is what the UI shows.
    }
  }
}
