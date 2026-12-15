import 'package:equatable/equatable.dart';

/// Item of `GET /api/v1/medical-centers/specialties`.
/// The first item returned by the backend is "الكل" with [isAll] = true.
class MedicalCenterSpecialtyModel extends Equatable {
  final String id;
  final String name;
  final String nameEn;
  final String? iconUrl;
  final bool isAll;

  const MedicalCenterSpecialtyModel({
    required this.id,
    required this.name,
    this.nameEn = '',
    this.iconUrl,
    this.isAll = false,
  });

  factory MedicalCenterSpecialtyModel.fromJson(Map<String, dynamic> json) {
    return MedicalCenterSpecialtyModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      iconUrl: json['iconUrl'] as String?,
      isAll: json['isAll'] as bool? ?? false,
    );
  }

  String localizedName(String languageCode) {
    if (languageCode == 'en' && nameEn.isNotEmpty) return nameEn;
    return name.isNotEmpty ? name : nameEn;
  }

  @override
  List<Object?> get props => [id, name, nameEn, iconUrl, isAll];
}

class MedicalCenterSpecialtiesResponseModel extends Equatable {
  final List<MedicalCenterSpecialtyModel> data;

  const MedicalCenterSpecialtiesResponseModel({required this.data});

  factory MedicalCenterSpecialtiesResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return MedicalCenterSpecialtiesResponseModel(
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (e) => MedicalCenterSpecialtyModel.fromJson(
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
