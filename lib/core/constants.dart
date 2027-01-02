import 'package:material_ui/material_ui.dart';

/// Asar kategoriyalari va turkumlari.
class AppConstants {
  AppConstants._();

  static const String allCategory = 'Barchasi';

  static const String filterAllSources = 'Barchasi';
  static const String filterOfficial = 'Rasmiy kutubxona';
  static const String filterCommunity = 'Ijodkorlar';

  static const List<String> categories = [
    'Milliy adabiyot',
    'Jahon adabiyoti',
    'Mumtoz adabiyot',
    "She'riyat",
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
      case 'Milliy adabiyot':
        return Icons.menu_book_rounded;
      case 'Jahon adabiyoti':
        return Icons.public_rounded;
      case 'Mumtoz adabiyot':
        return Icons.history_edu_rounded;
      case "She'riyat":
      case "She'rlar":
        return Icons.auto_awesome_rounded;
      case 'Hikoyalar':
        return Icons.article_rounded;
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
    [Color(0xFF1B5E4B), Color(0xFF0E352A)], // Ijodxon zumrad
    [Color(0xFF8B3A2B), Color(0xFF4C1C14)], // Issiq terrakota
    [Color(0xFF233D5E), Color(0xFF112136)], // Tungi moviy
    [Color(0xFF6B4C2A), Color(0xFF392513)], // Qadimiy charm
    [Color(0xFF4A3768), Color(0xFF241A36)], // Binafsha shom
    [Color(0xFF2E5947), Color(0xFF183026)], // O'rmon yashili
    [Color(0xFF8C6226), Color(0xFF4B3312)], // Oltin mis
    [Color(0xFF265564), Color(0xFF122C35)], // Samarqand firuzasi
  ];

  static const List<String> coverGradientNames = [
    'Zumrad',
    'Terrakota',
    "Tungi ko'k",
    'Charm',
    'Shom',
    "O'rmon",
    'Oltin',
    'Firuza',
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
