import 'package:material_ui/material_ui.dart';

import '../screens/auth_screen.dart';

/// Mehmon foydalanuvchi himoyalangan amal bajarmoqchi bo'lganda ko'rsatiladigan oyna.
Future<bool> ensureAuthenticated(
  BuildContext context, {
  required bool isAuthenticated,
  String reason =
      "Bu amaldan foydalanish uchun tizimga kiring yoki yangi hisob yarating.",
}) async {
  if (isAuthenticated) return true;

  final shouldOpenAuth = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      icon: Icon(
        Icons.auto_stories_rounded,
        size: 36,
        color: Theme.of(ctx).colorScheme.primary,
      ),
      title: const Text('Hisobga kirish kerak'),
      content: Text(
        reason,
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Keyinroq'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Kirish'),
        ),
      ],
    ),
  );

  if (shouldOpenAuth == true && context.mounted) {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const AuthScreen(allowGuestSkip: false),
      ),
    );
    return result == true;
  }
  return false;
}
