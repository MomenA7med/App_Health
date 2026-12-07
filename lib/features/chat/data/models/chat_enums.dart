enum ChatTargetType {
  doctor('Doctor'),
  pharmacy('Pharmacy'),
  hospital('Hospital'),
  laboratory('Laboratory'),
  radiologyCenter('RadiologyCenter');

  final String apiValue;

  const ChatTargetType(this.apiValue);

  static ChatTargetType? fromApi(dynamic value) {
    for (final ChatTargetType type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}

enum ChatMessageType {
  text('Text'),
  image('Image'),
  file('File'),
  audio('Audio');

  final String apiValue;

  const ChatMessageType(this.apiValue);

  static ChatMessageType? fromApi(dynamic value) {
    for (final ChatMessageType type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}

enum ChatMessageStatus {
  sent('Sent'),
  delivered('Delivered'),
  read('Read');

  final String apiValue;

  const ChatMessageStatus(this.apiValue);

  static ChatMessageStatus fromApi(dynamic value) {
    for (final ChatMessageStatus status in values) {
      if (status.apiValue == value) return status;
    }
    return ChatMessageStatus.sent;
  }
}

/// The API sends UTC times; the app shows them in local time.
DateTime? parseChatDate(dynamic value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// Numbers may arrive as int or string.
int parseChatInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}
