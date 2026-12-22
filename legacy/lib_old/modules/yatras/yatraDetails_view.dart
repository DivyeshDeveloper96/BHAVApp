import 'package:bhavapp/modules/yatras/yatraDeatils_controller.dart';
import 'package:bhavapp/widgets/customImageLoader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';

import '../../shared/AppConstants.dart';
import '../../routes/page_identifier.dart';
import '../../widgets/AppBottomSheet.dart';
import '../../widgets/child_scaffold.dart';
import '../login/login_view.dart';

class YatraDetailsView extends StatefulWidget {
  const YatraDetailsView({super.key});

  @override
  State<YatraDetailsView> createState() => _YatraDetailsViewState();
}

class _YatraDetailsViewState extends State<YatraDetailsView> {
  final YatraDetailsController controller = Get.put(YatraDetailsController());

  @override
  void initState() {
    super.initState();
    controller.yatraId.value = Get.arguments.toString();
    controller.init();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffoldChild(
      title: "Yatra Details",
      body: Obx(
        () => controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : InAppWebView(
                initialUrlRequest: URLRequest(
                  url: WebUri('https://yatra.vaisnavaswami.com/'),
                ),
              ),
      ),
      actions: const [],
    );
  }
}
