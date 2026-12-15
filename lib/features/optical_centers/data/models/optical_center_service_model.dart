import 'package:equatable/equatable.dart';

/// Item of `GET /api/v1/optical-centers/services`.
class OpticalCenterServiceModel extends Equatable {
  final String id;
  final String name;
  final String nameEn;
  final String? iconUrl;

  const OpticalCenterServiceModel({
    required this.id,
    required this.name,
    this.nameEn = '',
    this.iconUrl,
  });

  factory OpticalCenterServiceModel.fromJson(Map<String, dynamic> json) {
    return OpticalCenterServiceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      iconUrl: json['iconUrl'] as String?,
    );
  }

  String localizedName(String languageCode) {
    if (languageCode == 'en' && nameEn.isNotEmpty) return nameEn;
    return name.isNotEmpty ? name : nameEn;
  }

  @override
  List<Object?> get props => [id, name, nameEn, iconUrl];
}

class OpticalCenterServicesResponseModel extends Equatable {
  final List<OpticalCenterServiceModel> data;

  const OpticalCenterServicesResponseModel({required this.data});

  factory OpticalCenterServicesResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return OpticalCenterServicesResponseModel(
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (e) => OpticalCenterServiceModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [data];
}
