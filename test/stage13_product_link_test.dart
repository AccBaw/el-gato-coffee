import 'package:flutter_test/flutter_test.dart';
import 'package:el_gato_coffee/utils/product_link.dart';
import 'package:el_gato_coffee/services/product_link_controller.dart';

void main() {
  test('native product links accept coffee and mystery box IDs', () {
    expect(parseProductLink(Uri.parse('narxoz://store/product/3')), 3);
    expect(parseProductLink(Uri.parse('narxoz://store/product/10001')), 10001);
  });
  test('invalid links and authentication callbacks are ignored', () {
    for (final value in [
      'narxoz://store/product/0',
      'narxoz://store/product/-1',
      'narxoz://store/product/abc',
      'narxoz://store/product/3/extra',
      'narxoz://store/product/3?code=example',
      'https://store/product/3',
      'com.example.elgatocoffee://auth/reset',
    ]) {
      expect(parseProductLink(Uri.parse(value)), isNull);
    }
  });
  test('web product query validates IDs', () {
    expect(parseProductId('3'), 3);
    expect(parseProductId(null), isNull);
    expect(parseProductId('1.5'), isNull);
    expect(parseProductId('999999999999999999999'), isNull);
  });
  test('pending links are retained until the correct ID is consumed', () {
    final controller = ProductLinkController();
    controller.accept(Uri.parse('narxoz://store/product/3'));
    controller.accept(Uri.parse('com.example.elgatocoffee://auth/reset'));
    expect(controller.pendingId, 3);
    controller.consume(5);
    expect(controller.pendingId, 3);
    controller.consume(3);
    expect(controller.pendingId, isNull);
    controller.dispose();
  });
}
