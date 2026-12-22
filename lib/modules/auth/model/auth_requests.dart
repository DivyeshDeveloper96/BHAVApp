import 'package:bhavapp/core/network/api_paths.dart';
import 'package:bhavapp/core/network/api_request.dart';

class SendOtpRequest extends BaseRequestModel {
  final String phone;
  const SendOtpRequest({required this.phone});

  @override
  Map<String, dynamic> toMap() => {RequestFields.phone: phone};
}

class VerifyOtpRequest extends BaseRequestModel {
  final String phone;
  final String otp;
  const VerifyOtpRequest({required this.phone, required this.otp});

  @override
  Map<String, dynamic> toMap() => {
    RequestFields.phone: phone,
    RequestFields.otp: otp,
  };
}
