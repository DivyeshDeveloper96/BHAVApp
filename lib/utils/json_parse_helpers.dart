// Shared safe-parsing helpers for JSON deserialization.
// Handles int, double, String, and null values gracefully.

/// Safely parses an int from dynamic (handles int, String, double, null).
int parseInt(dynamic value) {
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

/// Safely parses a double from dynamic (handles double, int, String, null).
double parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

/// Safely parses a bool from dynamic (handles bool, int 0/1, String "true"/"1").
bool parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) return value == '1' || value.toLowerCase() == 'true';
  return false;
}
