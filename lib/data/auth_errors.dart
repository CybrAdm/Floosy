import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

String loginErrorKey(Object error) {
  final blob = _blob(error);

  if (_has(blob, [
    'too-many-requests',
    'too_many_attempts',
    'too-many-attempts',
  ])) {
    return 'authTooManyRequests';
  }
  if (_has(blob, ['network-request-failed', 'network_request_failed'])) {
    return 'authNetworkError';
  }
  if (_has(blob, ['user-disabled', 'user_disabled'])) {
    return 'authUserDisabled';
  }
  if (_has(blob, ['invalid-email', 'invalid_email']) &&
      !_has(blob, ['invalid-credential', 'invalid_login'])) {
    return 'authInvalidEmail';
  }

  return 'authWrongCredentials';
}

String authErrorKey(Object error) {
  final blob = _blob(error);

  if (_has(blob, [
    'too-many-requests',
    'too_many_attempts',
    'too-many-attempts',
  ])) {
    return 'authTooManyRequests';
  }
  if (_has(blob, ['network-request-failed', 'network_request_failed'])) {
    return 'authNetworkError';
  }
  if (_has(blob, ['requires-recent-login', 'requires_recent_login'])) {
    return 'authTimeout';
  }
  if (_has(blob, ['user-disabled', 'user_disabled'])) {
    return 'authUserDisabled';
  }
  if (_has(blob, ['invalid-email', 'invalid_email']) &&
      !_has(blob, ['invalid-credential', 'invalid_login'])) {
    return 'authInvalidEmail';
  }
  if (_has(blob, [
    'email-already-in-use',
    'email_already_in_use',
    'email_exists',
  ])) {
    return 'authEmailInUse';
  }
  if (_has(blob, ['weak-password', 'weak_password'])) {
    return 'authWeakPassword';
  }
  if (_has(blob, [
    'wrong-password',
    'wrong_password',
    'invalid_password',
    'user-not-found',
    'user_not_found',
    'email_not_found',
    'invalid-credential',
    'invalid_credential',
    'invalid-login-credentials',
    'invalid_login_credentials',
    'internal-error',
    'internal_error',
    'internal error',
  ])) {
    return 'authWrongCredentials';
  }

  return 'authInternalError';
}

String _blob(Object error) {
  final parts = <String>[error.toString()];
  if (error is FirebaseAuthException) {
    parts.add(error.code);
    parts.add(error.message ?? '');
    parts.add(error.plugin);
    parts.add('${error.stackTrace}');
  }
  if (error is PlatformException) {
    parts.add(error.code);
    parts.add(error.message ?? '');
    parts.add('${error.details}');
  }
  return parts.join(' ').toLowerCase();
}

bool _has(String blob, List<String> needles) {
  return needles.any((needle) => blob.contains(needle.toLowerCase()));
}