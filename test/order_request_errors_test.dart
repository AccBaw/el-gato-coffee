import 'package:flutter_test/flutter_test.dart';
import 'package:el_gato_coffee/utils/order_request_errors.dart';

void main() {
  test('Definite database rejection releases the checkout request', () {
    for (final code in ['23514', '23505', '22023', 'P0001']) {
      expect(isRejectedOrderCode(code), isTrue);
    }
  });
  test('Unknown outcomes retain duplicate-order protection', () {
    for (final code in <String?>[null, '08006', 'PGRST000', '57014']) {
      expect(isRejectedOrderCode(code), isFalse);
    }
  });
}
