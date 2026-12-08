import 'package:demo_app/main.dart';
// Keeps compatibility across both Flutter stable and 3.47+ pre-release channels.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Playground renders all 5 tabs and toggles theme', (tester) async {
    await tester.pumpWidget(const FlutterNotesPlaygroundApp());

    expect(find.text('Layout & Constraints (09–11)'), findsOneWidget);
    expect(find.text('Layout'), findsOneWidget);
    expect(find.text('Forms'), findsOneWidget);
    expect(find.text('Motion'), findsOneWidget);
    expect(find.text('State'), findsOneWidget);
    expect(find.text('AI Chat'), findsOneWidget);

    await tester.tap(find.byKey(const Key('theme_toggle_btn')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode), findsOneWidget);
  });

  testWidgets('Forms tab validates email & password and submits cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(const FlutterNotesPlaygroundApp());

    await tester.tap(find.text('Forms'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('form_submit_btn')));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('form_email_field')),
      'javid@dev.io',
    );
    await tester.enterText(
      find.byKey(const Key('form_password_field')),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('form_submit_btn')));
    await tester.pump();

    expect(find.text('Form validated for javid@dev.io'), findsWidgets);
  });

  testWidgets('State tab updates cart badge count and clears cart', (
    tester,
  ) async {
    await tester.pumpWidget(const FlutterNotesPlaygroundApp());

    await tester.tap(find.text('State'));
    await tester.pumpAndSettle();

    expect(find.text('Cart (0) — \$0'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add_course_0')));
    await tester.pump();
    expect(find.text('Cart (1) — \$19'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cart_clear_btn')));
    await tester.pump();
    expect(find.text('Cart (0) — \$0'), findsOneWidget);
  });

  testWidgets('AI Chat tab streams response and shows HITL approval button', (
    tester,
  ) async {
    await tester.pumpWidget(const FlutterNotesPlaygroundApp());

    await tester.tap(find.text('AI Chat'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ai_send_btn')));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.textContaining('Parsed your request'), findsOneWidget);
    expect(find.textContaining('Approve: Airport Ride (\$24)'), findsOneWidget);
  });
}
