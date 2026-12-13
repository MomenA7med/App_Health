import 'package:equatable/equatable.dart';

class MyRequestsSendModel extends Equatable {
  final String? search;
  final int page;
  final int pageSize;

  const MyRequestsSendModel({this.search, this.page = 1, this.pageSize = 10});

  Map<String, dynamic> toMap() {
    final String trimmedSearch = search?.trim() ?? '';
    return {
      if (trimmedSearch.isNotEmpty) 'search': trimmedSearch,
      'page': page,
      'pageSize': pageSize,
    };
  }

  @override
  List<Object?> get props => [search, page, pageSize];
}
