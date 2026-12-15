import 'package:equatable/equatable.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_model.dart';

/// `GET /api/v1/medical-centers/filter` response.
class MedicalCentersResponseModel extends Equatable {
  final List<MedicalCenterModel> items;
  final int page;
  final int pageSize;
  final int totalCount;

  const MedicalCentersResponseModel({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
  });

  factory MedicalCentersResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    return MedicalCentersResponseModel(
      items:
          (data['items'] as List<dynamic>?)
              ?.map(
                (e) => MedicalCenterModel.fromJson(e as Map<String, dynamic>),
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

class MedicalCenterFavoriteResponseModel extends Equatable {
  final String medicalCenterId;
  final bool isFavorite;

  const MedicalCenterFavoriteResponseModel({
    required this.medicalCenterId,
    required this.isFavorite,
  });

  factory MedicalCenterFavoriteResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    return MedicalCenterFavoriteResponseModel(
      medicalCenterId: data['medicalCenterId'] as String? ?? '',
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [medicalCenterId, isFavorite];
}
