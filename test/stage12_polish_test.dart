import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:el_gato_coffee/providers/favorites_provider.dart';
import 'package:el_gato_coffee/widgets/catalogue/catalogue_products.dart';
import 'package:el_gato_coffee/widgets/catalogue/product_photo.dart';

void main() {
  test('Clear favorites only affects the active account', () async {
    SharedPreferences.setMockInitialValues({
      'el_gato_favorites_a': ['1', '2'],
      'el_gato_favorites_b': ['3'],
    });
    final prefs = await SharedPreferences.getInstance();
    final favorites = FavoritesProvider(prefs, userId: 'a');
    await favorites.loadFavorites();
    expect(favorites.count, 2);
    await favorites.clearFavorites();
    expect(favorites.count, 0);
    expect(prefs.getStringList('el_gato_favorites_a'), isEmpty);
    expect(prefs.getStringList('el_gato_favorites_b'), ['3']);
    favorites.dispose();
  });
  testWidgets('Coming soon card shows only the requested wording', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              height: 350,
              child: ComingSoonCard(category: 'Light'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coming soon'), findsNWidgets(2));
    expect(find.text('Light Roast Box'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Enlarged gallery switches to back photo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showProductGallery(context, const [
                'assets/images/perks/mystery_box.png',
                'assets/images/perks/passport_cover.png',
              ], 'Coffee'),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 · Front packaging'), findsOneWidget);
    await tester.drag(
      find.byType(InteractiveViewer).first,
      const Offset(-200, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 / 2 · Coffee origin card'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous image'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 · Front packaging'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
