import 'dart:convert';

/// Parses FastAPI / generic JSON error bodies into a short user-facing string.
String parseApiErrorBody(String body) {
  final trimmed = body.trim();
  if (trimmed.isEmpty) return 'Something went wrong. Please try again.';
  try {
    final decoded = jsonDecode(trimmed);
    if (decoded is Map<String, dynamic>) {
      final detail = decoded['detail'];
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) {
          return '${first['msg']}';
        }
      }
    }
  } catch (_) {}
  return trimmed.length > 160 ? '${trimmed.substring(0, 157)}…' : trimmed;
}
