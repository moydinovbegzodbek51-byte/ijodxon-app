-- =============================================================================
-- Ijodxon — Rasmiy Klassik Asarlar Urvoq Ma'lumotlari (Seed SQL)
-- =============================================================================
-- Bu skript jamoat mulki (public-domain) bo'lgan 12 ta mashhur o'zbek va jahon
-- klassik asarlarini "Ijodxon rasmiy" (is_official = true) sifatida qo'shadi.
--
-- TALAB: Avval supabase_migration_v1_1.sql (yoki yangi supabase_schema.sql)
-- ishga tushirilgan va public.profiles jadvalida kamida 1 ta profil (admin)
-- mavjud bo'lishi kerak.
-- =============================================================================

do $$
declare
  v_admin_id uuid;
  v_work_id uuid;
begin
  -- Admin profilini yoki mavjud birinchi profilni tanlash
  select id into v_admin_id
  from public.profiles
  order by is_admin desc, created_at asc
  limit 1;

  if v_admin_id is null then
    raise exception 'Avval ilovada kamida bitta foydalanuvchi profili yarating, so''ng seed skriptni ishga tushiring.';
  end if;

  -- 1. Alisher Navoiy — G'azallar va ruboiylar (Mumtoz adabiyot)
  v_work_id := '11111111-1111-4111-8111-000000000001';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Alisher Navoiy',
    'Xazoyin ul-maoniy: Saralangan g‘azallar',
    'Buyuk o‘zbek shoiri va mutafakkiri Alisher Navoiyning insonparvarlik, ilm, mehr va komillik haqidagi saralangan g‘azal hamda ruboiylari.',
    'gradient:0', 'Mumtoz adabiyot', 'She''r',
    array['navoiy', 'mumtoz', 'gazal', 'ruboiy'], 'published', 'uz', 12,
    true, false, 842, 6420
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000101', v_work_id, '1. Ko‘ngul va mehr haqida ruboiylar', 0,
$txt$G‘urbatda g‘arib shodmon bo‘lmas emish,
El anga shafiq-u mehribon bo‘lmas emish.
Oltin qafas ichra gar qizil gul butsa,
Bulbulga tikandek oshiyon bo‘lmas emish.

Kamol et kasbkim, olam uyidin
Senga farz o‘lmag‘ay g‘amnok chiqmoq.
Jahondin notamom o‘tmak biaynih,
Erur hammomdin nopok chiqmoq.

So‘z guharidurki, bahr aro ko‘p erur,
Lekin aning bahosi odam aro xo‘b erur.
Kimki yaxshi so‘z bilan ko‘ngil ovlasa,
Uning nomi el ichra manguga qolur.$txt$),
  ('22222222-2222-4222-8222-000000000102', v_work_id, '2. Ilm va adab hikmatlari', 1,
$txt$Odami ersang, demagil odami,
Onikim, yo‘q xalq g‘amidin g‘ami.

Bilmaganni so‘rab o‘rgangan olim,
Orlanib so‘ramagan o‘ziga zolim.

Yaxshilik qil, elga manfaat yetkur, —
Bu dunyo o‘tkinchi, noming yaxshi tur.
Har ne qilsang o‘z qalbingga qaytadi,
Adolat va vafo insonni yoritadi.

So‘zda hikmat, amalda halollik bo‘lsa,
Shunday inson qalblar uyida guldek ochilur.$txt$)
  on conflict (id) do nothing;

  -- 2. Zahiriddin Muhammad Bobur — Ruboiylar va g'azallar (Mumtoz adabiyot)
  v_work_id := '11111111-1111-4111-8111-000000000002';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Zahiriddin Muhammad Bobur',
    'Yurakdagi vatan sog‘inchi',
    'Shoir va sarkarda Zahiriddin Muhammad Boburning ona yurt sog‘inchi, sadoqat va hayot hikmatlari bilan yo‘g‘rilgan mashhur ruboiylari.',
    'gradient:3', 'Mumtoz adabiyot', 'She''r',
    array['bobur', 'vatan', 'ruboiy', 'mumtoz'], 'published', 'uz', 10,
    true, false, 731, 5580
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000201', v_work_id, '1. Mashhur ruboiylar', 0,
$txt$Tole yo‘qi jonimg‘a balolig‘ bo‘ldi,
Har ishniki ayladim — xatolig‘ bo‘ldi.
O‘z yerni qo‘yib Hind sori yuzlandim,
Yorab, netayin, ne yuz qarolig‘ bo‘ldi.

Har kimki vafo qilsa, vafo topqusidur,
Har kimki jafo qilsa, jafo topqusidur.
Yaxshi kishi ko‘rmag‘ay yamonliq hargiz,
Har kimki yamon bo‘lsa, jazo topqusidur.

Ko‘ngli tilagan murodig‘a yetsa kishi,
Yo barcha murodlarni tark etsa kishi,
Bu ikki ish muyassar o‘lmasa olamda,
Boshini olib bir sori ketsa kishi.$txt$),
  ('22222222-2222-4222-8222-000000000202', v_work_id, '2. Boburnomadan saboqlar', 1,
$txt$Andijon — Farg‘ona viloyatining poytaxti, oshi va mevalari farovon, odamlari mehmondo‘st va adabiyotga oshno shahar edi.

Uzoq safarlar davomida shoir har bir tog‘, daryo va bog‘ni daftarga qayd etib borgan. Uning nigohida tabiat go‘zalligi bilan inson qadr-qimmati doimo yonma-yon turgan.

Inson qayerda bo‘lmasin, tug‘ilgan tuproq hidi, ona tilidagi chiroyli satr va rostgo‘y do‘stning so‘zi uni hech qachon tark etmaydi.$txt$)
  on conflict (id) do nothing;

  -- 3. Boborahim Mashrab — Devonidan saylanma (She'riyat)
  v_work_id := '11111111-1111-4111-8111-000000000003';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Boborahim Mashrab',
    'Devon: Ko‘ngil uyg‘onishi',
    'O‘zbek mumtoz she’riyatining yorqin vakili Boborahim Mashrabning qalb pokligi, adolat va samimiy tuyg‘ularga boy she’rlari.',
    'gradient:4', 'She''riyat', 'She''r',
    array['mashrab', 'sheriyat', 'mumtoz', 'hikmat'], 'published', 'uz', 9,
    true, false, 612, 4390
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000301', v_work_id, '1. O‘zingni anglagin', 0,
$txt$Kel, ey ko‘ngil, bu olamda sadoqat birla yurgil,
Riyo bilan to‘lib toshgan g‘ururdan yiroq turgil.
Agar qalbingda nur bo‘lsa, jahon ko‘zingga ravshan,
Yomon so‘zdan uzoqlashib, faqat mehrni qurgil.

Haqiqat izlagan inson sukut ichra so‘z topgay,
G‘arib ko‘ngilni shod etsa, ikki olamda yo‘l topgay.
Ushbu dunyo — bir karvonsaroy, o‘tkinchidir davri,
Kimki yaxshilik urug‘in sochsa, shoyad gul topgay.$txt$)
  on conflict (id) do nothing;

  -- 4. Abdulla Qodiriy — O‘tkan kunlar: Saralangan bob (Milliy adabiyot)
  v_work_id := '11111111-1111-4111-8111-000000000004';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Abdulla Qodiriy',
    'O‘tkan kunlar (Tanlangan sahifalar)',
    'Birinchi o‘zbek romanidan ilhomlantiruvchi va tarixiy muhitni jonlantiruvchi tanlangan lavhalar — Otabek va Kumush qissasi.',
    'gradient:1', 'Milliy adabiyot', 'Asar',
    array['qodiriy', 'roman', 'milliy', 'tarix'], 'published', 'uz', 18,
    true, false, 1245, 9830
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000401', v_work_id, '1-bob. Marg‘ilon oqshomi va uchrashuv', 0,
$txt$1264-hijriy, dalv oyining o‘n yettinchi kunlari edi. Qishning sovuq nafasi Marg‘ilon bog‘lari ustidan ohista esib o‘tar, qor qoplagan daraxt shoxlari oy nurida kumushdek yarqirar edi.

Karvonsaroy hujralaridan birida Toshkentdan kelgan yosh savdogar va ma’rifatli yigit Otabek o‘tirar edi. Uning ko‘zlari chuqur o‘ychan, so‘zlari esa vazmin va samimiy edi. O‘sha kunlarda yurtning ahvoli, ilm va odob masalalari uni ko‘p o‘ylantirar, ammo ko‘nglining bir burchagida yangi va beg‘ubor bir tuyg‘u kurtak ota boshlagan edi.

Ariq bo‘yidagi o‘sha qisqa uchrashuvda Kumushning hayoli nigohi va Otabekning odob bilan aytgan bir og‘iz so‘zi ikki qalbni umrbod bog‘lab qo‘ydi.$txt$),
  ('22222222-2222-4222-8222-000000000402', v_work_id, '2-bob. Maktublardagi sadoqat', 1,
$txt$Vaqt o‘tib, Toshkent bilan Marg‘ilon oralig‘idagi yo‘llardan maktublar qatnay boshladi. Har bir xat qog‘ozga tushirilgan sog‘inch, sabr va muhabbatning eng sof ifodasi edi.

Otabek otasi Yusufbek hoji huzurida odamgarchilik, or-nomus va halollik saboqlarini olgan bo‘lsa, Kumush onasi Oftoboyimdan sadoqat va matonatni o‘rgangan edi.

Bu qissa bugungi kitobxonlarga ham shuni eslatadi: chinakam muhabbat — bu faqat shirin so‘z emas, balki og‘ir kunlarda ham bir-biriga tayanch bo‘la olishdir.$txt$)
  on conflict (id) do nothing;

  -- 5. Abdulhamid Cho‘lpon — Tong sirlari (She'riyat)
  v_work_id := '11111111-1111-4111-8111-000000000005';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Abdulhamid Cho‘lpon',
    'Tong sirlari: Tanlangan she’rlar',
    'Jadid adabiyotining yirik namoyandasi Cho‘lponning uyg‘onish, ozodlik, go‘zallik va vatanparvarlik ruhidagi lirik asarlari.',
    'gradient:2', 'She''riyat', 'She''r',
    array['cholpon', 'jadid', 'sheriyat', 'tong'], 'published', 'uz', 8,
    true, false, 684, 5120
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000501', v_work_id, '1. Go‘zal va binafsha', 0,
$txt$Qorong‘u kechada ko‘kka ko‘z tikib,
Eng yorug‘ yulduzdan seni so‘rayman.
U yulduz uyalib, boshini egib,
Aytadir: «Men uni tushda ko‘raman».

Shabada ohista shivirlab o‘tar,
Tong otar — ufqda oltin nur yonar.
Ko‘ngil uyida ham bir bahor kutib,
Yurakda yangi bir umid uyg‘onar.

Kichkina binafsha, nega mungayding?
Yozning quyoshini kutib o‘saylik.
Har bir qiyin kunning ertasi yorug‘,
Biz ham ezgulikka qo‘limiz cho‘zaylik.$txt$)
  on conflict (id) do nothing;

  -- 6. Abdurauf Fitrat — Milliy tafakkur qissalari (Milliy adabiyot)
  v_work_id := '11111111-1111-4111-8111-000000000006';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Abdurauf Fitrat',
    'Ilm va ma’rifat yo‘lida',
    'Abdurauf Fitratning yoshlarga ilm olish, tilni sevish va taraqqiyotga intilish haqidagi hikmatli fikrlari hamda adabiy esselari.',
    'gradient:5', 'Milliy adabiyot', 'Kitob',
    array['fitrat', 'marifat', 'milliy', 'ilm'], 'published', 'uz', 11,
    true, false, 540, 3920
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000601', v_work_id, '1. Til va millat qudrati', 0,
$txt$Har bir millatning tirikligi va o‘zligini saqlab qoladigan eng ulug‘ boyligi — uning ona tili va adabiyotidir. Til boy bo‘lsa, fikr tiniq bo‘ladi; adabiyot ravnaq topsa, xalqning ma’naviy dunyosi yuksaladi.

Yosh avlod nafaqat o‘qishi, balki o‘qiganlarini tahlil qilib, o‘z ona tilida chiroyli va asosli ifoda eta bilishi lozim. Bir yaxshi kitob — yuzta bekorchi suhbatdan afzaldir.

Zero, kelajakning bunyodkorlari — bugun qo‘liga kitob olgan, qalbi uyg‘oq yoshlardir.$txt$)
  on conflict (id) do nothing;

  -- 7. Nodira — Sadoqat va sog'inch g'azallari (Mumtoz adabiyot)
  v_work_id := '11111111-1111-4111-8111-000000000007';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Mohlaroyim Nodira',
    'Sadoqat gulshani',
    'XIX asr o‘zbek adabiyotining malikasi Nodirabegimning nozik tuyg‘ular va matonat aks etgan she’rlari.',
    'gradient:6', 'Mumtoz adabiyot', 'She''r',
    array['nodira', 'mumtoz', 'sheriyat', 'vafo'], 'published', 'uz', 9,
    true, false, 495, 3680
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000701', v_work_id, '1. Vafo va sabr satrlari', 0,
$txt$Kel, dahrni imtihon etaylik,
Mehru vafoni bayon etaylik.
Hijron tunida chiroq bo‘lsin sabr,
Har bir ko‘ngilni ravon etaylik.

Insonning eng katta bezagi — uning chiroyli xulqi va sadoqatidir. Gul so‘lishi mumkin, ammo mehr bilan aytilgan so‘z yillar o‘tsa ham qalbda yashayveradi.

Ilm va adab uylarini yoritgan har bir ayol — millatning ma’naviy tayanchi va nuridir.$txt$)
  on conflict (id) do nothing;

  -- 8. Uvaysiy — Nozik satrlar (She'riyat)
  v_work_id := '11111111-1111-4111-8111-000000000008';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Jahon Otin Uvaysiy',
    'Chistonlar va lirik she’rlar',
    'Uvaysiyning zukkolik, tabiat go‘zalligi va ona mehriga bag‘ishlangan mashhur she’rlari va chistonlari.',
    'gradient:7', 'She''riyat', 'She''r',
    array['uvaysiy', 'chiston', 'sheriyat', 'mumtoz'], 'published', 'uz', 7,
    true, false, 412, 2940
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000801', v_work_id, '1. Anor chistoni', 0,
$txt$Bu ne gumbazdur, eshigi, tuynugidin yo‘q nishon,
Necha gulgun po‘sh qizlar manzil aylabdur makon.
Sindurub gumbazni qizlar holidin olsam xabar,
Yuzlariga parda tortig‘lig‘ tururlar bag‘ri qon.

(Javobi: Anor.)

Uvaysiy she’riyatida oddiy mevalar, tonggi shabnam va gul yaprog‘i ham chuqur badiiy ma’noga ega bo‘lib, o‘quvchini tafakkurga chorlaydi.$txt$)
  on conflict (id) do nothing;

  -- 9. Jek London — Hayotga muhabbat (Jahon adabiyoti)
  v_work_id := '11111111-1111-4111-8111-000000000009';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Jek London',
    'Hayotga muhabbat',
    'Shimolning ayovsiz sahrosida yolg‘iz qolgan insonning yashashga bo‘lgan beqiyos irodasi va jasorati haqidagi mashhur hikoya.',
    'gradient:2', 'Jahon adabiyoti', 'Asar',
    array['jahon', 'iroda', 'hikoya', 'klassika'], 'published', 'uz', 15,
    true, false, 964, 7150
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000000901', v_work_id, '1-qism. Shimol yo‘lida yolg‘izlik', 0,
$txt$Ular sovuq daryo bo‘ylab og‘ir qadamlar bilan yurib borishardi. Atrofni kulrang tuman qoplagan, ufqda esa na bir daraxt, na bir tirik jon ko‘rinardi.

Hamrohi Bill oldinroq ketib qolganidan keyin, sayyoh yolg‘iz o‘zi keng va sokin tundrada qoldi. Oyoqlari charchoqdan zirqirar, yelkasidagi yuk esa tobora og‘irlashardi. Ammo uning qalbida bitta kuchli tuyg‘u bor edi — qanday bo‘lmasin oldinga yurish va yashash!

U har bir qadamni sanab bosardi. Suv topganida nafas rostlar, kechalari sovuq shamoldan panoh izlab kichik gulxan yoqardi. Insonning ichki irodasi naqadar ulkan ekanini aynan shunday og‘ir sinovlar ko‘rsatib beradi.$txt$),
  ('22222222-2222-4222-8222-000000000902', v_work_id, '2-qism. Umidning g‘alabasi', 1,
$txt$Oradan kunlar o‘tdi. U kuchdan qola boshlagan bo‘lsa ham, daryo tomon intilishdan to‘xtamadi. Olisda ufqqa qarab suzayotgan kemaning oq yelkaniga ko‘zi tushgan lahza, uning barcha azoblari bir zumda unutilgandek bo‘ldi.

Bu hikoya insonga oddiy, ammo buyuk haqiqatni uqtiradi: eng og‘ir paytda ham umidni uzmagan odam, albatta, yorug‘likka yetib boradi.$txt$)
  on conflict (id) do nothing;

  -- 10. Lev Tolstoy — Insonga qancha yer kerak? (Jahon adabiyoti)
  v_work_id := '11111111-1111-4111-8111-000000000010';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Lev Tolstoy',
    'Insonga qancha yer kerak?',
    'Buyuk adib Lev Tolstoyning qanoat, nafsni tiyish va hayotning asl mazmuni haqidagi mashhur falsafiy hikoyasi.',
    'gradient:3', 'Jahon adabiyoti', 'Asar',
    array['tolstoy', 'falsafa', 'hikoya', 'jahon'], 'published', 'uz', 14,
    true, false, 819, 6030
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000001001', v_work_id, '1-qism. Qanoat sinovi', 0,
$txt$Poxom ismli dehqon uzoq yillar davomida o‘z yeriga ega bo‘lishni orzu qilib yashardi. Nihoyat ozroq yer sotib oldi, lekin oradan hech qancha vaqt o‘tmay, bu yer ham unga torlik qilib qoldi.

«Agar yana ko‘proq yerim bo‘lsa, hech narsadan qo‘rqmay yashardim», — deb o‘ylardi u. Biroq har gal ko‘proq boylikka ega bo‘lgan sari uning istagi ham ortib boraverdi.

Bir kuni u olis yurtlarda bir kun ichida aylanib chiqqanicha yer beradigan saxovatli qabila borligini eshitib qoldi va darhol yo‘lga otlandi.$txt$),
  ('22222222-2222-4222-8222-000000001002', v_work_id, '2-qism. Quyosh botishi', 1,
$txt$Tong otishi bilan Poxom yugurishga tushdi. «U yer ham yaxshi, bu tepalik ham hosildor», — deb doirasini kengaytiraverdi. Quyosh botishiga yaqin qolgandagina u boshlang‘ich nuqta juda uzoqdaligini payqadi.

Oxirgi kuchini to‘plab yetib keldi-da, charchoqdan yiqildi. O‘shanda hikoya insonga mangulik sabog‘ini eslatadi: haqiqiy baxt — chegarasiz mol-dunyo yig‘ishda emas, balki qanoat, xotirjamlik va yaqinlar bilan totuv yashashdadir.$txt$)
  on conflict (id) do nothing;

  -- 11. Anton Chexov — Qisqa hikmatli hikoya (Jahon adabiyoti)
  v_work_id := '11111111-1111-4111-8111-000000000011';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'Anton Chexov',
    'Talaba (Kuzgi oqshom hikoyasi)',
    'Anton Chexovning insoniyat tarixi, haqiqat va go‘zallik o‘rtasidagi uzviy bog‘liqlikni yorituvchi ta’sirchan hikoyasi.',
    'gradient:5', 'Jahon adabiyoti', 'Asar',
    array['chexov', 'jahon', 'hikoya', 'klassika'], 'published', 'uz', 10,
    true, false, 476, 3540
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000001101', v_work_id, '1. Gulxan atrofidagi suhbat', 0,
$txt$Aprel oqshomida sovuq shamol esib, dala chetidagi bog‘lar jimjit bo‘lib qolgan edi. Yosh talaba uyiga qaytarkan, daryo bo‘yidagi kichik gulxan yonida isinib o‘tirgan ikki ayolni ko‘rib qoldi.

U gulxan yonida to‘xtab, qadimiy bir voqeani samimiy so‘zlab berdi. Qorong‘u oqshomda uning hikoyasi shu qadar jonli va yurakka yaqin yangradiki, ayollarning ko‘zlarida iliq yosh va chuqur tushunish paydo bo‘ldi.

Uyiga qaytib ketayotganida talaba birdan o‘zini boshqacha his qildi: sovuq va zulmat ortga chekingandek, haqiqat hamda go‘zallik asrlar osha inson qalbini yoritib kelayotgandek edi.$txt$)
  on conflict (id) do nothing;

  -- 12. O. Genri — Oxirgi yaproq (Jahon adabiyoti)
  v_work_id := '11111111-1111-4111-8111-000000000012';
  insert into public.works (
    id, author_id, author_name, title, description, cover_url,
    category, content_type, tags, status, language, reading_time_minutes,
    is_official, is_premium, likes_count, views_count
  ) values (
    v_work_id, v_admin_id, 'O. Genri',
    'Oxirgi yaproq',
    'Do‘stlik, fidoyilik va inson umidining qudratini tarannum etuvchi jahon adabiyotidagi eng mashhur hikoyalardan biri.',
    'gradient:1', 'Jahon adabiyoti', 'Asar',
    array['jahon', 'dostlik', 'umid', 'hikoya'], 'published', 'uz', 12,
    true, false, 1088, 8410
  ) on conflict (id) do nothing;

  insert into public.chapters (id, work_id, title, order_index, content) values
  ('22222222-2222-4222-8222-000000001201', v_work_id, '1. Deraza ortidagi yaproq', 0,
$txt$Kuzgi sovuq shahar ko‘chalarini qoplagan pallada yosh rassom Jonsi og‘ir kasal bo‘lib yotardi. U derazadan ko‘rinib turgan g‘isht devordagi pechak yaproqlarini sanab, «Oxirgi yaproq tushganda mening ham umidim tugaydi», deb o‘ylardi.

Ertalab bo‘ron tinib, qor aralash yomg‘ir to‘xtaganda Jonsi yana derazani ochishni so‘radi. Hayratlanarlisi shundaki, o‘sha kuchli shamolda ham devordagi oxirgi yashil yaproq shoxida mahkam turardi!

Bu yaproq qizning qalbida yashashga bo‘lgan ishonchni qayta uyg‘otdi. Keyinroq ma’lum bo‘lishicha, bu — qari rassom Berman tomonidan sovuq tunda devorga chizilgan, uning hayotidagi eng buyuk san’at asari edi.$txt$)
  on conflict (id) do nothing;

end $$;
