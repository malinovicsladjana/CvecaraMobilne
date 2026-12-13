// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cvecara/main.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/data/home_data.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpApp(WidgetTester tester) {
  return tester.pumpWidget(
    ChangeNotifierProvider(create: (_) => AuthData(), child: const MyApp()),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CartData.clear();
  });

  testWidgets('prikazuje početni brendirani ekran', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    expect(find.byType(Image), findsNWidgets(7));
    expect(find.text('Dobrodošli u Bloom'), findsOneWidget);
    expect(find.text('Kategorije'), findsOneWidget);
    expect(find.text('Bidermajeri'), findsOneWidget);
    expect(find.text('Cvetni aranžmani'), findsOneWidget);
    expect(find.text('Poklon aranžmani'), findsOneWidget);
    expect(find.text('Saksijsko cveće'), findsOneWidget);
    expect(find.text('Baloni'), findsOneWidget);
    expect(find.text('Najprodavaniji proizvodi'), findsOneWidget);
    expect(find.text('Pastelni buket'), findsOneWidget);
  });

  testWidgets('otvara katalog i filtrira proizvode', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();

    expect(find.text('Katalog proizvoda'), findsOneWidget);
    expect(find.text('Pastelni buket'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'lila');
    await tester.pump();

    expect(find.text('Lila buket'), findsOneWidget);
    expect(find.text('Pastelni buket'), findsNothing);
  });

  testWidgets('otvara detalje proizvoda i dodaje ga u korpu', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    final auth = tester.element(find.byType(MyApp)).read<AuthData>();
    await auth.login(email: 'kupac@bloom.rs', password: 'Kupac123');
    await tester.pump();

    await tester.ensureVisible(find.text('Pastelni buket'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pastelni buket'));
    await tester.pumpAndSettle();

    expect(find.text('Detalji proizvoda'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Dodaj u korpu'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Povećaj količinu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Povećaj količinu'));
    await tester.pump();
    await tester.tap(find.text('Dodaj u korpu'));
    await tester.pump();

    expect(find.text('2 proizvoda dodato u korpu.'), findsOneWidget);
  });

  testWidgets('prikazuje korpu, menja količinu i otvara dostavu', (
    WidgetTester tester,
  ) async {
    CartData.add(HomeData.catalog.first, 2);
    await _pumpApp(tester);
    final auth = tester.element(find.byType(MyApp)).read<AuthData>();
    await auth.login(email: 'kupac@bloom.rs', password: 'Kupac123');
    await tester.pump();

    await tester.tap(find.byTooltip('Korpa').first);
    await tester.pumpAndSettle();

    expect(find.text('Korpa'), findsOneWidget);
    expect(find.text('Pastelni buket'), findsOneWidget);
    expect(find.text('7000 RSD'), findsOneWidget);

    await tester.tap(find.byTooltip('Povećaj količinu'));
    await tester.pump();
    expect(find.text('10500 RSD'), findsOneWidget);

    await tester.tap(find.text('Nastavi do dostave'));
    await tester.pumpAndSettle();

    expect(find.text('Podaci o dostavi'), findsOneWidget);
    expect(find.text('Pregled narudžbine'), findsOneWidget);
  });

  testWidgets('registracija se prikazuje kao prijavljen kupac', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    final auth = tester.element(find.byType(MyApp)).read<AuthData>();

    final error = auth.register(
      name: 'Nova Kupac',
      email: 'novi@bloom.rs',
      password: 'Bloom123',
    );

    expect(error, isNull);
    expect(auth.isCustomer, isTrue);
  });
}
