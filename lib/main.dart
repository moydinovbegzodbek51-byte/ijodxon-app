import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'core/theme.dart';
import 'providers/app_providers.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'services/app_repository.dart';
import 'services/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localStore = await LocalStore.create();
  AppRepository repository;

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl.trim(),
      publishableKey: AppConfig.supabaseAnonKey.trim(),
    );
    repository = SupabaseAppRepository(Supabase.instance.client, localStore);
  } else {
    repository = DemoAppRepository(localStore);
  }

  runApp(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(localStore),
        appRepositoryProvider.overrideWithValue(repository),
      ],
      child: const IjodxonApp(),
    ),
  );
}

class IjodxonApp extends ConsumerWidget {
  const IjodxonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(readerSettingsProvider);
    final authState = ref.watch(authProvider);
    final hasEnteredApp = ref.watch(hasEnteredAppProvider);

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(settings.themeMode),
      home: authState.isAuthenticated || hasEnteredApp
          ? const MainShell()
          : const AuthScreen(allowGuestSkip: true),
    );
  }
}
