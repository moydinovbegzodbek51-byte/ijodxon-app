import '../models/chapter.dart';
import '../models/comment.dart';
import '../models/profile.dart';
import '../models/work.dart';

/// Demo rejim uchun boy o'zbek va jahon adabiy namuna ma'lumotlari.
class MockData {
  MockData._();

  static final UserProfile officialCurator = UserProfile(
    id: 'official-ijodxon',
    username: 'ijodxon_rasmiy',
    fullName: 'Ijodxon rasmiy',
    bio:
        "O'zbek va jahon adabiyotining sara jamoat mulki asarlari to'plami.",
    isAdmin: true,
    createdAt: DateTime(2025, 1, 1),
  );

  static final List<UserProfile> authors = [
    officialCurator,
    UserProfile(
      id: 'author-aziza',
      username: 'aziza_karimova',
      fullName: 'Aziza Karimova',
      bio:
          "Zamonaviy o'zbek nasri ixlosmandi. Samarqandning eski ko'chalari, inson qalbi va xotiralar haqida hikoyalar hamda qissalar yozaman.",
      createdAt: DateTime(2025, 2, 12),
    ),
    UserProfile(
      id: 'author-jasur',
      username: 'jasur_mirzo',
      fullName: 'Jasur Mirzo',
      bio:
          "Shoir va adabiyotshunos. Tong, yo'l, muhabbat va vatan mavzusidagi she'rlarim bilan o'rtoqlashaman.",
      createdAt: DateTime(2025, 3, 5),
    ),
    UserProfile(
      id: 'author-dilnoza',
      username: 'dilnoza_nur',
      fullName: 'Dilnoza Nurmatova',
      bio:
          "Ilmiy-ommabop maqolalar va tafakkur kitoblari muallifi. Murakkab g'oyalarni sodda o'zbek tilida tushuntirishga harakat qilaman.",
      createdAt: DateTime(2025, 4, 21),
    ),
    UserProfile(
      id: 'author-bekzod',
      username: 'bekzod_alimov',
      fullName: 'Bekzod Alimov',
      bio:
          "Bolalar adabiyoti muallifi. Kichkintoylar uchun mehr, do'stlik va jasorat haqidagi ertaklar yarataman.",
      createdAt: DateTime(2025, 6, 1),
    ),
  ];

  static UserProfile _authorById(String id) =>
      authors.firstWhere((a) => a.id == id, orElse: () => authors.first);

  static final List<Work> initialWorks = [
    // ================= RASMIY KUTUBXONA (KLASSIKLAR) =================
    Work(
      id: 'official-navoiy',
      authorId: officialCurator.id,
      author: officialCurator,
      authorNameOverride: 'Alisher Navoiy',
      title: 'Xazoyin ul-maoniy: Saralangan g‘azallar',
      description:
          "Buyuk o‘zbek shoiri va mutafakkiri Alisher Navoiyning insonparvarlik, ilm, mehr va komillik haqidagi saralangan g‘azal hamda ruboiylari.",
      coverUrl: 'gradient:0',
      category: 'Mumtoz adabiyot',
      contentType: "She'r",
      tags: ['navoiy', 'mumtoz', 'gazal', 'ruboiy'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 12,
      isOfficial: true,
      likesCount: 842,
      viewsCount: 6420,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      chapters: [
        Chapter(
          id: 'ch-nav-1',
          workId: 'official-navoiy',
          title: '1. Ko‘ngul va mehr ruboiylari',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          content: '''
G‘urbatda g‘arib shodmon bo‘lmas emish,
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
Uning nomi el ichra manguga qolur.''',
        ),
        Chapter(
          id: 'ch-nav-2',
          workId: 'official-navoiy',
          title: '2. Ilm va adab hikmatlari',
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          content: '''
Odami ersang, demagil odami,
Onikim, yo‘q xalq g‘amidin g‘ami.

Bilmaganni so‘rab o‘rgangan olim,
Orlanib so‘ramagan o‘ziga zolim.

Yaxshilik qil, elga manfaat yetkur —
Bu dunyo o‘tkinchi, noming yaxshi tur.
Har ne qilsang o‘z qalbingga qaytadi,
Adolat va vafo insonni yoritadi.''',
        ),
      ],
    ),
    Work(
      id: 'official-qodiriy',
      authorId: officialCurator.id,
      author: officialCurator,
      authorNameOverride: 'Abdulla Qodiriy',
      title: 'O‘tkan kunlar (Tanlangan sahifalar)',
      description:
          "Birinchi o‘zbek romanidan tarixiy muhitni jonlantiruvchi tanlangan lavhalar — Otabek va Kumushning sadoqatli muhabbat qissasi.",
      coverUrl: 'gradient:1',
      category: 'Milliy adabiyot',
      contentType: 'Asar',
      tags: ['qodiriy', 'roman', 'milliy', 'tarix'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 18,
      isOfficial: true,
      likesCount: 1245,
      viewsCount: 9830,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      chapters: [
        Chapter(
          id: 'ch-qod-1',
          workId: 'official-qodiriy',
          title: '1-bob. Marg‘ilon oqshomi va uchrashuv',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          content: '''
1264-hijriy, dalv oyining o‘n yettinchi kunlari edi. Qishning sovuq nafasi Marg‘ilon bog‘lari ustidan ohista esib o‘tar, qor qoplagan daraxt shoxlari oy nurida kumushdek yarqirar edi.

Karvonsaroy hujralaridan birida Toshkentdan kelgan yosh savdogar va ma’rifatli yigit Otabek o‘tirar edi. Uning ko‘zlari chuqur o‘ychan, so‘zlari esa vazmin va samimiy edi. O‘sha kunlarda yurtning ahvoli, ilm va odob masalalari uni ko‘p o‘ylantirar, ammo ko‘nglining bir burchagida yangi va beg‘ubor bir tuyg‘u kurtak ota boshlagan edi.

Ariq bo‘yidagi o‘sha qisqa uchrashuvda Kumushning hayoli nigohi va Otabekning odob bilan aytgan bir og‘iz so‘zi ikki qalbni umrbod bog‘lab qo‘ydi.''',
        ),
        Chapter(
          id: 'ch-qod-2',
          workId: 'official-qodiriy',
          title: '2-bob. Maktublardagi sadoqat',
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          content: '''
Vaqt o‘tib, Toshkent bilan Marg‘ilon oralig‘idagi yo‘llardan maktublar qatnay boshladi. Har bir xat qog‘ozga tushirilgan sog‘inch, sabr va muhabbatning eng sof ifodasi edi.

Otabek otasi Yusufbek hoji huzurida odamgarchilik, or-nomus va halollik saboqlarini olgan bo‘lsa, Kumush onasi Oftoboyimdan sadoqat va matonatni o‘rgangan edi.

Bu qissa bugungi kitobxonlarga ham shuni eslatadi: chinakam muhabbat — bu faqat shirin so‘z emas, balki og‘ir kunlarda ham bir-biriga tayanch bo‘la olishdir.''',
        ),
      ],
    ),
    Work(
      id: 'official-bobur',
      authorId: officialCurator.id,
      author: officialCurator,
      authorNameOverride: 'Zahiriddin Muhammad Bobur',
      title: 'Yurakdagi vatan sog‘inchi',
      description:
          "Shoir va sarkarda Zahiriddin Muhammad Boburning ona yurt sog‘inchi, sadoqat va hayot hikmatlari bilan yo‘g‘rilgan mashhur ruboiylari.",
      coverUrl: 'gradient:3',
      category: 'Milliy adabiyot',
      contentType: "She'r",
      tags: ['bobur', 'vatan', 'ruboiy', 'mumtoz'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 10,
      isOfficial: true,
      likesCount: 731,
      viewsCount: 5580,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      chapters: [
        Chapter(
          id: 'ch-bob-1',
          workId: 'official-bobur',
          title: '1. Mashhur ruboiylar',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          content: '''
Tole yo‘qi jonimg‘a balolig‘ bo‘ldi,
Har ishniki ayladim — xatolig‘ bo‘ldi.
O‘z yerni qo‘yib Hind sori yuzlandim,
Yorab, netayin, ne yuz qarolig‘ bo‘ldi.

Har kimki vafo qilsa, vafo topqusidur,
Har kimki jafo qilsa, jafo topqusidur.
Yaxshi kishi ko‘rmag‘ay yamonliq hargiz,
Har kimki yamon bo‘lsa, jazo topqusidur.''',
        ),
      ],
    ),
    Work(
      id: 'official-mashrab',
      authorId: officialCurator.id,
      author: officialCurator,
      authorNameOverride: 'Boborahim Mashrab',
      title: 'Devon: Ko‘ngil uyg‘onishi',
      description:
          "O‘zbek mumtoz she’riyatining yorqin vakili Boborahim Mashrabning qalb pokligi, adolat va samimiy tuyg‘ularga boy she’rlari.",
      coverUrl: 'gradient:4',
      category: "She'riyat",
      contentType: "She'r",
      tags: ['mashrab', 'sheriyat', 'mumtoz', 'hikmat'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 9,
      isOfficial: true,
      likesCount: 612,
      viewsCount: 4390,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      chapters: [
        Chapter(
          id: 'ch-msh-1',
          workId: 'official-mashrab',
          title: '1. O‘zingni anglagin',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
          content: '''
Kel, ey ko‘ngil, bu olamda sadoqat birla yurgil,
Riyo bilan to‘lib toshgan g‘ururdan yiroq turgil.
Agar qalbingda nur bo‘lsa, jahon ko‘zingga ravshan,
Yomon so‘zdan uzoqlashib, faqat mehrni qurgil.

Haqiqat izlagan inson sukut ichra so‘z topgay,
G‘arib ko‘ngilni shod etsa, ikki olamda yo‘l topgay.''',
        ),
      ],
    ),
    Work(
      id: 'official-cholpon',
      authorId: officialCurator.id,
      author: officialCurator,
      authorNameOverride: 'Abdulhamid Cho‘lpon',
      title: 'Tong sirlari',
      description:
          "Jadid adabiyotining yirik namoyandasi Cho‘lponning uyg‘onish, ozodlik va go‘zallik ruhidagi lirik she’rlari.",
      coverUrl: 'gradient:7',
      category: "She'riyat",
      contentType: "She'r",
      tags: ['cholpon', 'jadid', 'sheriyat', 'tong'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 8,
      isOfficial: true,
      likesCount: 684,
      viewsCount: 5120,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      chapters: [
        Chapter(
          id: 'ch-chl-1',
          workId: 'official-cholpon',
          title: '1. Go‘zal va binafsha',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          content: '''
Qorong‘u kechada ko‘kka ko‘z tikib,
Eng yorug‘ yulduzdan seni so‘rayman.
U yulduz uyalib, boshini egib,
Aytadir: «Men uni tushda ko‘raman».

Shabada ohista shivirlab o‘tar,
Tong otar — ufqda oltin nur yonar.
Ko‘ngil uyida ham bir bahor kutib,
Yurakda yangi bir umid uyg‘onar.''',
        ),
      ],
    ),
    Work(
      id: 'official-jek-london',
      authorId: officialCurator.id,
      author: officialCurator,
      authorNameOverride: 'Jek London',
      title: 'Hayotga muhabbat',
      description:
          "Shimolning ayovsiz sahrosida yolg‘iz qolgan insonning yashashga bo‘lgan beqiyos irodasi va jasorati haqidagi mashhur hikoya.",
      coverUrl: 'gradient:2',
      category: 'Jahon adabiyoti',
      contentType: 'Asar',
      tags: ['jahon', 'iroda', 'hikoya', 'klassika'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 15,
      isOfficial: true,
      likesCount: 964,
      viewsCount: 7150,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      chapters: [
        Chapter(
          id: 'ch-jl-1',
          workId: 'official-jek-london',
          title: '1-qism. Shimol yo‘lida yolg‘izlik',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 6)),
          content: '''
Ular sovuq daryo bo‘ylab og‘ir qadamlar bilan yurib borishardi. Atrofni kulrang tuman qoplagan, ufqda esa na bir daraxt, na bir tirik jon ko‘rinardi.

Hamrohi Bill oldinroq ketib qolganidan keyin, sayyoh yolg‘iz o‘zi keng va sokin tundrada qoldi. Oyoqlari charchoqdan zirqirar, yelkasidagi yuk esa tobora og‘irlashardi. Ammo uning qalbida bitta kuchli tuyg‘u bor edi — qanday bo‘lmasin oldinga yurish va yashash!''',
        ),
        Chapter(
          id: 'ch-jl-2',
          workId: 'official-jek-london',
          title: '2-qism. Umidning g‘alabasi',
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(days: 6)),
          content: '''
Oradan kunlar o‘tdi. U kuchdan qola boshlagan bo‘lsa ham, daryo tomon intilishdan to‘xtamadi. Olisda ufqqa qarab suzayotgan kemaning oq yelkaniga ko‘zi tushgan lahza, uning barcha azoblari bir zumda unutilgandek bo‘ldi.

Bu hikoya insonga oddiy, ammo buyuk haqiqatni uqtiradi: eng og‘ir paytda ham umidni uzmagan odam, albatta, yorug‘likka yetib boradi.''',
        ),
      ],
    ),
    Work(
      id: 'official-tolstoy',
      authorId: officialCurator.id,
      author: officialCurator,
      authorNameOverride: 'Lev Tolstoy',
      title: 'Insonga qancha yer kerak?',
      description:
          "Buyuk adib Lev Tolstoyning qanoat, nafsni tiyish va hayotning asl mazmuni haqidagi mashhur falsafiy hikoyasi.",
      coverUrl: 'gradient:6',
      category: 'Jahon adabiyoti',
      contentType: 'Asar',
      tags: ['tolstoy', 'falsafa', 'hikoya', 'jahon'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 14,
      isOfficial: true,
      likesCount: 819,
      viewsCount: 6030,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      chapters: [
        Chapter(
          id: 'ch-lt-1',
          workId: 'official-tolstoy',
          title: '1-qism. Qanoat sinovi',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
          content: '''
Poxom ismli dehqon uzoq yillar davomida o‘z yeriga ega bo‘lishni orzu qilib yashardi. Nihoyat ozroq yer sotib oldi, lekin oradan hech qancha vaqt o‘tmay, bu yer ham unga torlik qilib qoldi.

«Agar yana ko‘proq yerim bo‘lsa, hech narsadan qo‘rqmay yashardim», — deb o‘ylardi u. Biroq har gal ko‘proq boylikka ega bo‘lgan sari uning istagi ham ortib boraverdi.''',
        ),
        Chapter(
          id: 'ch-lt-2',
          workId: 'official-tolstoy',
          title: '2-qism. Quyosh botishi',
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
          content: '''
Tong otishi bilan Poxom yugurishga tushdi. Quyosh botishiga yaqin qolgandagina u boshlang‘ich nuqta juda uzoqdaligini payqadi.

Bu hikoya insonga mangulik sabog‘ini eslatadi: haqiqiy baxt — chegarasiz mol-dunyo yig‘ishda emas, balki qanoat, xotirjamlik va yaqinlar bilan totuv yashashdadir.''',
        ),
      ],
    ),
    Work(
      id: 'official-ogenri',
      authorId: officialCurator.id,
      author: officialCurator,
      authorNameOverride: 'O. Genri',
      title: 'Oxirgi yaproq',
      description:
          "Do‘stlik, fidoyilik va inson umidining qudratini tarannum etuvchi jahon adabiyotidagi eng mashhur hikoyalardan biri.",
      coverUrl: 'gradient:5',
      category: 'Jahon adabiyoti',
      contentType: 'Asar',
      tags: ['jahon', 'dostlik', 'umid', 'hikoya'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 12,
      isOfficial: true,
      likesCount: 1088,
      viewsCount: 8410,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
      chapters: [
        Chapter(
          id: 'ch-og-1',
          workId: 'official-ogenri',
          title: '1. Deraza ortidagi yaproq',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 8)),
          content: '''
Kuzgi sovuq shahar ko‘chalarini qoplagan pallada yosh rassom Jonsi og‘ir kasal bo‘lib yotardi. U derazadan ko‘rinib turgan g‘isht devordagi pechak yaproqlarini sanab, «Oxirgi yaproq tushganda mening ham umidim tugaydi», deb o‘ylardi.

Ertalab bo‘ron tinib, qor aralash yomg‘ir to‘xtaganda Jonsi yana derazani ochishni so‘radi. Hayratlanarlisi shundaki, o‘sha kuchli shamolda ham devordagi oxirgi yashil yaproq shoxida mahkam turardi!

Bu yaproq qizning qalbida yashashga bo‘lgan ishonchni qayta uyg‘otdi. Keyinroq ma’lum bo‘lishicha, bu — qari rassom Berman tomonidan sovuq tunda devorga chizilgan, uning hayotidagi eng buyuk san’at asari edi.''',
        ),
      ],
    ),

    // ================= IJODKORLARDAN (HAMJAMIYAT) =================
    Work(
      id: 'work-samarqand-chiroqlari',
      authorId: 'author-aziza',
      author: _authorById('author-aziza'),
      title: 'Samarqand chiroqlari',
      description:
          "Kuzgi kechada Registon ortidagi tor ko'chada tasodifan topilgan eski daftar ikki avlod taqdirini bog'lab yuboradi. Xotira, mehr va kechirish haqidagi samimiy qissa.",
      coverUrl: 'gradient:0',
      category: 'Hikoyalar',
      contentType: 'Asar',
      tags: ['samarqand', 'xotira', 'hikoya', 'oila'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 14,
      isOfficial: false,
      likesCount: 342,
      viewsCount: 2840,
      createdAt: DateTime.now().subtract(const Duration(hours: 20)),
      chapters: [
        Chapter(
          id: 'ch-sc-1',
          workId: 'work-samarqand-chiroqlari',
          title: "1-bob. Eski daftar va rayhon hidi",
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(hours: 20)),
          content: '''
Kuz havosi Samarqandga negadir boshqacha kirib keladi. Kunduzlari quyosh hali ham devorlarni ilitib tursa-da, shom tushishi bilan eski chinorlar tagidan salqin shabada esadi va ko'chalar rayhon bilan yangi yopilgan non hidiga to'ladi.

O'sha oqshom Madina bobosining uyidagi kichkina boloxonani tartibga solayotgan edi. Tokchaning eng chekkasida, chang bosgan ikki jildli lug'at ortida charmdan muqovalangan kichkina daftar ko'rindi. Muqovasining burchagi sal yirtilgan, ichidagi sahifalar esa sarg'ayib ketgan bo'lsa ham, husnixat bilan bitilgan qatorlar hali ham tiniq edi.

U birinchi sahifani ochdi va pichirlab o'qidi: "Chiroq yoqilgan uyda umid so'nmaydi. Har kimning qalbida o'ziga yo'l ko'rsatuvchi bitta sham bo'lishi kerak."''',
        ),
        Chapter(
          id: 'ch-sc-2',
          workId: 'work-samarqand-chiroqlari',
          title: "2-bob. Oxirgi maktub",
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(hours: 14)),
          content: '''
Daftarning eng oxirgi sahifalari oralig'idan ikki buklangan konvert chiqdi. Ustiga oddiy qalam bilan: "Qachondir buni o'qiydigan farzandimga" deb yozilgan edi.

"Azizim, sen bu satrlarni o'qiyotganingda, ko'chalar o'zgargan bo'lar. Lekin bitta narsa o'zgarmaydi: insonning chiroyli so'zga, mehrga va tushunishga bo'lgan ehtiyoji. Qalbingdagi chiroqni o'chirib qo'yma."''',
        ),
      ],
    ),
    Work(
      id: 'work-tonggi-satrlar',
      authorId: 'author-jasur',
      author: _authorById('author-jasur'),
      title: 'Tonggi satrlar',
      description:
          "Vatan, tong nafasi, sadoqat va qalb sokinligi haqidagi saralangan zamonaviy she'rlar to'plami.",
      coverUrl: 'gradient:1',
      category: "She'riyat",
      contentType: "She'r",
      tags: ['sheriyat', 'tong', 'vatan', 'ilhom'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 6,
      isOfficial: false,
      likesCount: 489,
      viewsCount: 3910,
      createdAt: DateTime.now().subtract(const Duration(hours: 16)),
      chapters: [
        Chapter(
          id: 'ch-ts-1',
          workId: 'work-tonggi-satrlar',
          title: 'Tongga maktub',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(hours: 16)),
          content: '''
Yana derazamdan mo'ralaydi tong,
Tashqarida qushlar boshlaydi qo'shiq.
Kechagi g'uborni yuvib ketar shong,
Yurakda uyg'onar orzular jo'shiq.

Bir piyola choyda ona mehri bor,
Ostonada kutsa duogo'y ovoz.
Hayotning eng go'zal fasli — e'tibor,
Eng toza qog'oz bu — yangi boshlanish, yoz.''',
        ),
      ],
    ),
    Work(
      id: 'work-tafakkur-qoidalari',
      authorId: 'author-dilnoza',
      author: _authorById('author-dilnoza'),
      title: 'Diqqat va xotirjamlik san’ati',
      description:
          "Raqamli shovqin asrida chuqur mutolaaga qaytish va har kuni o'ttiz daqiqa kitob o'qish odatini shakllantirish bo'yicha amaliy kitob.",
      coverUrl: 'gradient:2',
      category: 'Ilmiy-ommabop',
      contentType: 'Kitob',
      tags: ['psixologiya', 'odat', 'mutolaa', 'rivojlanish'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 10,
      isOfficial: false,
      likesCount: 518,
      viewsCount: 4230,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      chapters: [
        Chapter(
          id: 'ch-tq-1',
          workId: 'work-tafakkur-qoidalari',
          title: "1-bob. Nega diqqatimiz bo'linib ketmoqda?",
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          content: '''
Bugungi kunda inson kuniga yuzlab qisqa xabar, bildirishnoma va tasvirlarni ko'radi. Agar siz har kuni atigi 15 daqiqa davomida telefonsiz, bitta matnni ohista o'qishni boshlasangiz, ikki hafta ichida fikrlash tiniqligingiz sezilarli darajada oshadi.

Bir kunda 20 sahifa o'qigan odam bir yilda 7300 sahifa, ya'ni o'rtacha 25–30 ta kitobni tugatadi.''',
        ),
      ],
    ),
    Work(
      id: 'work-jajji-yulduzcha',
      authorId: 'author-bekzod',
      author: _authorById('author-bekzod'),
      title: 'Jajji yulduzchaning sayohati',
      description:
          "Kichkintoylar uchun mehr, do'stlik va jasorat haqidagi ertaklar to'plami.",
      coverUrl: 'gradient:4',
      category: 'Bolalar uchun',
      contentType: 'Kitob',
      tags: ['ertak', 'bolalar', 'dostlik', 'mehr'],
      status: 'published',
      language: 'uz',
      readingTimeMinutes: 5,
      isOfficial: false,
      likesCount: 276,
      viewsCount: 1980,
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      chapters: [
        Chapter(
          id: 'ch-jy-1',
          workId: 'work-jajji-yulduzcha',
          title: "1-ertak. Osmondan tushgan uchqun",
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(hours: 8)),
          content: '''
Bir zamonlar osmonning eng baland qavatida mitti bir yulduzcha yashagan ekan. U yerga — yashil bog'lar va kulib turadigan bolajonlar oldiga tushib ko'rmoqchi bo'libdi.

Shundan beri bog'dagi hamma jonivorlar kechqurun birga yig'ilib, Yulduzchaning nurida ertaklar eshitishar ekan.''',
        ),
      ],
    ),
  ];

  static final List<WorkComment> initialComments = [
    WorkComment(
      id: 'cmt-1',
      workId: 'official-qodiriy',
      userId: 'author-aziza',
      author: _authorById('author-aziza'),
      body:
          "Har safar qayta o'qiganimda yuragimni to'lqinlantiradigan bebaho asar!",
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    WorkComment(
      id: 'cmt-2',
      workId: 'official-navoiy',
      userId: 'author-jasur',
      author: _authorById('author-jasur'),
      body: "Buyuk bobomizning har bir misrasi butun umrlik hikmat.",
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    WorkComment(
      id: 'cmt-3',
      workId: 'work-samarqand-chiroqlari',
      userId: 'author-jasur',
      author: _authorById('author-jasur'),
      body:
          "Juda iliq va samimiy hikoya! Samarqand ko'chalari ko'z oldimda gavdalandi.",
      createdAt: DateTime.now().subtract(const Duration(hours: 10)),
    ),
  ];
}
