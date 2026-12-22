import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'Network Manager/ApiManager.dart';
import 'Network Manager/ApiRequest.dart';
import 'Network Manager/ApiTaskCode.dart';
import 'Network Manager/BaseResponse.dart';
import 'Network Manager/NetworkUtilis.dart';

class BaseController extends GetxController {
  final ApiManager _networkManager = ApiManager();
  CancelToken? _cancelToken;

  @override
  void onClose() {
    _cancelToken?.cancel('Controller disposed');
    super.onClose();
  }

  Future<ApiResponse<T>?> makeRequest<T>({
    required ApiRequest request,
    required ApiTaskCode taskcode,
  }) async {
    final connectivity = Get.find<ConnectivityService>();
    if (!connectivity.isConnected.value) {
      onNoInternetConnection(taskcode);
      return null;
    }

    _cancelToken = _networkManager.createCancelToken();
    onPreExecute(taskcode);

    final response = await _networkManager.makeRequest<T>(
      request: request,
      taskcode: taskcode,
      cancelToken: _cancelToken,
    );

    if (response?.isSuccess ?? false) {
      onSuccess(taskcode);
    } else {
      onFailure(taskcode);
    }
    return response;
  }

  Future<ApiResponse<T>?> makeUploadRequest<T>({
    required ApiRequest request,
    required ApiTaskCode taskcode,
    required File file,
    required String fileKey,
  }) async {
    final connectivity = Get.find<ConnectivityService>();
    if (!connectivity.isConnected.value) {
      onNoInternetConnection(taskcode);
      return null;
    }

    _cancelToken = _networkManager.createCancelToken();
    onPreExecute(taskcode);

    final response = await _networkManager.uploadRequest<T>(
      request: request,
      taskcode: taskcode,
      file: file,
      filedKey: fileKey,
      cancelToken: _cancelToken,
    );

    if (response?.isSuccess ?? false) {
      onSuccess(taskcode);
    } else {
      onFailure(taskcode);
    }
    return response;
  }

  void onNoInternetConnection(ApiTaskCode taskCode) {}
  void onPreExecute(ApiTaskCode taskCode) {}
  void onSuccess(ApiTaskCode taskCode) {}
  void onFailure(ApiTaskCode taskCode) {}
}
