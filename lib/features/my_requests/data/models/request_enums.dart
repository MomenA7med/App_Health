/// Parses an API enum that may arrive as its name ("HasReplies") or as its
/// numeric value (1).
T _parseEnum<T extends Enum>(List<T> values, dynamic raw, T fallback) {
  if (raw is int && raw >= 0 && raw < values.length) return values[raw];
  if (raw is String) {
    final int? index = int.tryParse(raw);
    if (index != null && index >= 0 && index < values.length) {
      return values[index];
    }
    final String normalized = raw.toLowerCase();
    for (final value in values) {
      if (value.name.toLowerCase() == normalized) return value;
    }
  }
  return fallback;
}

/// Overall state of a request (0..3 on the backend).
enum RequestStatus {
  pendingReplies,
  hasReplies,
  confirmed,
  cancelled;

  static RequestStatus fromApi(dynamic raw) =>
      _parseEnum(values, raw, RequestStatus.pendingReplies);
}

/// What the request is about (0..2 on the backend).
enum RequestType {
  prescription,
  labTest,
  radiologyScan;

  static RequestType fromApi(dynamic raw) =>
      _parseEnum(values, raw, RequestType.prescription);
}

/// Reply state of one facility the request was sent to (0..3).
enum TargetReplyStatus {
  pending,
  availableFull,
  availablePartial,
  unavailable;

  static TargetReplyStatus fromApi(dynamic raw) =>
      _parseEnum(values, raw, TargetReplyStatus.pending);
}
