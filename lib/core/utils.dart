import 'package:material_ui/material_ui.dart';

/// Sana va matn yordamchi funksiyalari (100% o'zbek tilida, lotin yozuvida).
class AppUtils {
  AppUtils._();

  static const List<String> _uzbekMonths = [
    'yanvar',
    'fevral',
    'mart',
    'aprel',
    'may',
    'iyun',
    'iyul',
    'avgust',
    'sentyabr',
    'oktyabr',
    'noyabr',
    'dekabr',
  ];

  static String formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.day}-${_uzbekMonths[local.month - 1]}, ${local.year}';
  }

  static String formatRelativeTime(DateTime date) {
    final diff = DateTime.now().difference(date.toLocal());
    if (diff.inSeconds < 60) return 'hozirgina';
    if (diff.inMinutes < 60) return '${diff.inMinutes} daqiqa oldin';
    if (diff.inHours < 24) return '${diff.inHours} soat oldin';
    if (diff.inDays == 1) return 'kecha';
    if (diff.inDays < 7) return '${diff.inDays} kun oldin';
    return formatDate(date);
  }

  static String formatCount(int value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)} mln';
    }
    if (value >= 1000) {
      final k = value / 1000;
      return k == k.roundToDouble()
          ? '${k.toInt()} ming'
          : '${k.toStringAsFixed(1)} ming';
    }
    return value.toString();
  }

  static int countWords(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  static int estimateReadingMinutes(String text) {
    final words = countWords(text);
    if (words == 0) return 1;
    return (words / 180).ceil().clamp(1, 999);
  }

  static List<String> parseTags(String raw) {
    return raw
        .split(RegExp(r'[,#]'))
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
  }

  static String initialsFromName(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'I';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  static void showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  /// Xatolik matnini foydalanuvchi uchun tushunarli o'zbek tiliga aylantirish.
  static String friendlyError(Object error) {
    final raw = error.toString().toLowerCase();
    if (raw.contains('invalid login credentials')) {
      return "Elektron pochta yoki parol noto'g'ri.";
    }
    if (raw.contains('user already registered') || raw.contains('already exists')) {
      return "Bu elektron pochta manzili bilan hisob allaqachon ro'yxatdan o'tgan.";
    }
    if (raw.contains('password') && raw.contains('6')) {
      return "Parol kamida 6 ta belgidan iborat bo'lishi kerak.";
    }
    if (raw.contains('socketexception') || raw.contains('failed host lookup') || raw.contains('network')) {
      return "Internet aloqasi mavjud emas. Iltimos, ulanishni tekshiring.";
    }
    if (raw.contains('email not confirmed')) {
      return "Iltimos, avval elektron pochtangizni tasdiqlang.";
    }
    return "Xatolik yuz berdi. Iltimos, qayta urinib ko'ring.";
  }
}
