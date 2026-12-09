import 'package:firebase_auth/firebase_auth.dart';

String authErrorMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'email-already-in-use':
      return 'An account already uses this email. Try signing in instead.';
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'weak-password':
      return 'Choose a stronger password with at least 6 characters.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return 'The email or password is incorrect.';
    case 'operation-not-allowed':
      return 'Email and password sign-in is not enabled in Firebase Console.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a little and try again.';
    case 'network-request-failed':
      return 'Network connection failed. Check your internet and try again.';
    default:
      return error.message ?? 'Authentication failed. Please try again.';
  }
}
