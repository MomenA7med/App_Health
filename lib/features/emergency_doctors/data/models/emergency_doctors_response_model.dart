import 'package:app_health/features/core/data/models/meta/meta_api_model.dart';

class EmergencyDoctorsResponseModel {
  final bool success;
  final String code;
  final String message;
  final List<EmergencyDoctorModel> items;
  final List<EmergencyDoctorModel> suggestions;
  final MetaApiModel metaApiModel;

  EmergencyDoctorsResponseModel({
    required this.success,
    required this.code,
    required this.message,
    required this.items,
    required this.suggestions,
    required this.metaApiModel,
  });

  factory EmergencyDoctorsResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    return EmergencyDoctorsResponseModel(
      success: json['success'] as bool? ?? false,
      code: json['code'] as String? ?? '',
      message: json['message'] as String? ?? '',
      items: _parseDoctors(data?['items']),
      suggestions: _parseDoctors(data?['suggestions']),
      metaApiModel: data != null
          ? MetaApiModel.fromJson(data)
          : MetaApiModel.emptyOne(),
    );
  }

  static List<EmergencyDoctorModel> _parseDoctors(dynamic list) =>
      (list as List<dynamic>?)
          ?.map(
            (item) =>
                EmergencyDoctorModel.fromJson(item as Map<String, dynamic>),
          )
          .toList() ??
      [];
}

class EmergencyDoctorModel {
  final String id;
  final String specialtyId;
  final String specialtyNameAr;
  final String specialtyNameEn;
  final String name;
  final String title;
  final String gender;
  final double ratingAverage;
  final int totalReviews;
  final bool isAvailableNow;
  final bool isGeneralPractitioner;
  final bool isFavorite;
  final String? coverUrl;
  final String? avatarUrl;
  final ConsultationChannelModel? consultationChannel;

  EmergencyDoctorModel({
    required this.id,
    this.specialtyId = '',
    this.specialtyNameAr = '',
    this.specialtyNameEn = '',
    required this.name,
    this.title = '',
    this.gender = '',
    this.ratingAverage = 0,
    this.totalReviews = 0,
    this.isAvailableNow = false,
    this.isGeneralPractitioner = false,
    this.isFavorite = false,
    this.coverUrl,
    this.avatarUrl,
    this.consultationChannel,
  });

  factory EmergencyDoctorModel.fromJson(Map<String, dynamic> json) {
    final channel = json['consultationChannel'] as Map<String, dynamic>?;
    return EmergencyDoctorModel(
      id: json['id'] as String? ?? '',
      specialtyId: json['specialtyId'] as String? ?? '',
      specialtyNameAr: json['specialtyNameAr'] as String? ?? '',
      specialtyNameEn: json['specialtyNameEn'] as String? ?? '',
      name: json['name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      isAvailableNow: json['isAvailableNow'] as bool? ?? false,
      isGeneralPractitioner: json['isGeneralPractitioner'] as bool? ?? false,
      isFavorite: json['isFavorite'] as bool? ?? false,
      coverUrl: json['coverUrl'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      consultationChannel: channel != null
          ? ConsultationChannelModel.fromJson(channel)
          : null,
    );
  }
}

class ConsultationChannelModel {
  static const String inAppVideoCode = 'in_app_video';

  final String code;
  final String callType;

  ConsultationChannelModel({required this.code, required this.callType});

  factory ConsultationChannelModel.fromJson(Map<String, dynamic> json) {
    return ConsultationChannelModel(
      code: json['code'] as String? ?? '',
      callType: json['callType'] as String? ?? '',
    );
  }

  bool get isInAppVideo => code == inAppVideoCode;
}
