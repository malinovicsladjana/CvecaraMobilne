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
import 'package:cvecara/data/shop_data.dart';
import 'package:cvecara/models/product_item.dart';
import 'package:cvecara/widgets/product_image.dart';
import 'package:cvecara/widgets/product_tile.dart';
import 'package:cvecara/screens/product_details_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await CartData.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthData()),
        ChangeNotifierProvider(create: (_) => ShopData()),
      ],
      child: const MyApp(),
    ),
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    CartData.items.clear();
    await CartData.clear();
  });

  test('obnavlja korpu iz lokalnog skladišta', () async {
    final product = HomeData.catalog.first;
    await CartData.add(product, 2);

    CartData.items.clear();
    await CartData.load();

    expect(CartData.items[product], 2);
    expect(CartData.totalPrice, 7000);
  });

  test('čuva registrovani nalog za kasniju prijavu', () async {
    final firstAuth = AuthData();
    final registerError = await firstAuth.register(
      name: 'Nova Kupac',
      email: 'novi@bloom.rs',
      password: 'Bloom123',
    );
    expect(registerError, isNull);
    await firstAuth.logout();

    final reopenedAuth = AuthData();
    final loginError = await reopenedAuth.login(
      email: 'NOVI@BLOOM.RS',
      password: 'Bloom123',
    );

    expect(loginError, isNull);
    expect(reopenedAuth.isCustomer, isTrue);
    expect(reopenedAuth.user.name, 'Nova Kupac');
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

  testWidgets('filtrira bidermajere i sortira po ceni rastuće', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bidermajeri'));
    await tester.tap(find.byTooltip('Sortiraj proizvode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cena: najniža prva'));
    await tester.pumpAndSettle();

    final shownProducts = tester
        .widgetList<ProductTile>(find.byType(ProductTile))
        .map((tile) => tile.product.name)
        .toList();
    expect(shownProducts, [
      'Bidermajer od ruža',
      'Bidermajer sa belim i roze ružama',
    ]);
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
    await CartData.add(HomeData.catalog.first, 2);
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

    final error = await auth.register(
      name: 'Nova Kupac',
      email: 'novi@bloom.rs',
      password: 'Bloom123',
    );

    expect(error, isNull);
    expect(auth.isCustomer, isTrue);
  });

  testWidgets('ne prikazuje demo kredencijale na ekranu prijave', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.byTooltip('Prijava i registracija'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prijavi se'));
    await tester.pumpAndSettle();

    expect(find.textContaining('admin@bloom.rs'), findsNothing);
    expect(find.textContaining('kupac@bloom.rs'), findsNothing);
  });

  testWidgets('prikazuje sliku proizvoda sa internet URL-a', (
    WidgetTester tester,
  ) async {
    const product = ProductItem(
      name: 'Test buket',
      price: '1000 RSD',
      category: 'Buketi',
      icon: Icons.local_florist_outlined,
      imageUrl: 'https://example.com/buket.jpg',
    );
    await tester.pumpWidget(
      const MaterialApp(home: ProductImage(product: product)),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<NetworkImage>());
    expect((image.image as NetworkImage).url, product.imageUrl);
  });

  testWidgets('checkout beleži porudžbinu i prikazuje je kupcu', (
    WidgetTester tester,
  ) async {
    await CartData.add(HomeData.catalog.first, 2);
    await _pumpApp(tester);
    final auth = tester.element(find.byType(MyApp)).read<AuthData>();
    await auth.login(email: 'kupac@bloom.rs', password: 'Kupac123');
    await tester.pump();

    await tester.tap(find.byTooltip('Korpa').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nastavi do dostave'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Demo kupac');
    await tester.enterText(fields.at(1), '060123456');
    await tester.enterText(fields.at(2), 'Glavna 1');
    await tester.enterText(fields.at(3), 'Beograd');
    await tester.ensureVisible(find.text('PayPal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PayPal'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Potvrdi narudžbinu'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Potvrdi narudžbinu'));
    await tester.pumpAndSettle();

    expect(find.textContaining('je evidentirana.'), findsOneWidget);
    await tester.tap(find.text('Završi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Moj nalog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Moje porudžbine'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Pastelni buket × 2'), findsOneWidget);
    expect(find.textContaining('PayPal (demo)'), findsOneWidget);
  });

  testWidgets('kupac može da ostavi recenziju proizvoda', (
    WidgetTester tester,
  ) async {
    final auth = AuthData();
    await auth.login(email: 'kupac@bloom.rs', password: 'Kupac123');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthData>.value(value: auth),
          ChangeNotifierProvider(create: (_) => ShopData()),
        ],
        child: MaterialApp(
          home: ProductDetailsScreen(product: HomeData.catalog.first),
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Ostavi recenziju'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ostavi recenziju'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Prelep buket');
    await tester.tap(find.text('Objavi'));
    await tester.pumpAndSettle();
    expect(find.text('Prelep buket'), findsOneWidget);
    expect(find.text('5.0  (1)'), findsOneWidget);
  });

  testWidgets('kupac može da uključi tamnu temu', (WidgetTester tester) async {
    await _pumpApp(tester);
    final auth = tester.element(find.byType(MyApp)).read<AuthData>();
    await auth.login(email: 'kupac@bloom.rs', password: 'Kupac123');
    await tester.pump();

    await tester.tap(find.byTooltip('Moj nalog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tamna tema'));
    await tester.pumpAndSettle();
    expect(auth.isDarkMode, isTrue);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('administrator menja zalihu i status porudžbine', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    final appContext = tester.element(find.byType(MyApp));
    final auth = appContext.read<AuthData>();
    final shop = appContext.read<ShopData>();
    await CartData.add(HomeData.catalog.first, 1);
    await shop.placeOrder(
      customerName: 'Demo kupac',
      email: 'kupac@bloom.rs',
      phone: '060123456',
      paymentMethod: 'Plaćanje pouzećem',
      deliveryAddress: 'Glavna 1, Beograd',
      deliveryNote: '',
    );
    await auth.login(email: 'admin@bloom.rs', password: 'Admin123');
    await tester.pump();

    await tester.tap(find.byTooltip('Moj nalog'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Administratorski panel'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Izmeni proizvod').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(2), '3');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'https://example.com/rose.jpg',
    );
    await tester.tap(find.text('Sačuvaj'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Zaliha: 3'), findsOneWidget);
    expect(HomeData.catalog.first.imageUrl, 'https://example.com/rose.jpg');

    await tester.tap(find.text('Porudžbine'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Poslata').last);
    await tester.pumpAndSettle();
    expect(find.text('Poslata'), findsOneWidget);

    await tester.tap(find.text('Korisnici'));
    await tester.pumpAndSettle();
    expect(find.text('kupac@bloom.rs · Kupac'), findsOneWidget);
  });
}
