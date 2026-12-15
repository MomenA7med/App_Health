import 'package:equatable/equatable.dart';

/// Card of a medical center (list item and profile header).
class MedicalCenterModel extends Equatable {
  final String id;
  final String name;
  final String? coverUrl;
  final String? logoUrl;
  final double ratingAverage;
  final int totalReviews;
  final String address;
  final String governorateName;
  final String areaName;
  final double distanceKm;
  final String distanceLabel;
  final bool acceptsInsurance;
  final String insuranceLabel;
  final bool isOpenNow;
  final String openStatusLabel;
  final int specialtiesCount;
  final String specialtiesCountLabel;
  final bool isFavorite;

  const MedicalCenterModel({
    required this.id,
    required this.name,
    this.coverUrl,
    this.logoUrl,
    this.ratingAverage = 0,
    this.totalReviews = 0,
    this.address = '',
    this.governorateName = '',
    this.areaName = '',
    this.distanceKm = 0,
    this.distanceLabel = '',
    this.acceptsInsurance = false,
    this.insuranceLabel = '',
    this.isOpenNow = false,
    this.openStatusLabel = '',
    this.specialtiesCount = 0,
    this.specialtiesCountLabel = '',
    this.isFavorite = false,
  });

  factory MedicalCenterModel.fromJson(Map<String, dynamic> json) {
    return MedicalCenterModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      coverUrl: json['coverUrl'] as String?,
      logoUrl: json['logoUrl'] as String?,
      ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      address: json['address'] as String? ?? '',
      governorateName: json['governorateName'] as String? ?? '',
      areaName: json['areaName'] as String? ?? '',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      distanceLabel: json['distanceLabel'] as String? ?? '',
      acceptsInsurance: json['acceptsInsurance'] as bool? ?? false,
      insuranceLabel: json['insuranceLabel'] as String? ?? '',
      isOpenNow: json['isOpenNow'] as bool? ?? false,
      openStatusLabel: json['openStatusLabel'] as String? ?? '',
      specialtiesCount: (json['specialtiesCount'] as num?)?.toInt() ?? 0,
      specialtiesCountLabel: json['specialtiesCountLabel'] as String? ?? '',
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  MedicalCenterModel copyWith({bool? isFavorite}) {
    return MedicalCenterModel(
      id: id,
      name: name,
      coverUrl: coverUrl,
      logoUrl: logoUrl,
      ratingAverage: ratingAverage,
      totalReviews: totalReviews,
      address: address,
      governorateName: governorateName,
      areaName: areaName,
      distanceKm: distanceKm,
      distanceLabel: distanceLabel,
      acceptsInsurance: acceptsInsurance,
      insuranceLabel: insuranceLabel,
      isOpenNow: isOpenNow,
      openStatusLabel: openStatusLabel,
      specialtiesCount: specialtiesCount,
      specialtiesCountLabel: specialtiesCountLabel,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// "area، governorate" shown in the profile header.
  String get locationLine => [
    if (areaName.isNotEmpty) areaName,
    if (governorateName.isNotEmpty) governorateName,
  ].join('، ');

  @override
  List<Object?> get props => [
    id,
    name,
    coverUrl,
    logoUrl,
    ratingAverage,
    totalReviews,
    address,
    governorateName,
    areaName,
    distanceKm,
    distanceLabel,
    acceptsInsurance,
    insuranceLabel,
    isOpenNow,
    openStatusLabel,
    specialtiesCount,
    specialtiesCountLabel,
    isFavorite,
  ];
}
