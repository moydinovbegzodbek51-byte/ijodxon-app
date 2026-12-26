# Ijodxon — O'zbek mutolaa va ijod platformasi

**Ijodxon** — kitobxonlar va havaskor yozuvchi-shoirlar uchun bepul Flutter (Material 3) Android ilovasi. Ilovada kitoblar, she'rlar va hikoyalarni o'qish hamda o'z asaringizni to'g'ridan-to'g'ri telefondan nashr etish mumkin.

## Asosiy imkoniyatlar
- **Bosh sahifa:** Tavsiya etilgan banner karuseli, kategoriyalar (`Kitoblar`, `She'rlar`, `Hikoyalar`, `Romanlar`, `Ilmiy-ommabop`, `Bolalar uchun`), *Yangi qo'shilganlar*, *Ommabop* va *Mutolaani davom ettirish*.
- **Qidiruv:** Sarlavha, muallif yoki teg bo'yicha jonli qidiruv, kategoriya va tur filtrlari.
- **Ijod studiyasi:** Muqova yuklash yoki gradient muqova tanlash, tur (`Kitob` / `She'r` / `Asar`), kategoriya, teglar va ko'p bobli muharrir (`Qoralama` yoki `Nashr etish`).
- **Mutolaa ekrani:** Shrift o'lchami, qator oralig'i, **Yorug' / Sepia / Tungi** mavzulari, oxirgi o'qilgan bob va scroll pozitsiyasini avtomatik saqlash, mundarija (TOC).
- **Audio tayyorgarlik:** `works` va `chapters` jadvallarida `audio_url` maydoni mavjud; audio qo'shilmagan asarlarda *"Audio versiya tez orada"* bo'limi ko'rsatiladi.
- **Demo rejim:** Supabase kalitlari kiritilmaganida ham ilova to'liq ishlaydi va sinov ma'lumotlari bilan ochiladi.

## Loyiha tuzilishi
- `lib/core/` — ilova nomi, Supabase kalitlari (`config.dart`), konstantalar, mavzular (`Light`, `Sepia`, `Dark`), yordamchi funksiyalar.
- `lib/models/` — `UserProfile`, `Work`, `Chapter`, `WorkComment`, `ReadingProgress`.
- `lib/services/` — `mock_data.dart`, `local_store.dart`, `app_repository.dart` (Demo va Supabase).
- `lib/providers/` — Riverpod provayderlari.
- `lib/screens/` — barcha ekranlar.
- `lib/widgets/` — qayta ishlatiluvchi UI komponentlar.
- `supabase_schema.sql` — PostgreSQL jadvallar, triggerlar, Storage bucketlar va RLS siyosatlari.
- `.github/workflows/build-apk.yml` — kompyutersiz bepul APK yig'ish (GitHub Actions).

## Ilova nomini o'zgartirish
1. `lib/core/config.dart` faylidagi `appName` qiymatini yangilang.
2. `android/app/src/main/AndroidManifest.xml` faylidagi `android:label` qiymatini yangilang.

## Bepul Supabase ulash (qisqacha)
1. [supabase.com](https://supabase.com) saytida bepul hisob ochib, yangi loyiha yarating.
2. **SQL Editor** bo'limiga `supabase_schema.sql` faylining barcha kodini nusxalab, **Run** tugmasini bosing.
3. **Project Settings → API** bo'limidan `Project URL` va `anon public` kalitni oling.
4. `lib/core/config.dart` faylidagi `supabaseUrl` va `supabaseAnonKey` maydonlariga joylashtiring.

## Kompyutersiz APK olish (GitHub Actions)
1. Loyiha fayllarini GitHub repozitoriyangizga yuklang.
2. GitHub'da **Actions** tabiga kiring → **Build Android APK** workflow'ni tanlang → **Run workflow** tugmasini bosing.
3. Jarayon tugagach (3–5 daqiqa), sahifa pastidagi **Artifacts** bo'limidan `ijodxon-release-apk` faylini yuklab oling, ZIP arxivdan chiqarib `app-release.apk` faylini Android telefoningizga o'rnating.
