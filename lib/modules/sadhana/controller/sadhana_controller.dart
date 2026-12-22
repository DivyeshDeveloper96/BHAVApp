import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/api_service.dart';
import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:bhavapp/helper/base_controller.dart';
import 'package:bhavapp/modules/sadhana/model/sadhana_models.dart';
import 'package:bhavapp/utils/design_preview.dart';
import 'package:bhavapp/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Sadhana Report home: current week, draft and previous reports.
class SadhanaController extends BaseController {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  final Rxn<SadhanaOverview> overview = Rxn<SadhanaOverview>();
  final RxnString errorText = RxnString();

  /// Replaceable clock, so tests do not depend on today's date.
  DateTime Function() now = DateTime.now;

  @override
  void onReady() {
    super.onReady();
    load();
  }

  void openDrawer() => scaffoldKey.currentState?.openDrawer();

  void openProfile() => Get.offAllNamed(PageIdentifier.profile.path);

  Future<void> load() async {
    errorText.value = null;

    if (DesignPreview.canBypass(ApiInput.getSadhanaReports)) {
      overview.value = SadhanaSampleData.build(now());
      return;
    }

    final res = await execute(
      ApiInput.getSadhanaReports,
      () => ApiService.instance.getSadhanaReports(),
    );
    if (res?.isSuccess == true) {
      try {
        overview.value = _parse(res!.data);
      } catch (_) {
        errorText.value = 'We could not read your reports. Please try again.';
      }
    } else {
      errorText.value =
          res?.message.isNotEmpty == true
              ? res!.message
              : 'We could not load your reports. Please try again.';
    }
  }

  /// TODO(api): adapt once the response shape is known. Today it accepts a
  /// list of reports, or an object with a `reports` list.
  SadhanaOverview _parse(dynamic data) {
    final list =
        data is List
            ? data
            : (data is Map ? (data['reports'] as List? ?? const []) : const []);
    final reports = [
      for (final e in list)
        SadhanaReport.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
    return SadhanaOverview.fromReports(reports, now());
  }

  // The report form screens come next.
  void newReport() => _formSoon();
  void resumeDraft() => _formSoon();
  void openReport(SadhanaReport report) => _formSoon();

  void _formSoon() => AppToast.show(
    'Coming soon',
    message: 'The weekly report form is the next screen.',
  );
}
