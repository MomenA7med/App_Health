import 'package:app_health/features/chat/data/models/chat_enums.dart';

/// One page of `{items, page, pageSize, totalCount}`.
class ChatPageModel<T> {
  final List<T> items;
  final int page;
  final int pageSize;
  final int totalCount;

  const ChatPageModel({
    required this.items,
    this.page = 1,
    this.pageSize = 20,
    this.totalCount = 0,
  });

  factory ChatPageModel.fromResponse(
    Map<String, dynamic> response,
    T Function(Map<String, dynamic>) parse,
  ) {
    final data = response['data'] as Map<String, dynamic>? ?? const {};
    return ChatPageModel<T>(
      items: (data['items'] as List<dynamic>? ?? const [])
          .map((item) => parse(item as Map<String, dynamic>))
          .toList(),
      page: parseChatInt(data['page']),
      pageSize: parseChatInt(data['pageSize']),
      totalCount: parseChatInt(data['totalCount']),
    );
  }

  bool get hasNext => page * pageSize < totalCount;
}
