import 'package:get/get.dart';
import '../controllers/auth_controllers.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(() => SplashController());
    Get.lazyPut<OnboardingController>(() => OnboardingController());
    Get.lazyPut<ChooseAccountTypeController>(() => ChooseAccountTypeController());
    Get.lazyPut<LoginController>(() => LoginController());
    Get.lazyPut<RegisterController>(() => RegisterController());
    Get.lazyPut<PasswordRecoveryController>(() => PasswordRecoveryController());
  }
}
