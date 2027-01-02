import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ijodxon/core/config.dart';
import 'package:ijodxon/main.dart';
import 'package:ijodxon/providers/app_providers.dart';
import 'package:ijodxon/services/app_repository.dart';
import 'package:ijodxon/services/local_store.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Ijodxon v1.1 asosiy oqimlar va 412x915 dizayn testi', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final localStore = await LocalStore.create();
    final repo = DemoAppRepository(localStore);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStoreProvider.overrideWithValue(localStore),
          appRepositoryProvider.overrideWithValue(repo),
        ],
        child: const IjodxonApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppConfig.appName), findsOneWidget);
    final guestButton = find.text("Mehmon sifatida ko'rish");
    await tester.ensureVisible(guestButton);
    await tester.pumpAndSettle();
    await tester.tap(guestButton);
    await tester.pumpAndSettle();

    // Bosh sahifada Rasmiy kutubxona ko'rinishi kerak
    expect(find.text('Bosh sahifa'), findsOneWidget);
    expect(find.text('Rasmiy kutubxona'), findsOneWidget);

    // Qidiruv tabiga o'tib, manba filtrlarini tekshirish
    await tester.tap(find.text('Qidiruv'));
    await tester.pumpAndSettle();
    expect(find.text('Rasmiy'), findsWidgets);
    expect(find.text('Ijodkorlar'), findsOneWidget);

    // Rasmiy tabiga o'tib, O'tkan kunlar asarini ochish
    await tester.tap(find.text('Rasmiy').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('O‘tkan kunlar (Tanlangan sahifalar)').first);
    await tester.pumpAndSettle();
    expect(find.text('Ijodxon rasmiy'), findsOneWidget);
    expect(find.text('Abdulla Qodiriy'), findsWidgets);
    expect(find.text("O'qishni boshlash"), findsOneWidget);

    // Audio bo'limi
    await tester.tap(find.text('Audio'));
    await tester.pumpAndSettle();
    expect(find.text('Audio versiya tez orada'), findsOneWidget);

    // Mutolaa ekranini ochib A-/A+ boshqaruvlarini tekshirish
    await tester.tap(find.text("O'qishni boshlash"));
    await tester.pumpAndSettle();
    expect(find.text('A-'), findsOneWidget);
    expect(find.text('A+'), findsOneWidget);
  });
}
