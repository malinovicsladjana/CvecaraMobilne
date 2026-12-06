// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cvecara/main.dart';

void main() {
  testWidgets('prikazuje početni brendirani ekran', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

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
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();

    expect(find.text('Katalog proizvoda'), findsOneWidget);
    expect(find.text('Pastelni buket'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'kaktus');
    await tester.pump();

    expect(find.text('Kaktus u saksiji'), findsOneWidget);
    expect(find.text('Pastelni buket'), findsNothing);
  });
}
