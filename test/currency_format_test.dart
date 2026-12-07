import 'package:flutter_test/flutter_test.dart';
import 'package:el_gato_coffee/utils/currency_format.dart';

void main() {
  test('Whole tenge use spaces for thousands', () {
    expect(formatKzt(12900), '12 900 ₸');
    expect(formatKzt(1290.4), '1 290 ₸');
    expect(formatKzt(0), '0 ₸');
  });
  test('Amounts round consistently, including discounts', () {
    expect(formatKzt(1225.5), '1 226 ₸');
    expect(formatKzt(-945), '-945 ₸');
    expect(formatKzt(1000000), '1 000 000 ₸');
  });
}
