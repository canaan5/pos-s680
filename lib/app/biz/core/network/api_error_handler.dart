import 'package:dio/dio.dart';

/// Custom exception class for API errors.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;
  final dynamic details;

  ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.details,
  });

  @override
  String toString() {
    return 'ApiException: $message (Status: $statusCode, Code: $errorCode)';
  }
}

/// Centralized API error handler.
class ApiErrorHandler {
  /// Convert DioException to user-friendly ApiException.
  static ApiException handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'Connection timeout. Please check your internet connection.',
          statusCode: null,
          errorCode: 'TIMEOUT',
        );

      case DioExceptionType.badResponse:
        return _handleResponseError(error);

      case DioExceptionType.cancel:
        return ApiException(
          message: 'Request was cancelled',
          statusCode: null,
          errorCode: 'CANCELLED',
        );

      case DioExceptionType.connectionError:
        return ApiException(
          message: 'No internet connection. Please check your network.',
          statusCode: null,
          errorCode: 'NO_INTERNET',
        );

      case DioExceptionType.badCertificate:
        return ApiException(
          message: 'Certificate validation failed',
          statusCode: null,
          errorCode: 'BAD_CERTIFICATE',
        );

      case DioExceptionType.unknown:
        return ApiException(
          message: 'An unexpected error occurred. Please try again.',
          statusCode: null,
          errorCode: 'UNKNOWN',
          details: error.message,
        );
    }
  }

  static ApiException _handleResponseError(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode ?? 0;

    String message = 'An error occurred';
    String? errorCode;
    dynamic details;

    if (response?.data != null) {
      final data = response!.data;

      if (data is Map) {
        // Prioritize 'errors' array if it exists (for validation errors)
        final errorsField = data['errors'];
        if (errorsField is List && errorsField.isNotEmpty) {
          message = errorsField.join('\n');
        } else {
          // Fall back through common message keys; upstream proxies (e.g.
          // Cloudflare 5xx pages) use 'title'/'detail', our backend uses
          // 'message'/'error'. Sanitize so raw internal/provider errors never
          // reach the user.
          message = sanitizeMessage(
            _asString(data['message']) ??
                _asString(data['error']) ??
                _asString(data['title']) ??
                _asString(data['detail']),
            statusCode: statusCode,
          );
        }
        // Cloudflare returns `error_code` as an int; coerce defensively.
        errorCode = _asString(data['code']) ?? _asString(data['error_code']);
        details = data['details'];
      } else {
        message = sanitizeMessage(data.toString(), statusCode: statusCode);
      }
    }

    // Provide status code specific messages if no message from backend
    if (message == 'An error occurred') {
      message = _getStatusCodeMessage(statusCode);
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      errorCode: errorCode ?? 'HTTP_$statusCode',
      details: details,
    );
  }

  static String? _asString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    return value.toString();
  }

  /// Generic, production-ready message shown whenever a raw/technical error
  /// would otherwise reach the user.
  static const String genericErrorMessage =
      'Something went wrong. Please try again.';

  /// Patterns that mark a message as raw/technical. Kept conservative so real
  /// user-facing messages ("Insufficient balance", "Invalid transaction PIN",
  /// validation errors, …) pass through unchanged while leaked error chains —
  /// e.g. `pacetopper API error: API request failed with status 400: {...}` —
  /// are caught.
  static final List<RegExp> _technicalPatterns = [
    RegExp(r'api request failed', caseSensitive: false),
    RegExp(r'\bapi error\b', caseSensitive: false),
    RegExp(r'pacetopper', caseSensitive: false),
    RegExp(r'response\s*code', caseSensitive: false),
    RegExp(r'status\s+\d{3}', caseSensitive: false),
    RegExp(
      r'failed to (marshal|unmarshal|execute|read|create|parse|connect|commit|start|decode|encode|fetch|process|generate|verify|update|store)',
      caseSensitive: false,
    ),
    RegExp(r'\b(sql|pq|gorm|ent|redis|mongo|dial tcp):', caseSensitive: false),
    RegExp(
      r'(panic:|goroutine|nil pointer|runtime error|segmentation fault|invalid memory)',
      caseSensitive: false,
    ),
    RegExp(
      r'(no such host|connection refused|i/o timeout|context deadline exceeded|connection reset)',
      caseSensitive: false,
    ),
    // Dart runtime / framework errors that must never reach users.
    RegExp(
      r'(SocketException|HttpException|FormatException|HandshakeException|TimeoutException|is not a subtype|NoSuchMethodError|RangeError|_TypeError|Null check operator|Bad state)',
      caseSensitive: false,
    ),
    RegExp(r'\{\s*"'), // JSON object blob
    RegExp(r'"\s*:\s*"'), // JSON key/value pair
    RegExp(r'%!'), // Go formatting error verb
    RegExp(r'0x[0-9a-fA-F]{4,}'), // memory address
    RegExp(r'\.(go|dart):\d+'), // file:line
    RegExp(r'https?://'), // raw URL
  ];

  /// Returns a user-safe message. If [raw] is empty or looks technical it is
  /// replaced with a friendly message (status-code aware when [statusCode] is
  /// provided); otherwise the trimmed message is returned unchanged.
  ///
  /// Call this anywhere a backend `message` field or a caught exception would
  /// otherwise be shown directly to the user.
  static String sanitizeMessage(dynamic raw, {int? statusCode}) {
    final msg = raw?.toString().trim() ?? '';
    if (msg.isEmpty) {
      return (statusCode != null && statusCode != 0)
          ? _getStatusCodeMessage(statusCode)
          : genericErrorMessage;
    }
    final looksTechnical =
        msg.length > 200 || _technicalPatterns.any((re) => re.hasMatch(msg));
    return looksTechnical ? genericErrorMessage : msg;
  }

  static String _getStatusCodeMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Unauthorized. Please login again.';
      case 403:
        return 'Access denied.';
      case 404:
        return 'Requested resource not found.';
      case 409:
        return 'Conflict. This record may already exist.';
      case 422:
        return 'Validation error. Please check your input.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Server error. Please try again later.';
      case 502:
        return 'The server is temporarily unavailable. Please try again in a moment.';
      case 503:
        return 'Service unavailable. Please try again later.';
      case 504:
        return 'The server took too long to respond. Please try again.';
      default:
        return 'An error occurred (Status: $statusCode)';
    }
  }

  /// Get user-friendly error message from any error type. The result is always
  /// sanitized, so it is safe to display directly to the user.
  static String getUserMessage(dynamic error) {
    if (error is ApiException) {
      // Already sanitized when built via handleError, but re-run defensively in
      // case the exception was constructed elsewhere with a raw message.
      return sanitizeMessage(error.message);
    } else if (error is DioException) {
      return handleError(error).message;
    } else if (error is Exception) {
      // Strip Dart's default "Exception: " prefix if present, then sanitize.
      final raw = error.toString();
      final stripped = raw.startsWith('Exception: ')
          ? raw.substring('Exception: '.length)
          : raw;
      return sanitizeMessage(stripped);
    }
    return sanitizeMessage(error?.toString());
  }
}
