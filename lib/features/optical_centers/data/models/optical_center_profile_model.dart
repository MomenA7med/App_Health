import 'package:equatable/equatable.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_model.dart';

class OpticalCenterProfileServiceModel extends Equatable {
  final String id;
  final String name;
  final String? iconUrl;

  const OpticalCenterProfileServiceModel({
    required this.id,
    required this.name,
    this.iconUrl,
  });

  factory OpticalCenterProfileServiceModel.fromJson(Map<String, dynamic> json) {
    return OpticalCenterProfileServiceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      iconUrl: json['iconUrl'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, iconUrl];
}

class OpticalCenterWorkingDayModel extends Equatable {
  final String dayLabel;
  final String timeLabel;
  final bool isClosed;

  const OpticalCenterWorkingDayModel({
    required this.dayLabel,
    required this.timeLabel,
    required this.isClosed,
  });

  factory OpticalCenterWorkingDayModel.fromJson(Map<String, dynamic> json) {
    return OpticalCenterWorkingDayModel(
      dayLabel: json['dayLabel'] as String? ?? '',
      timeLabel: json['timeLabel'] as String? ?? '',
      isClosed: json['isClosed'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [dayLabel, timeLabel, isClosed];
}

class OpticalCenterInsuranceModel extends Equatable {
  final String id;
  final String name;
  final String? logoUrl;

  const OpticalCenterInsuranceModel({
    required this.id,
    required this.name,
    this.logoUrl,
  });

  factory OpticalCenterInsuranceModel.fromJson(Map<String, dynamic> json) {
    return OpticalCenterInsuranceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, logoUrl];
}

/// `GET /api/v1/optical-centers/{id}` data.
class OpticalCenterProfileModel extends Equatable {
  final OpticalCenterModel header;
  final List<OpticalCenterProfileServiceModel> services;
  final String aboutText;
  final List<OpticalCenterWorkingDayModel> workingHours;
  final String workingHoursNote;
  final List<String> facilitiesAndServices;
  final List<OpticalCenterInsuranceModel> insuranceCompanies;

  const OpticalCenterProfileModel({
    required this.header,
    this.services = const [],
    this.aboutText = '',
    this.workingHours = const [],
    this.workingHoursNote = '',
    this.facilitiesAndServices = const [],
    this.insuranceCompanies = const [],
  });

  factory OpticalCenterProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    final about = data['about'] as Map<String, dynamic>? ?? const {};
    final insurance = data['insurance'] as Map<String, dynamic>? ?? const {};

    List<T> list<T>(dynamic raw, T Function(Map<String, dynamic>) map) =>
        (raw as List<dynamic>?)
            ?.map((e) => map(e as Map<String, dynamic>))
            .toList() ??
        <T>[];

    return OpticalCenterProfileModel(
      header: OpticalCenterModel.fromJson(
        data['header'] as Map<String, dynamic>? ?? const {},
      ),
      services: list(
        data['services'],
        OpticalCenterProfileServiceModel.fromJson,
      ),
      aboutText: about['aboutText'] as String? ?? '',
      workingHours: list(
        about['workingHoursSchedule'],
        OpticalCenterWorkingDayModel.fromJson,
      ),
      workingHoursNote: about['scheduleNote'] as String? ?? '',
      facilitiesAndServices:
          (about['facilitiesAndServices'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      insuranceCompanies: list(
        insurance['companies'],
        OpticalCenterInsuranceModel.fromJson,
      ),
    );
  }

  @override
  List<Object?> get props => [
    header,
    services,
    aboutText,
    workingHours,
    workingHoursNote,
    facilitiesAndServices,
    insuranceCompanies,
  ];
}
