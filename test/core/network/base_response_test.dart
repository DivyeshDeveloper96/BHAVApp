import 'package:bhavapp/core/network/base_response.dart';
import 'package:bhavapp/core/network/network_logger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BaseResponse envelope', () {
    test('accepts success/message/data style', () {
      final r = BaseResponse<Map<String, dynamic>>.fromJson({
        'success': true,
        'message': 'ok',
        'data': {'a': 1},
      }, (d) => Map<String, dynamic>.from(d as Map));
      expect(r.isSuccess, isTrue);
      expect(r.data, {'a': 1});
    });

    test('accepts ResponseStatus/ResponseMessage/Data style', () {
      final r = BaseResponse<Map<String, dynamic>>.fromJson({
        'ResponseStatus': 'Success',
        'ResponseMessage': 'ok',
        'Data': {'a': 1},
      }, (d) => Map<String, dynamic>.from(d as Map));
      expect(r.isSuccess, isTrue);
      expect(r.data, {'a': 1});
    });

    test('failure carries the server message', () {
      final r = BaseResponse<dynamic>.fromJson({
        'ResponseStatus': 'Fail',
        'ResponseMessage': 'Invalid OTP',
      }, null);
      expect(r.isSuccess, isFalse);
      expect(r.message, 'Invalid OTP');
    });

    test('failure without message gets a default', () {
      final r = BaseResponse<dynamic>.fromJson({'success': false}, null);
      expect(r.isSuccess, isFalse);
      expect(r.message, isNotEmpty);
    });
  });

  group('NetworkLogger.redact', () {
    test('masks tokens, otp and phone at any depth', () {
      final out =
          NetworkLogger.redact({
                'Authorization': 'Bearer abc',
                'phone': '+911234567890',
                'nested': {'otp': '123456', 'keep': 'x'},
                'list': [
                  {'refresh_token': 'r'},
                ],
              })
              as Map;
      expect(out['Authorization'], '***');
      expect(out['phone'], '***');
      expect((out['nested'] as Map)['otp'], '***');
      expect((out['nested'] as Map)['keep'], 'x');
      expect(((out['list'] as List).first as Map)['refresh_token'], '***');
    });
  });
}
