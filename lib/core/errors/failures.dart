import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class Failure {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  String toString() => message;
}

class AppErrorFormatter {
  static String format(dynamic error) {
    if (error == null) return 'An unexpected error occurred.';

    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials') ||
          msg.contains('invalid credentials') ||
          msg.contains('wrong password') ||
          msg.contains('user not found')) {
        return 'Incorrect email or password. Please check your credentials and try again.';
      }
      if (msg.contains('email not confirmed') || msg.contains('unconfirmed')) {
        return 'Email address not verified yet. Please check your inbox for the verification code.';
      }
      if (msg.contains('already registered') ||
          msg.contains('user already exists')) {
        return 'An account with this email address already exists. Please sign in instead.';
      }
      if (msg.contains('rate limit') || msg.contains('too many requests')) {
        return 'Too many attempts. Please wait a few moments and try again.';
      }
      if (msg.contains('invalid email') || msg.contains('bad email')) {
        return 'Please enter a valid email address.';
      }
      if (msg.contains('password should be at least')) {
        return 'Password must be at least 6 characters long.';
      }
      return error.message;
    }

    if (error is PostgrestException) {
      if (error.code == 'PGRST205' ||
          error.message.contains('schema cache') ||
          error.message.contains('does not exist')) {
        return 'Database service is initializing. Please try again shortly.';
      }
      if (error.code == '23505') {
        return 'A record with these details already exists.';
      }
      return error.message;
    }

    final str = error.toString().toLowerCase();
    if (error is SocketException ||
        str.contains('socketexception') ||
        str.contains('network') ||
        str.contains('connection failed') ||
        str.contains('failed host lookup')) {
      return 'Network error. Please check your internet connection and try again.';
    }

    if (str.contains('unsupported file type')) {
      return 'Unsupported file format. Allowed formats: PDF, PPTX, DOCX, PNG, JPG.';
    }

    if (str.contains('user not authenticated')) {
      return 'Your session has expired. Please sign in again.';
    }

    var cleanMsg = error.toString();
    if (cleanMsg.startsWith('Exception: ')) {
      cleanMsg = cleanMsg.substring(11);
    }
    return cleanMsg;
  }
}
