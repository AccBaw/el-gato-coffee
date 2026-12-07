import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:el_gato_coffee/widgets/checkout/contact_fields.dart';
import 'package:el_gato_coffee/widgets/catalogue/roast_filter.dart';

void main() {
  testWidgets('Contact form fits small screens and has matching placeholders', (
    tester,
  ) async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
      name.dispose();
      phone.dispose();
      address.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ContactFields(name: name, phone: phone, address: address),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(TextFormField), findsNWidgets(3));
    await tester.tap(find.byType(TextFormField).at(1));
    await tester.pumpAndSettle();
    expect(find.text('+7 700 000 0000'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Five filters wrap safely on small screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var selected = 'All';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoastFilter(
            selectedRoast: 'All',
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other'));
    expect(selected, 'Other');
    expect(tester.takeException(), isNull);
  });
}
