import 'package:equatable/equatable.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_model.dart';

/// `GET /api/v1/optical-centers/filter` response.
class OpticalCentersResponseModel extends Equatable {
  final List<OpticalCenterModel> items;
  final int page;
  final int pageSize;
  final int totalCount;

  const OpticalCentersResponseModel({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
  });

  factory OpticalCentersResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    return OpticalCentersResponseModel(
      items:
          (data['items'] as List<dynamic>?)
              ?.map(
                (e) => OpticalCenterModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      page: (data['page'] as num?)?.toInt() ?? 1,
      pageSize: (data['pageSize'] as num?)?.toInt() ?? 10,
      totalCount: (data['totalCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [items, page, pageSize, totalCount];
}

class OpticalCenterFavoriteResponseModel extends Equatable {
  final String opticalCenterId;
  final bool isFavorite;

  const OpticalCenterFavoriteResponseModel({
    required this.opticalCenterId,
    required this.isFavorite,
  });

  factory OpticalCenterFavoriteResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    return OpticalCenterFavoriteResponseModel(
      opticalCenterId: data['opticalCenterId'] as String? ?? '',
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [opticalCenterId, isFavorite];
}
