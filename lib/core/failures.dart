import 'package:health_fitness_tracker/core/strings.dart';

/// A typed failure surfaced to the UI. Repositories return these instead of
/// raw SDK exceptions (AGENT.md §8).
sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  /// User-facing text. Always a value from [Strings]; never a raw SDK message.
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

final class AuthFailure extends AppFailure {
  const AuthFailure(super.message);
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure() : super(Strings.errNoNetwork);
}

final class PermissionFailure extends AppFailure {
  const PermissionFailure() : super(Strings.errorGeneric);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure() : super(Strings.errUnknown);
}

/// Input that failed local validation before any network call.
final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

/// The in-house API answered with an error envelope, timed out, or is not
/// configured. [code] is the PRD-03 §2 code (or a client-side one).
final class ApiFailure extends AppFailure {
  const ApiFailure(this.code, super.message, {this.status});

  final String code;
  final int? status;

  bool get isProfileIncomplete => code == ApiCodes.profileIncomplete;
  bool get isCityNotFound => code == ApiCodes.cityNotFound;
  bool get isProviderUnavailable => code == ApiCodes.providerUnavailable;

  /// Worth retrying later (offline, slow cold start, server hiccup).
  bool get isTransient =>
      code == ApiCodes.network ||
      code == ApiCodes.timeout ||
      code == ApiCodes.internal ||
      code == ApiCodes.providerUnavailable ||
      code == ApiCodes.rateLimited;
}

/// Food search could not reach Open Food Facts and nothing was cached.
final class FoodSearchUnavailableFailure extends AppFailure {
  const FoodSearchUnavailableFailure() : super(Strings.foodSearchUnavailable);
}

abstract final class ApiCodes {
  static const validation = 'VALIDATION_ERROR';
  static const authInvalid = 'AUTH_INVALID';
  static const forbidden = 'FORBIDDEN';
  static const cityNotFound = 'CITY_NOT_FOUND';
  static const notFound = 'NOT_FOUND';
  static const profileIncomplete = 'PROFILE_INCOMPLETE';
  static const rateLimited = 'RATE_LIMITED';
  static const providerUnavailable = 'PROVIDER_UNAVAILABLE';
  static const internal = 'INTERNAL';

  // Client-side codes.
  static const network = 'NETWORK';
  static const timeout = 'TIMEOUT';
  static const notConfigured = 'NOT_CONFIGURED';
}

/// Maps an API error (status + decoded body) to a typed failure with plain
/// copy. Pure, so it is unit-tested without a network (PRD-01 §6).
ApiFailure apiFailureFrom(int? status, Object? body) {
  String? code;
  if (body is Map && body['error'] is Map) {
    final c = (body['error'] as Map)['code'];
    if (c is String) code = c;
  }
  code ??= switch (status) {
    400 => ApiCodes.validation,
    401 => ApiCodes.authInvalid,
    403 => ApiCodes.forbidden,
    404 => ApiCodes.notFound,
    409 => ApiCodes.profileIncomplete,
    429 => ApiCodes.rateLimited,
    503 => ApiCodes.providerUnavailable,
    _ => ApiCodes.internal,
  };
  final message = switch (code) {
    ApiCodes.validation => Strings.errApiValidation,
    ApiCodes.authInvalid => Strings.errApiAuth,
    ApiCodes.cityNotFound => Strings.errCityNotFound,
    ApiCodes.profileIncomplete => Strings.errProfileIncomplete,
    ApiCodes.rateLimited => Strings.errTooManyRequests,
    ApiCodes.providerUnavailable => Strings.errProviderUnavailable,
    ApiCodes.notFound => Strings.errNotFound,
    _ => Strings.errServer,
  };
  return ApiFailure(code, message, status: status);
}

/// Maps a `FirebaseAuthException.code` onto a plain-language message.
///
/// Kept as a pure function so it is unit-testable without Firebase
/// (PRD-01 §6: failure mapping is a unit-test concern).
String authErrorCodeToMessage(String? code) {
  return switch (code) {
    'wrong-password' || 'invalid-credential' => Strings.errWrongPassword,
    'invalid-email' => Strings.errInvalidEmail,
    'user-not-found' => Strings.errUserNotFound,
    'user-disabled' => Strings.errUserNotFound,
    'email-already-in-use' => Strings.errEmailInUse,
    'weak-password' => Strings.errWeakPassword,
    'too-many-requests' => Strings.errTooManyRequests,
    'network-request-failed' => Strings.errNoNetwork,
    'operation-not-allowed' => Strings.errUnknown,
    'account-exists-with-different-credential' => Strings.errEmailInUse,
    'requires-recent-login' => Strings.errUnknown,
    _ => Strings.errUnknown,
  };
}
