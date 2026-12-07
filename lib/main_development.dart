import 'package:app_health/development_firebase_options.dart';
import 'package:app_health/flavor_config/environment/development_flavor_config.dart';
import 'package:app_health/main_common.dart';

void main() async {
  mainCommon(
    DevelopmentFlavorConfig(),
    firebaseOptions: DefaultFirebaseOptions.currentPlatform,
  );
}
