import 'dart:io';

import 'package:dio/dio.dart';
import 'package:sprinto/core/error/exceptions.dart';

/// Translates a [DioException] into a typed [AppException] with a clean,
/// human-readable message.
///
/// This is the single place that understands transport failures and the two
/// FastAPI error shapes, so datasources stay free of status-code juggling and
/// the rest of the app never sees a raw [DioException].
AppException mapDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.badCertificate:
      return const NetworkException('Could not establish a secure connection.');
    case DioExceptionType.cancel:
      return const ServerException('The request was cancelled.');
    case DioExceptionType.badResponse:
      final status = error.response?.statusCode;
      final message =
          _parseErrorBody(error.response?.data) ?? _messageForStatus(status);
      // A surfaced 401 here means refresh already failed (or there was no
      // refresh path); treat it as an auth failure rather than a generic one.
      if (status == 401) return AuthException(message);
      return ServerException(message, statusCode: status);
    case DioExceptionType.unknown:
      if (error.error is SocketException) return const NetworkException();
      return ServerException(error.message ?? _genericMessage);
  }
}

/// Parses the FastAPI error body into a single string.
///
/// Handles both `{"detail": "..."}` (HTTPException) and the 422 validation form
/// `{"detail": [{"loc": ..., "msg": ...}]}`.
String? _parseErrorBody(Object? data) {
  if (data is! Map) return null;
  final detail = data['detail'];

  if (detail is String && detail.isNotEmpty) return detail;

  if (detail is List && detail.isNotEmpty) {
    final first = detail.first;
    if (first is Map && first['msg'] is String) {
      return first['msg'] as String;
    }
  }
  return null;
}

String _messageForStatus(int? status) {
  if (status == null) return _genericMessage;
  return switch (status) {
    400 => 'That request was invalid.',
    401 => 'Your session has expired. Please log in again.',
    403 => "You don't have permission to do that.",
    404 => "We couldn't find what you were looking for.",
    409 => 'That conflicts with something that already exists.',
    422 => 'Please check the details and try again.',
    _ when status >= 500 =>
      'The server ran into a problem. Please try again shortly.',
    _ => _genericMessage,
  };
}

const String _genericMessage = 'Something went wrong. Please try again.';
