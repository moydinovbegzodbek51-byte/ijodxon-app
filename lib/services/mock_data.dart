import '../models/chapter.dart';
import '../models/comment.dart';
import '../models/profile.dart';
import '../models/work.dart';

/// Demo rejim uchun boy o'zbek adabiy namuna ma'lumotlari.
class MockData {
  MockData._();

  static final List<UserProfile> authors = [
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
    UserProfile(
      id: 'author-malika',
      username: 'malika_rustam',
      fullName: 'Malika Rustamova',
      bio:
          "Tarixiy romanlar va badiiy esselar yozuvchisi. Buxoro va Xorazm o'tmishidan ilhom olaman.",
      createdAt: DateTime(2025, 1, 18),
    ),
  ];

  static UserProfile _authorById(String id) =>
      authors.firstWhere((a) => a.id == id, orElse: () => authors.first);

  static final List<Work> initialWorks = [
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
      likesCount: 342,
      viewsCount: 2840,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      chapters: [
        Chapter(
          id: 'ch-sc-1',
          workId: 'work-samarqand-chiroqlari',
          title: "1-bob. Eski daftar va rayhon hidi",
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          content: '''
Kuz havosi Samarqandga negadir boshqacha kirib keladi. Kunduzlari quyosh hali ham devorlarni ilitib tursa-da, shom tushishi bilan eski chinorlar tagidan salqin shabada esadi va ko'chalar rayhon bilan yangi yopilgan non hidiga to'ladi.

O'sha oqshom Madina bobosining uyidagi kichkina boloxonani tartibga solayotgan edi. Tokchaning eng chekkasida, chang bosgan ikki jildli lug'at ortida charmdan muqovalangan kichkina daftar ko'rindi. Muqovasining burchagi sal yirtilgan, ichidagi sahifalar esa sarg'ayib ketgan bo'lsa ham, husnixat bilan bitilgan qatorlar hali ham tiniq edi.

U birinchi sahifani ochdi va pichirlab o'qidi: "Chiroq yoqilgan uyda umid so'nmaydi. Har kimning qalbida o'ziga yo'l ko'rsatuvchi bitta sham bo'lishi kerak."

Shu lahza hovlidan choynakning jiringlashi eshitildi. Buvisi doimgidek hovli o'rtasidagi so'riga dasturxon yozayotgan edi. Madina daftarni bag'riga bosib, zinadan pastga tushdi.

— Buvi, bu kimning daftari? — so'radi u hayajonini yashira olmay.

Buvisi bir zum qo'lidagi piyolani qo'yib, daftarning muqovasiga uzoq tikildi. Ko'zlarida iliq tabassum va allaqanday sokin sog'inch paydo bo'ldi.

— O'tir, qizim, — dedi u. — Bu bobong yoshligida yozgan xatlar va kundaliklar. Choy ichamiz, men senga o'sha yillarning hikoyasini aytib beraman.

Hovlining burchagidagi eski chiroq ohista yonib turardi. Osmonda esa birin-ketin yulduzlar ko'rina boshladi. Madina hali bilmas ediki, bu kichkina daftar uning hayotga bo'lgan qarashini butunlay o'zgartirib yuboradi.''',
        ),
        Chapter(
          id: 'ch-sc-2',
          workId: 'work-samarqand-chiroqlari',
          title: "2-bob. Choyxona yonidagi uchrashuv",
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          content: '''
Daftarning o'rtasiga kelganda yozuvlar yanada shoshilinch, ammo samimiy tus olgan edi. 1978-yilning oktabr oyi. Bobosi o'shanda yigirma ikki yoshli talaba, kutubxonada ko'p vaqt o'tkazadigan, ammo do'stlarining gapiga qaraganda, bir oz uyatchan yigit ekan.

"Bugun yana yomg'ir yog'di, — deb yozilgan edi sahifada. — Shahri Sabz ko'chasidagi kichik kitob do'konining peshtaxtasida eski devonni ko'rib qoldim. Narxi cho'ntagimdagi puldan ancha ko'p edi. Do'kon egasi esa ko'zimdagi havasni payqab, 'Olib o'qib tur, uka, kitob javonda chang bosib yotganidan ko'ra qo'lda yurgani ma'qul', dedi."

Madina sahifani varaqlarkan, o'sha kitob do'koni hali ham bormi-yo'qligini o'ylab qoldi. Ertasi kuni ertalab u daftarni sumkasiga solib, eski shahar tomon yo'l oldi.

Tor ko'chadan burilishi bilan naqshinkor yog'och eshik ko'ziga tashlandi. Eshik tepasida eski mis lavha osilgan: "Kitoblar maskani". Madina yuragi gursillab urgancha ichkariga qadam qo'ydi.

Ichkarida qog'oz va yog'och hidi anqib turardi. Uzun tokchalar shipgacha ko'tarilgan, derazadan tushayotgan quyosh nurida mayda chang zarralari raqs tushardi. Peshtaxta ortida oqsoch bir ustoz ko'zoynagini to'g'rilab, kitob muqovasini tikib o'tirardi.

— Assalomu alaykum, — dedi Madina. — Bu yerda eski kitoblar hali ham saqlanadimi?

Ustoz boshini ko'tarib jilmaydi.

— Va alaykum assalom, qizim. Kitoblar ketmaydi, ular faqat o'z o'quvchisini kutib turadi.''',
        ),
        Chapter(
          id: 'ch-sc-3',
          workId: 'work-samarqand-chiroqlari',
          title: "3-bob. Oxirgi maktub",
          orderIndex: 2,
          createdAt: DateTime.now().subtract(const Duration(hours: 18)),
          content: '''
Daftarning eng oxirgi sahifalari oralig'idan ikki buklangan, chetlari sarg'ish konvert chiqdi. Ustiga oddiy qalam bilan: "Qachondir buni o'qiydigan farzandimga" deb yozilgan edi.

Madina nafasini rostlab, konvertni ochdi.

"Azizim, sen bu satrlarni o'qiyotganingda, ehtimol, ko'chalar o'zgargan, uylar balandroq bo'lgan, odamlar shoshilinchroq yashayotgan bo'lar. Lekin bitta narsa hech qachon o'zgarmaydi: insonning chiroyli so'zga, mehrga va tushunishga bo'lgan ehtiyoji.

Qancha uzoqqa ketmasang ham, qalbingdagi chiroqni o'chirib qo'yma. O'zing o'qigan yaxshi kitobni do'stingga ulash, bir og'iz iliq so'zni ertaga qoldirma. Shunda dunyo ham, sening yo'ling ham yorug' bo'ladi."

Madina ko'zidagi yoshni artib, derazadan tashqariga qaradi. Quyosh botayotgan, Samarqand gumbazlari oltinrang tusga kirgan edi. U stol ustiga yangi daftar qo'ydi va birinchi satrni yozdi:

"Bu hikoyani endi men davom ettiraman..."''',
        ),
      ],
    ),
    Work(
      id: 'work-tonggi-satrlar',
      authorId: 'author-jasur',
      author: _authorById('author-jasur'),
      title: 'Tonggi satrlar',
      description:
          "Vatan, tong nafasi, sadoqat va qalb sokinligi haqidagi saralangan zamonaviy she'rlar to'plami. Har bir misra iliq tuyg'ular bilan sug'orilgan.",
      coverUrl: 'gradient:1',
      category: "She'rlar",
      contentType: "She'r",
      tags: ['sheriyat', 'tong', 'vatan', 'ilhom'],
      status: 'published',
      likesCount: 489,
      viewsCount: 3910,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      chapters: [
        Chapter(
          id: 'ch-ts-1',
          workId: 'work-tonggi-satrlar',
          title: 'Tongga maktub',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          content: '''
Yana derazamdan mo'ralaydi tong,
Tashqarida qushlar boshlaydi qo'shiq.
Kechagi g'uborni yuvib ketar shong,
Yurakda uyg'onar orzular jo'shiq.

Bir piyola choyda ona mehri bor,
Ostonada kutsa duogo'y ovoz.
Hayotning eng go'zal fasli — e'tibor,
Eng toza qog'oz bu — yangi boshlanish, yoz.

Shoshilma, ey do'stim, nafas ol chuqur,
Har bir lahzaning ham o'z hikmati bor.
Qalbingda saqlasang ezgulik va nur,
Senga ham kuladi bu keng, yorug' diyor.''',
        ),
        Chapter(
          id: 'ch-ts-2',
          workId: 'work-tonggi-satrlar',
          title: "Yo'l va manzil",
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
          content: '''
Yo'l uzoq bo'lsa ham qo'rqmagin aslo,
Har qadam insonni ulg'aytiradi.
Yiqilsang, sabrning qo'lidan tutib,
Yana turishing ham kuch beradi.

Manzilni ko'zlasang, shoshmasdan yurgin,
Atrofdagi gulni payqab o't yo'lda.
Chunki baxt — faqatgina yetgan kun emas,
Baxt — yurak toza bo'lsa har bir qo'lda.''',
        ),
        Chapter(
          id: 'ch-ts-3',
          workId: 'work-tonggi-satrlar',
          title: 'Kuzgi bog‘da',
          orderIndex: 2,
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          content: '''
Barglar oltin bo'lib to'kilar yerga,
Shamolda pichirlar qadimiy chinor.
Kuz ham bir hikmatdir o'ylagan elga,
Har bir sukutida chuqur ma'no bor.

Hech narsa abadiy qolmaydi, biroq
Yaxshi so'z qalblarda yashaydi uzoq.
She'r ham bir chiroqdir qorong'u tunda,
O'chmaydi, mehr bilan yoqilgan kunda.''',
        ),
      ],
    ),
    Work(
      id: 'work-tafakkur-qoidalari',
      authorId: 'author-dilnoza',
      author: _authorById('author-dilnoza'),
      title: 'Diqqat va xotirjamlik san’ati',
      description:
          "Raqamli shovqin asrida chuqur mutolaaga qaytish, diqqatni jamlash va har kuni o'ttiz daqiqa kitob o'qish odatini shakllantirish bo'yicha amaliy kitob.",
      coverUrl: 'gradient:2',
      category: 'Ilmiy-ommabop',
      contentType: 'Kitob',
      tags: ['psixologiya', 'odat', 'mutolaa', 'rivojlanish'],
      status: 'published',
      likesCount: 518,
      viewsCount: 4230,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      chapters: [
        Chapter(
          id: 'ch-tq-1',
          workId: 'work-tafakkur-qoidalari',
          title: "1-bob. Nega diqqatimiz bo'linib ketmoqda?",
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
          content: '''
Bugungi kunda inson kuniga yuzlab qisqa xabar, bildirishnoma va tasvirlarni ko'radi. Miyamiz evolyutsiya davomida chuqur va uzluksiz fikrlashga moslashgan bo'lsa-da, zamonaviy ilovalar e'tiborimizni soniyalar ichida bir mavzudan ikkinchisiga tortadi.

Natijada biz hatto sevimli kitobimizning ikki sahifasini o'qib bo'lgach ham beixtiyor telefonimizni qidirib qolamiz. Bu irodasizlik emas, balki miyaning tezkor dopaminga o'rganib qolganidir.

Yaxshi xabar shundaki, diqqat — xuddi mushak kabi mashq qilinadigan ko'nikma. Agar siz har kuni atigi 15 daqiqa davomida telefonsiz, bitta matnni ohista o'qishni boshlasangiz, ikki hafta ichida fikrlash tiniqligingiz sezilarli darajada oshadi.''',
        ),
        Chapter(
          id: 'ch-tq-2',
          workId: 'work-tafakkur-qoidalari',
          title: "2-bob. O'ttiz daqiqa qoidasi",
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(days: 6)),
          content: '''
Katta maqsadlar ko'pincha kichik, ammo muntazam qadamlardan tug'iladi. "Bu oy beshta kitob o'qiyman" degan va'da birinchi band kuniyoq sinishi mumkin. Lekin "har kuni uxlashdan oldin 15–20 daqiqa mutolaa qilaman" degan odat yillar davomida ishlaydi.

Amaliy tavsiyalar:
1. Kitobni har doim ko'rinadigan joyga qo'ying.
2. Mutolaa paytida telefonni boshqa xonaga oling yoki ovozsiz rejimga o'tkazing.
3. O'qiganlaringizdan bitta fikrni kichkina daftarga yozib boring — shunda bilim xotirada mustahkam o'rnashadi.

Yodda tuting: bir kunda 20 sahifa o'qigan odam bir yilda 7300 sahifa, ya'ni o'rtacha 25–30 ta kitobni tugatadi.''',
        ),
      ],
    ),
    Work(
      id: 'work-karvon-yoli',
      authorId: 'author-malika',
      author: _authorById('author-malika'),
      title: 'Karvon yo‘lidagi sir',
      description:
          "XVI asr Buxoro va Xorazm oralig'idagi Buyuk Ipak yo'lida kechadigan sarguzashtli tarixiy roman. Yosh xattot va karvonboshining qiziqarli sayohati.",
      coverUrl: 'gradient:3',
      category: 'Romanlar',
      contentType: 'Asar',
      tags: ['tarix', 'roman', 'buxoro', 'sarguzasht'],
      status: 'published',
      likesCount: 624,
      viewsCount: 5120,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      chapters: [
        Chapter(
          id: 'ch-ky-1',
          workId: 'work-karvon-yoli',
          title: "1-bob. Sahro bo'sag'asida",
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
          content: '''
Tong otmasdan Buxoroning g'arbiy darvozasi oldida tuyalar ovozi eshitildi. Yigirma olti tuyadan iborat katta karvon Xorazm tomon yo'lga tayyorlanayotgan edi. Har bir sandiqda shoyi, qog'oz, ziravorlar va noyob qo'lyozmalar joylashgan.

Karvon tarkibidagi eng yosh yo'lovchi — o'n to'qqiz yoshli xattot Temur edi. Uning qo'lida ustozi bergan kichkina mis quticha bor edi. Ustoz xayrlashayotib shunday degandi:

"Bu qutichani faqat Xivadagi kutubxona boshlig'iga topshir. Yo'lda uni hech kimga ko'rsatma."

Cho'l shamoli esa olisdan qizil qum hidini olib kelardi. Karvonboshi qo'lini ko'tarishi bilan qo'ng'iroqlar bir maromda jaranglab, karvon yo'lga tushdi.''',
        ),
        Chapter(
          id: 'ch-ky-2',
          workId: 'work-karvon-yoli',
          title: "2-bob. Rabotdagi tun",
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(days: 9)),
          content: '''
Quyosh botishi bilan cho'l ustiga salqinlik tushdi. Karvon qadimgi karvonsaroy — rabot devorlari ichiga joylashdi. Gulxan atrofida savdogarlar choy ichib, uzoq yurtlardan eshitgan hikoyalarini aytib o'tirishardi.

Temur devor chetida o'tirib, yulduzlarga qaradi. Birdan yonidagi soyadan past ovoz eshitildi:

— Siz Buxorodan kelayotgan xattotmisiz?

Temur cho'chib o'girildi. Uning qarshisida chopon kiygan, ko'zlari o'tkir bir sayyoh turardi. Sayyoh qo'lini ko'ksiga qo'yib, muloyimlik bilan salom berdi:

— Xavotir olmang. Men ham o'sha kutubxona tomon boryapman. Faqat yo'limizda kutilmagan sinov borligini aytmoqchi edim...''',
        ),
      ],
    ),
    Work(
      id: 'work-jajji-yulduzcha',
      authorId: 'author-bekzod',
      author: _authorById('author-bekzod'),
      title: 'Jajji yulduzchaning sayohati',
      description:
          "Kichkintoylar uchun mehr, do'stlik va jasorat haqidagi ertaklar to'plami. Uxlashdan oldin o'qish uchun juda mos.",
      coverUrl: 'gradient:4',
      category: 'Bolalar uchun',
      contentType: 'Kitob',
      tags: ['ertak', 'bolalar', 'dostlik', 'mehr'],
      status: 'published',
      likesCount: 276,
      viewsCount: 1980,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      chapters: [
        Chapter(
          id: 'ch-jy-1',
          workId: 'work-jajji-yulduzcha',
          title: "1-ertak. Osmondan tushgan uchqun",
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          content: '''
Bir zamonlar osmonning eng baland qavatida mitti bir yulduzcha yashagan ekan. U hamma yulduzlardan kichkina bo'lsa ham, dunyodagi eng qiziquvchan yulduzcha ekan.

Bir kuni u yerga — yashil bog'lar, jildirab oqadigan anhorlar va kulib turadigan bolajonlar oldiga tushib ko'rmoqchi bo'libdi. Ohista sirpanib, bir chiroyli shaftoli daraxtining shoxiga qo'nibdi.

— Voy, sen kimsan? — deb so'rabdi daraxt tagida turgan mitti tipratikan.

— Men Yulduzchaman! — deb jilmayibdi u. — Sizlar bilan do'stlashish uchun keldim.

Shundan beri bog'dagi hamma jonivorlar kechqurun birga yig'ilib, Yulduzchaning nurida ertaklar eshitishar ekan.''',
        ),
        Chapter(
          id: 'ch-jy-2',
          workId: 'work-jajji-yulduzcha',
          title: "2-ertak. Qushchaga yordam",
          orderIndex: 1,
          createdAt: DateTime.now().subtract(const Duration(hours: 12)),
          content: '''
Ertasi kuni kuchli shamol esib, qaldirg'ochning uyasi daraxt shoxida chayqala boshlabdi. Tipratikan bilan Yulduzcha darrov yordamga shoshilibdi.

Tipratikan yumshoq barglar yig'ib kelibdi, Yulduzcha esa qorong'ida yo'lni yoritib turibdi. Birgalikda ishlashgani uchun qaldirg'ochning uyasi yana mustahkam va issiq bo'lib qolibdi.

— Rahmat, do'stlarim! — deb sayrabdi qaldirg'och. — Haqiqiy do'stlik eng katta boylik ekan!''',
        ),
      ],
    ),
    Work(
      id: 'work-yangi-avlod-kutubxonasi',
      authorId: 'author-dilnoza',
      author: _authorById('author-dilnoza'),
      title: 'Kitobxon kundaligi',
      description:
          "Jahon va o'zbek adabiyotidan ilhomlantiruvchi qaydlar, mutolaa madaniyati va o'z fikrlarini yozib borish usullari jamlangan ixcham kitob.",
      coverUrl: 'gradient:5',
      category: 'Kitoblar',
      contentType: 'Kitob',
      tags: ['kitob', 'kutubxona', 'ijod', 'tavsiya'],
      status: 'published',
      likesCount: 215,
      viewsCount: 1640,
      createdAt: DateTime.now().subtract(const Duration(hours: 8)),
      chapters: [
        Chapter(
          id: 'ch-yk-1',
          workId: 'work-yangi-avlod-kutubxonasi',
          title: 'Kirish. Nima uchun o‘qiganimizni yozishimiz kerak?',
          orderIndex: 0,
          createdAt: DateTime.now().subtract(const Duration(hours: 8)),
          content: '''
Yaxshi kitob inson bilan suhbatlashadi. Agar siz mutolaa paytida sizga yoqqan jumlalar, savollar va o'z xulosalaringizni qayd etib borsangiz, bu suhbat bir umrlik do'stlikka aylanadi.

Har bir kitobni tugatgandan so'ng o'zingizga uchta savol bering:
1. Bu asar menga qaysi yangi tuyg'uni yoki fikrni berdi?
2. Qaysi qahramonning qarori meni o'ylantirib qo'ydi?
3. Men bu kitobni kimga tavsiya qilgan bo'lardim va nima uchun?

Mana shu uchta javobning o'zi ham sizni oddiy o'quvchidan chinakam tafakkurli kitobxonga aylantiradi.''',
        ),
      ],
    ),
  ];

  static final List<WorkComment> initialComments = [
    WorkComment(
      id: 'cmt-1',
      workId: 'work-samarqand-chiroqlari',
      userId: 'author-jasur',
      author: _authorById('author-jasur'),
      body:
          "Juda iliq va samimiy hikoya! Samarqand ko'chalari ko'z oldimda gavdalandi. Davomini intiqlik bilan kutaman.",
      createdAt: DateTime.now().subtract(const Duration(hours: 10)),
    ),
    WorkComment(
      id: 'cmt-2',
      workId: 'work-samarqand-chiroqlari',
      userId: 'author-malika',
      author: _authorById('author-malika'),
      body: "3-bobdagi maktub ko'ngilga juda yaqin ekan. Rahmat, muallif!",
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    WorkComment(
      id: 'cmt-3',
      workId: 'work-tonggi-satrlar',
      userId: 'author-aziza',
      author: _authorById('author-aziza'),
      body: "Ertalabki kayfiyatni ko'taradigan go'zal misralar. Ijodingizga baraka!",
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    WorkComment(
      id: 'cmt-4',
      workId: 'work-karvon-yoli',
      userId: 'author-bekzod',
      author: _authorById('author-bekzod'),
      body: "Sarguzasht qismi juda qiziq boshlandi. Xivaga yetib borishini sabrsizlik bilan kutamiz!",
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];
}
