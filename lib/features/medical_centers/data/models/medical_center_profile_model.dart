import 'package:equatable/equatable.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_model.dart';

class MedicalCenterProfileSpecialtyModel extends Equatable {
  final String id;
  final String name;
  final String? iconUrl;

  const MedicalCenterProfileSpecialtyModel({
    required this.id,
    required this.name,
    this.iconUrl,
  });

  factory MedicalCenterProfileSpecialtyModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return MedicalCenterProfileSpecialtyModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      iconUrl: json['iconUrl'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, iconUrl];
}

class MedicalCenterWorkingDayModel extends Equatable {
  final String dayLabel;
  final String timeLabel;
  final bool isClosed;

  const MedicalCenterWorkingDayModel({
    required this.dayLabel,
    required this.timeLabel,
    required this.isClosed,
  });

  factory MedicalCenterWorkingDayModel.fromJson(Map<String, dynamic> json) {
    return MedicalCenterWorkingDayModel(
      dayLabel: json['dayLabel'] as String? ?? '',
      timeLabel: json['timeLabel'] as String? ?? '',
      isClosed: json['isClosed'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [dayLabel, timeLabel, isClosed];
}

class MedicalCenterInsuranceModel extends Equatable {
  final String id;
  final String name;
  final String? logoUrl;

  const MedicalCenterInsuranceModel({
    required this.id,
    required this.name,
    this.logoUrl,
  });

  factory MedicalCenterInsuranceModel.fromJson(Map<String, dynamic> json) {
    return MedicalCenterInsuranceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, logoUrl];
}

/// `GET /api/v1/medical-centers/{id}` data.
class MedicalCenterProfileModel extends Equatable {
  final MedicalCenterModel header;
  final List<MedicalCenterProfileSpecialtyModel> specialties;
  final String aboutText;
  final List<MedicalCenterWorkingDayModel> workingHours;
  final String workingHoursNote;
  final List<String> facilitiesAndServices;
  final List<MedicalCenterInsuranceModel> insuranceCompanies;

  const MedicalCenterProfileModel({
    required this.header,
    this.specialties = const [],
    this.aboutText = '',
    this.workingHours = const [],
    this.workingHoursNote = '',
    this.facilitiesAndServices = const [],
    this.insuranceCompanies = const [],
  });

  factory MedicalCenterProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    final about = data['about'] as Map<String, dynamic>? ?? const {};
    final insurance = data['insurance'] as Map<String, dynamic>? ?? const {};

    List<T> list<T>(dynamic raw, T Function(Map<String, dynamic>) map) =>
        (raw as List<dynamic>?)
            ?.map((e) => map(e as Map<String, dynamic>))
            .toList() ??
        <T>[];

    return MedicalCenterProfileModel(
      header: MedicalCenterModel.fromJson(
        data['header'] as Map<String, dynamic>? ?? const {},
      ),
      specialties: list(
        data['specialties'],
        MedicalCenterProfileSpecialtyModel.fromJson,
      ),
      aboutText: about['aboutText'] as String? ?? '',
      workingHours: list(
        about['workingHoursSchedule'],
        MedicalCenterWorkingDayModel.fromJson,
      ),
      workingHoursNote: about['workingHoursNote'] as String? ?? '',
      facilitiesAndServices:
          (about['facilitiesAndServices'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      insuranceCompanies: list(
        insurance['companies'],
        MedicalCenterInsuranceModel.fromJson,
      ),
    );
  }

  @override
  List<Object?> get props => [
    header,
    specialties,
    aboutText,
    workingHours,
    workingHoursNote,
    facilitiesAndServices,
    insuranceCompanies,
  ];
}
