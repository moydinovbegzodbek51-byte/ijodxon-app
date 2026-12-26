/// Ilovaning asosiy sozlamalari va Supabase ulanish kalitlari.
///
/// Ilova nomini o'zgartirish uchun [appName] qiymatini yangilang.
/// Real Supabase loyihasiga ulash uchun [supabaseUrl] va [supabaseAnonKey]
/// qiymatlarini o'z loyihangiz kalitlari bilan almashtiring.
///
/// Agar kalitlar bo'sh qoldirilsa yoki namuna qiymatlarida tursa,
/// ilova avtomatik ravishda **Demo rejim**da ishlaydi va barcha funksiyalar
/// mahalliy xotirada to'liq sinab ko'rish uchun tayyor bo'ladi.
class AppConfig {
  AppConfig._();

  /// Ilova nomi — barcha ekranlarda shu yerdan olinadi.
  static const String appName = 'Ijodxon';

  /// Ilova shiori.
  static const String appTagline = 'Erkin mutolaa va ijod olami';

  /// Supabase loyiha manzili.
  /// Masalan: 'https://abcdefghijklm.supabase.co'
  /// Supabase Dashboard -> Project Settings -> API -> Project URL
  static const String supabaseUrl = 'https://ylnjvydsyjlenhkarlfx.supabase.co';
  

  /// Supabase anon (public) kaliti.
  /// Supabase Dashboard -> Project Settings -> API -> Project API keys -> anon public
  static const String supabaseAnonKey ='sb_publishable_F8CQ4mz2BAM9IZpBK2YpMQ_BZD90ib5';
  

  /// Storage bucket nomlari (supabase_schema.sql bilan bir xil bo'lishi kerak).
  static const String coversBucket = 'covers';
  static const String avatarsBucket = 'avatars';
  static const String audioBucket = 'audio';

  /// Real Supabase kalitlari kiritilganligini tekshiradi.
  static bool get isSupabaseConfigured {
    final url = supabaseUrl.trim();
    final key = supabaseAnonKey.trim();
    return url.isNotEmpty &&
        key.isNotEmpty &&
        url.startsWith('https://') &&
        !url.contains('YOUR_PROJECT') &&
        !key.contains('YOUR_ANON_KEY');
  }
}
