import 'package:bhavapp/modules/sadhana/controller/sadhana_controller.dart';
import 'package:bhavapp/modules/sadhana/controller/sadhana_entry_controller.dart';
import 'package:get/get.dart';

class SadhanaBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SadhanaController());
}

/// Weekly report wizard. One controller serves every step.
class SadhanaEntryBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SadhanaEntryController());
}
