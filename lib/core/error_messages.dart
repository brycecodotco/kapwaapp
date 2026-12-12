import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

class FriendlyErrors {
  static String fromAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Incorrect email or password. Please double-check and try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Try logging in instead.';
      case 'weak-password':
        return 'Your password is too short. Please use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support for help.';
      case 'too-many-requests':
        return 'Too many login attempts. Please wait a few minutes and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please check your Wi-Fi or mobile data.';
      case 'operation-not-allowed':
        return 'This sign-in method is currently unavailable.';
      default:
        return 'Something went wrong while signing in. Please try again.';
    }
  }

  static String fromException(Object e, {String fallback = 'Something went wrong. Please try again.'}) {
    if (e is FirebaseAuthException) return fromAuth(e);
    if (e is TimeoutException) {
      return 'The request took too long. Please check your internet connection and try again.';
    }
    final msg = e.toString().toLowerCase();
    if (msg.contains('socketexception') ||
        msg.contains('network') ||
        msg.contains('failed host lookup') ||
        msg.contains('connection')) {
      return 'Unable to connect. Please check your internet connection and try again.';
    }
    if (msg.contains('permission-denied') || msg.contains('permission_denied')) {
      return 'You do not have permission to perform this action.';
    }
    return fallback;
  }
}