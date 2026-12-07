import 'package:flutter_test/flutter_test.dart';
import 'package:el_gato_coffee/models/product.dart';
import 'package:el_gato_coffee/utils/catalogue_filter.dart';
import 'package:el_gato_coffee/utils/contact_validation.dart';
import 'package:el_gato_coffee/utils/freshness.dart';
import 'package:el_gato_coffee/utils/mystery_capacity.dart';
import 'package:el_gato_coffee/utils/order_pricing.dart';

Product sample(int id, String name, String roast) => Product(
  id: id,
  name: name,
  country: 'Test origin',
  region: 'Test region',
  roast: roast,
  roastLevel: 2,
  price: 5000,
  weight: 250,
  tastingNotes: const ['Caramel'],
  description: '',
  brewingMethods: const [],
  imageFront: '',
  imageBack: '',
  stampImage: '',
  stock: 10,
  rating: 4,
  isFeatured: false,
);

void main() {
  final box = sample(Product.mysteryId, 'Mystery Meow Box', 'Medium');
  final light = sample(1, 'Light coffee', 'Light');
  final medium = sample(2, 'Medium coffee', 'Medium');
  final dark = sample(3, 'Dark coffee', 'Dark');
  final products = [box, light, medium, dark];
  test('All includes real products once, with Mystery Box last', () {
    expect(filterCatalogue(products, 'All', ''), [light, medium, dark, box]);
  });
  test('Other includes Mystery Box, roast filters exclude it', () {
    expect(filterCatalogue(products, 'Other', ''), [box]);
    expect(filterCatalogue(products, 'Light', ''), [light]);
    expect(filterCatalogue(products, 'Medium', ''), [medium]);
    expect(filterCatalogue(products, 'Dark', ''), [dark]);
  });
  test('Search and category work together', () {
    expect(filterCatalogue(products, 'All', '  MEOW '), [box]);
    expect(filterCatalogue(products, 'Dark', 'meow'), isEmpty);
    expect(filterCatalogue(products, 'Light', 'caramel'), [light]);
  });
  test('Coming Soon appears only under selected categories without search', () {
    expect(showComingSoon('All', ''), isFalse);
    for (final category in ['Light', 'Medium', 'Dark', 'Other']) {
      expect(showComingSoon(category, ''), isTrue);
      expect(showComingSoon(category, 'coffee'), isFalse);
    }
  });
  test('Checkout uses pre-discount free delivery threshold and rounding', () {
    expect(deliveryFeeFor(14999), 1500);
    expect(deliveryFeeFor(15000), 0);
    expect(deliveryFeeFor(0), 0);
    expect(discountFor(18890, 'passport5'), 945);
    expect(checkoutTotal(18890, 'passport5'), 17945);
    expect(charityFor(17945), 1795);
    expect(checkoutTotal(12900, 'passport5'), 13755);
    expect(checkoutTotal(12900, 'passport_drip'), 14400);
  });
  test('Contact validation uses shared checkout and refill rules', () {
    expect(validateCustomerName('A'), isNotNull);
    expect(validateCustomerName('Test Customer'), isNull);
    expect(validatePhone('+7 700 000 0000'), isNull);
    expect(validatePhone('123'), isNotNull);
    expect(validateAddress('abc'), isNotNull);
    expect(validateAddress('Test street 1'), isNull);
  });
  test('Freshness boundaries and unknown dates', () {
    expect(freshnessStage(null), isNull);
    expect(freshnessStage(-1), isNull);
    expect(freshnessStage(0), FreshnessStage.resting);
    expect(freshnessStage(6), FreshnessStage.resting);
    expect(freshnessStage(7), FreshnessStage.peak);
    expect(freshnessStage(30), FreshnessStage.peak);
    expect(freshnessStage(31), FreshnessStage.fresh);
    expect(freshnessStage(60), FreshnessStage.fresh);
    expect(freshnessStage(61), FreshnessStage.pastPeak);
    expect(roastAgeDays(DateTime(2026, 12, 8), DateTime(2026, 12, 7)), isNull);
    expect(roastAgeDays(DateTime(2026, 12, 1), DateTime(2026, 12, 7)), 6);
  });
  test('Mystery Box requires three distinct origins per box', () {
    expect(canFillMysteryBoxes([100, 100, 0], 1), isFalse);
    expect(canFillMysteryBoxes([2, 2, 2], 2), isTrue);
    expect(canFillMysteryBoxes([3, 1, 1], 2), isFalse);
    expect(canFillMysteryBoxes([10, 10, 10], 11), isFalse);
  });
}
