import 'package:app_health/features/doctor_details/data/models/doctor_profile_response_model.dart';
import 'package:app_health/features/doctor_details/presentation/bloc/doctor_details_state.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/emergency_doctor_profile_view.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'doctor_details_widget_test.dart' show wrapWithMaterial;

const doctor = DoctorProfileModel(
  id: 'doc-1',
  specialtyId: 'spec-1',
  name: 'د. عمر أحمد',
  specializationTitle: 'استشاري الباطنة',
  ratingAverage: 4.9,
  totalReviews: 126,
  clinicName: '',
  clinicAddress: '',
  aboutText: 'نبذة',
  qualifications: ['دكتوراه أمراض الباطنة'],
);

Widget view({required bool available, VoidCallback? onStartCall}) =>
    wrapWithMaterial(
      EmergencyDoctorProfileView(
        state: const DoctorDetailsLoadedState(
          doctor: doctor,
          isFavorite: false,
        ),
        emergencyDoctor: EmergencyDoctorModel(
          id: 'doc-1',
          name: doctor.name,
          isAvailableNow: available,
        ),
        onBackTap: () {},
        onFavoriteTap: () {},
        onTabChanged: (_) {},
        onStartCall: onStartCall ?? () {},
      ),
    );

void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(750, 1624);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('available doctor can be video called', (tester) async {
    usePhoneScreen(tester);
    int calls = 0;
    await tester.pumpWidget(view(available: true, onStartCall: () => calls++));
    await tester.pumpAndSettle();

    expect(find.text(doctor.name), findsOneWidget);
    expect(find.text(LocalizationKeys.availableNow), findsOneWidget);
    expect(find.text('دكتوراه أمراض الباطنة'), findsOneWidget);

    await tester.tap(find.byType(ElevatedButton));
    expect(calls, 1);
  });

  testWidgets('unavailable doctor cannot be called', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(view(available: false));
    await tester.pumpAndSettle();

    expect(find.text(LocalizationKeys.availableNow), findsNothing);
    expect(find.text(LocalizationKeys.notAvailableNow), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
  });
}
