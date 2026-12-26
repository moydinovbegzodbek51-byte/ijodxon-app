import 'package:material_ui/material_ui.dart';

/// Asar kategoriyalari va turkumlari.
class AppConstants {
  AppConstants._();

  static const String allCategory = 'Barchasi';

  static const List<String> categories = [
    'Kitoblar',
    "She'rlar",
    'Hikoyalar',
    'Romanlar',
    'Ilmiy-ommabop',
    'Bolalar uchun',
  ];

  static const List<String> contentTypes = [
    'Kitob',
    "She'r",
    'Asar',
  ];

  static const List<String> workStatuses = [
    'draft',
    'published',
  ];

  /// Kontent turi uchun qisqa tavsif (Ijod bo'limi uchun).
  static String contentTypeDescription(String type) {
    switch (type) {
      case 'Kitob':
        return "Boblardan iborat to'liq kitob yoki qo'llanma";
      case "She'r":
        return "She'rlar to'plami, g'azal yoki doston";
      case 'Asar':
      default:
        return 'Hikoya, qissa, esse yoki roman';
    }
  }

  /// Kategoriya uchun mos ikonka.
  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Kitoblar':
        return Icons.menu_book_rounded;
      case "She'rlar":
        return Icons.auto_awesome_rounded;
      case 'Hikoyalar':
        return Icons.history_edu_rounded;
      case 'Romanlar':
        return Icons.collections_bookmark_rounded;
      case 'Ilmiy-ommabop':
        return Icons.psychology_alt_rounded;
      case 'Bolalar uchun':
        return Icons.child_care_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  /// Muqova rasmi yuklanmaganda ishlatiladigan badiiy gradient palitralar.
  /// Supabase cover_url maydonida 'gradient:0' formatida saqlanishi mumkin.
  static const List<List<Color>> coverGradients = [
    [Color(0xFF1B5E52), Color(0xFF0E332C)], // Chuqur zumrad
    [Color(0xFF8B3A2B), Color(0xFF4A1B14)], // Issiq terrakota
    [Color(0xFF284266), Color(0xFF15243A)], // Tungi ko'k
    [Color(0xFF6B4C2A), Color(0xFF3A2715)], // Qadimiy charm
    [Color(0xFF4A3768), Color(0xFF251A38)], // Binafsha shom
    [Color(0xFF355C45), Color(0xFF1C3326)], // O'rmon yashili
    [Color(0xFF7D4E38), Color(0xFF46271A)], // Mis va oltin
    [Color(0xFF2A5865), Color(0xFF132D36)], // Dengiz moviysi
  ];

  static const List<String> coverGradientNames = [
    'Zumrad',
    'Terrakota',
    "Tungi ko'k",
    'Charm',
    'Shom',
    "O'rmon",
    'Mis',
    'Moviy',
  ];

  static List<Color> gradientForKey(String? coverUrl, String seed) {
    if (coverUrl != null && coverUrl.startsWith('gradient:')) {
      final index = int.tryParse(coverUrl.replaceFirst('gradient:', ''));
      if (index != null && index >= 0 && index < coverGradients.length) {
        return coverGradients[index];
      }
    }
    final hash = seed.codeUnits.fold<int>(0, (acc, unit) => acc + unit);
    return coverGradients[hash % coverGradients.length];
  }
}
