import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping_cart/main.dart';
import 'package:shopping_cart/cart.dart';

void main() {
  test('removing absent product preserves an empty cart', () {
    expect(
      const Cart.empty().apply(const CartAction.remove(Product.pen)).quantities,
      isEmpty,
    );
  });
  for (final m in Method.values) {
    testWidgets('${m.name} uses the shared cart contract', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Lab()));
      Future<void> open() async {
        await tester.tap(find.text(m.name));
        await tester.pumpAndSettle();
        expect(find.text('Total ₹0.00'), findsOneWidget);
      }

      await open();
      await tester.tap(find.byTooltip('Add notebook'));
      await tester.tap(find.byTooltip('Add notebook'));
      await tester.tap(find.byTooltip('Add pen'));
      await tester.pumpAndSettle();
      expect(find.text('Total ₹28.75'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove notebook'));
      await tester.pumpAndSettle();
      expect(find.text('Total ₹16.25'), findsOneWidget);
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Total ₹0.00'), findsOneWidget);
      await tester.tap(find.byTooltip('Add pen'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await open();
    });
  }
}
