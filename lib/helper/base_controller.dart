import 'package:bhavapp/core/network/api_input.dart';
import 'package:bhavapp/core/network/base_response.dart';
import 'package:get/get.dart';

/// Base class for every controller that calls the API.
///
/// Wrap a call in [execute] to get a loading flag and the standard hooks.
/// Override the hooks in a controller for screen-specific behaviour.
class BaseController extends GetxController {
  final RxBool isLoading = false.obs;

  /// Runs [call], toggles [isLoading] and fires the hooks.
  /// Returns null when the request was cancelled or failed to start.
  Future<BaseResponse<T>?> execute<T>(
    ApiInput task,
    Future<BaseResponse<T>?> Function() call,
  ) async {
    isLoading.value = true;
    onPreExecute(task);
    try {
      final response = await call();
      if (response == null) {
        onFailure(task, null);
      } else if (response.isSuccess) {
        onSuccess(task);
      } else {
        if (response.error == 'offline') onNoInternetConnection(task);
        onFailure(task, response);
      }
      return response;
    } finally {
      isLoading.value = false;
    }
  }

  void onNoInternetConnection(ApiInput task) {}
  void onPreExecute(ApiInput task) {}
  void onSuccess(ApiInput task) {}
  void onFailure(ApiInput task, BaseResponse<dynamic>? response) {}
}
