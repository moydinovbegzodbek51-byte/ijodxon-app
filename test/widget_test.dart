import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ijodxon/core/config.dart';
import 'package:ijodxon/main.dart';
import 'package:ijodxon/providers/app_providers.dart';
import 'package:ijodxon/services/app_repository.dart';
import 'package:ijodxon/services/local_store.dart';

void main() {
  testWidgets('Ijodxon demo rejimda ochiladi va mehmon kirishini ko\'rsatadi', (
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
    expect(find.text("Mehmon sifatida ko'rish"), findsOneWidget);

    final guestButton = find.text("Mehmon sifatida ko'rish");
    await tester.ensureVisible(guestButton);
    await tester.pumpAndSettle();
    await tester.tap(guestButton);
    await tester.pumpAndSettle();

    expect(find.text('Bosh sahifa'), findsOneWidget);
    expect(find.text('Qidiruv'), findsOneWidget);
    expect(find.text('Ijod'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text("Yangi qo'shilganlar"), findsOneWidget);

    // Qidiruv tabini tekshirish
    await tester.tap(find.text('Qidiruv'));
    await tester.pumpAndSettle();
    expect(find.text('Kitoblar'), findsWidgets);

    // Asar ochish va Audio placeholder bo'limini tekshirish
    await tester.tap(find.text('Samarqand chiroqlari').first);
    await tester.pumpAndSettle();
    expect(find.text("O'qishni boshlash"), findsOneWidget);
    await tester.tap(find.text('Audio'));
    await tester.pumpAndSettle();
    expect(find.text('Audio versiya tez orada'), findsOneWidget);
  });
}
