import 'package:get/get.dart';
import '../controllers/project_chat_controller.dart';

class ProjectChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProjectChatController>(() => ProjectChatController());
  }
}
