import 'package:localsend_app/gen/strings.g.dart';

typedef FlowAboutLabels = ({String maintainer, String author, String contribution});

const flowAboutLabelsEn = (
  maintainer: 'LocalFlow maintainer',
  author: 'LocalSend author',
  contribution: 'Every contribution is counted, including work from the LocalSend repository, because it is the core of this fork.',
);

/// Headings and the contribution note for the current language. A missing locale falls back to English.
FlowAboutLabels flowAboutLabelsFor(AppLocale locale) {
  return _labels[locale] ?? flowAboutLabelsEn;
}

final _labels = <AppLocale, FlowAboutLabels>{
  AppLocale.en: flowAboutLabelsEn,
  AppLocale.enIn: flowAboutLabelsEn,
  AppLocale.ar: (
    maintainer: 'مشرف LocalFlow',
    author: 'مؤلف LocalSend',
    contribution: 'يُحتسب كل إسهام، حتى من مستودع LocalSend، لأنه نواة هذا الفرع.',
  ),
  AppLocale.az: (
    maintainer: 'LocalFlow baxıcısı',
    author: 'LocalSend müəllifi',
    contribution: 'Hər töhfə nəzərə alınır, hətta LocalSend repozitoriyasındakı da, çünki o, bu çəngəlin nüvəsidir.',
  ),
  AppLocale.be: (
    maintainer: 'Даглядчык LocalFlow',
    author: 'Аўтар LocalSend',
    contribution: 'Улічваецца ўвесь уклад, нават з рэпазіторыя LocalSend, бо ён ядро гэтага форка.',
  ),
  AppLocale.bg: (
    maintainer: 'Пазител на LocalFlow',
    author: 'Автор на LocalSend',
    contribution: 'Отчита се всеки принос, включително от хранилището на LocalSend, защото то е ядрото на този форк.',
  ),
  AppLocale.bn: (
    maintainer: 'LocalFlow রক্ষক',
    author: 'LocalSend-এর লেখক',
    contribution: 'সব অবদান গোনা হয়, এমনকি LocalSend সংগ্রহস্থলেরও, কারণ সেটি এই ফর্কের মূল।',
  ),
  AppLocale.ca: (
    maintainer: 'Responsable de LocalFlow',
    author: 'Autor de LocalSend',
    contribution: 'Es compta tota contribució, també la del repositori de LocalSend, perquè n’és el nucli d’aquesta bifurcació.',
  ),
  AppLocale.cs: (
    maintainer: 'Správce LocalFlow',
    author: 'Autor LocalSend',
    contribution: 'Počítá se každý příspěvek, i z repozitáře LocalSend, protože je jádrem tohoto forku.',
  ),
  AppLocale.da: (
    maintainer: 'LocalFlow-forvalter',
    author: 'LocalSend-forfatter',
    contribution: 'Ethvert bidrag tæller, også fra LocalSend-arkivet, fordi det er kernen i denne forgrening.',
  ),
  AppLocale.de: (
    maintainer: 'Betreuer von LocalFlow',
    author: 'Autor von LocalSend',
    contribution: 'Jeder Beitrag zählt, auch aus dem LocalSend-Repository, denn es ist der Kern dieses Forks.',
  ),
  AppLocale.el: (
    maintainer: 'Επόπτης του LocalFlow',
    author: 'Συγγραφέας του LocalSend',
    contribution: 'Μετράται κάθε συνεισφορά, ακόμη και από το αποθετήριο του LocalSend, γιατί αποτελεί τον πυρήνα αυτού του fork.',
  ),
  AppLocale.et: (
    maintainer: 'LocalFlow hoidja',
    author: 'LocalSendi autor',
    contribution: 'Arvesse läheb kogu panus, ka LocalSendi hoidlast, sest see on selle haru tuum.',
  ),
  AppLocale.eu: (
    maintainer: 'LocalFlow zaintzailea',
    author: 'LocalSend egilea',
    contribution: 'Ekarpen oro kontuan hartzen da, LocalSend biltegikoa ere, hori baita adar honen muina.',
  ),
  AppLocale.fa: (
    maintainer: 'نگهبان LocalFlow',
    author: 'نویسنده LocalSend',
    contribution: 'همه مشارکت‌ها حساب می‌شود، حتی از مخزن LocalSend، چون هسته این انشعاب است.',
  ),
  AppLocale.fi: (
    maintainer: 'LocalFlowin ylläpitäjä',
    author: 'LocalSendin tekijä',
    contribution: 'Jokainen panos lasketaan, myös LocalSend-arkistosta, koska se on tämän haaran ydin.',
  ),
  AppLocale.fr: (
    maintainer: 'Mainteneur de LocalFlow',
    author: 'Auteur de LocalSend',
    contribution: 'Toute contribution est comptée, y compris celle du dépôt LocalSend, car il est le cœur de ce fork.',
  ),
  AppLocale.ga: (
    maintainer: 'Feitheoir LocalFlow',
    author: 'Údar LocalSend',
    contribution: 'Áirítear gach ranníocaíocht, fiú ó thaisclann LocalSend, mar is é croí an fhorc seo é.',
  ),
  AppLocale.gl: (
    maintainer: 'Coidador de LocalFlow',
    author: 'Autor de LocalSend',
    contribution: 'Cóntase toda contribución, mesmo a do repositorio de LocalSend, porque é o núcleo desta bifurcación.',
  ),
  AppLocale.gu: (
    maintainer: 'LocalFlowના જાળવનાર',
    author: 'LocalSendના લેખક',
    contribution: 'દરેક યોગદાન ગણાય છે, LocalSend રિપોઝિટરીનું પણ, કારણ કે તે આ ફોર્કનો મૂળ છે.',
  ),
  AppLocale.he: (
    maintainer: 'המפקח על LocalFlow',
    author: 'המחבר של LocalSend',
    contribution: 'כל תרומה נספרת, גם ממאגר LocalSend, כי הוא הליבה של הפיצול הזה.',
  ),
  AppLocale.hi: (
    maintainer: 'LocalFlow का देखरेखकर्ता',
    author: 'LocalSend के लेखक',
    contribution: 'हर योगदान गिना जाता है, LocalSend रिपॉज़िटरी का भी, क्योंकि वही इस फोर्क का मूल है.',
  ),
  AppLocale.hu: (
    maintainer: 'A LocalFlow gondnoka',
    author: 'A LocalSend szerzője',
    contribution: 'Minden hozzájárulás számít, a LocalSend tárolójából származó is, mert az ennek a forknak a magja.',
  ),
  AppLocale.hy: (
    maintainer: 'LocalFlow-ի հսկիչ',
    author: 'LocalSend-ի հեղինակ',
    contribution: 'Հաշվի է առնվում ամեն ներդրումը, նույնիսկ LocalSend-ի պահոցից, որովհետև այն այս ճյուղի միջուկն է.',
  ),
  AppLocale.id: (
    maintainer: 'Pemelihara LocalFlow',
    author: 'Penulis LocalSend',
    contribution: 'Setiap kontribusi dihitung, termasuk dari repositori LocalSend, karena itu adalah inti dari fork ini.',
  ),
  AppLocale.it: (
    maintainer: 'Curatore di LocalFlow',
    author: 'Autore di LocalSend',
    contribution: 'Si conta ogni contributo, anche quello del repository di LocalSend, perché è il nucleo di questo fork.',
  ),
  AppLocale.ja: (
    maintainer: 'LocalFlow の管理者',
    author: 'LocalSend の作者',
    contribution: 'LocalSend のリポジトリからのものを含め、すべての貢献を数えます。それがこのフォークの中核だからです。',
  ),
  AppLocale.km: (
    maintainer: 'អ្នកមើលថែ LocalFlow',
    author: 'អ្នកនិពន្ធ LocalSend',
    contribution: 'រាប់រាល់ការចូលរួមទាំងអស់ រួមទាំងពីឃ្លាំង LocalSend ព្រោះវាជាស្នូលនៃសាខានេះ។',
  ),
  AppLocale.ko: (
    maintainer: 'LocalFlow 관리자',
    author: 'LocalSend 작성자',
    contribution: 'LocalSend 저장소의 기여를 포함해 모든 기여를 셉니다. 그 저장소가 이 포크의 핵심이기 때문입니다.',
  ),
  AppLocale.ky: (
    maintainer: 'LocalFlow көзөмөлчүсү',
    author: 'LocalSend автору',
    contribution: 'Ар бир салым эсептелет, атүгүл LocalSend репозиторийинен да, анткени ал бул бутактын өзөгү.',
  ),
  AppLocale.lo: (
    maintainer: 'ຜູ້ເບິ່ງແຍງ LocalFlow',
    author: 'ຜູ້ຂຽນ LocalSend',
    contribution: 'ນັບທຸກການປະກອບສ່ວນ, ລວມທັງຈາກຄັງເກັບ LocalSend, ເພາະນັ້ນແມ່ນແກ່ນຂອງສາຂານີ້.',
  ),
  AppLocale.ml: (
    maintainer: 'LocalFlow നോക്കിനടത്തുന്നയാൾ',
    author: 'LocalSend ന്റെ രചയിതാവ്',
    contribution: 'LocalSend ശേഖരത്തിൽ നിന്നുള്ളതുൾപ്പെടെ എല്ലാ സംഭാവനയും കണക്കാക്കുന്നു, കാരണം അതാണ് ഈ ഫോർക്കിന്റെ കാതൽ.',
  ),
  AppLocale.mn: (
    maintainer: 'LocalFlow-ийн харгалзагч',
    author: 'LocalSend-ийн зохиогч',
    contribution: 'LocalSend-ийн агуулахаас ирснийг оролцуулаад бүх хувь нэмрийг тооцно, учир нь тэр энэ салааны цөм юм.',
  ),
  AppLocale.ms: (
    maintainer: 'Penjaga LocalFlow',
    author: 'Pengarang LocalSend',
    contribution: 'Setiap sumbangan dikira, termasuk dari repositori LocalSend, kerana ia adalah teras cabang ini.',
  ),
  AppLocale.ne: (
    maintainer: 'LocalFlow का हेरचाहकर्ता',
    author: 'LocalSend का लेखक',
    contribution: 'हर योगदान गनिन्छ, LocalSend भण्डारको पनि, किनकि त्यही यो फोर्कको मूल हो।',
  ),
  AppLocale.nl: (
    maintainer: 'Beheerder van LocalFlow',
    author: 'Auteur van LocalSend',
    contribution: 'Elke bijdrage telt, ook die uit de LocalSend-repository, want die is de kern van deze fork.',
  ),
  AppLocale.pl: (
    maintainer: 'Opiekun LocalFlow',
    author: 'Autor LocalSend',
    contribution: 'Liczy się każdy wkład, także z repozytorium LocalSend, bo jest ono rdzeniem tego forka.',
  ),
  AppLocale.ptBr: (
    maintainer: 'Mantenedor do LocalFlow',
    author: 'Autor do LocalSend',
    contribution: 'Toda contribuição conta, inclusive a do repositório do LocalSend, porque ele é o núcleo deste fork.',
  ),
  AppLocale.ptPt: (
    maintainer: 'Responsável pelo LocalFlow',
    author: 'Autor do LocalSend',
    contribution: 'Toda a contribuição conta, incluindo a do repositório do LocalSend, porque é o núcleo deste fork.',
  ),
  AppLocale.ro: (
    maintainer: 'Îngrijitorul LocalFlow',
    author: 'Autorul LocalSend',
    contribution: 'Se numără orice contribuție, inclusiv din depozitul LocalSend, pentru că acesta este nucleul acestui fork.',
  ),
  AppLocale.ru: (
    maintainer: 'Смотритель LocalFlow',
    author: 'Автор LocalSend',
    contribution: 'Учитывается весь вклад, даже из репозитория LocalSend, потому что он ядро форка.',
  ),
  AppLocale.si: (
    maintainer: 'LocalFlow බලාගන්නා',
    author: 'LocalSend කතෘ',
    contribution: 'LocalSend ගබඩාවෙන් ආ ඒවා ඇතුළුව සෑම දායකත්වයක්ම ගණන් ගනී, මන්ද එය මෙම ශාඛාවේ හරය වන බැවිනි.',
  ),
  AppLocale.sk: (
    maintainer: 'Správca LocalFlow',
    author: 'Autor LocalSend',
    contribution: 'Počíta sa každý príspevok, aj z repozitára LocalSend, pretože je jadrom tohto forku.',
  ),
  AppLocale.sl: (
    maintainer: 'Skrbnik LocalFlow',
    author: 'Avtor LocalSend',
    contribution: 'Šteje vsak prispevek, tudi iz repozitorija LocalSend, ker je jedro tega forka.',
  ),
  AppLocale.esEs: (
    maintainer: 'Responsable de LocalFlow',
    author: 'Autor de LocalSend',
    contribution: 'Se cuenta toda contribución, también la del repositorio de LocalSend, porque es el núcleo de esta bifurcación.',
  ),
  AppLocale.sr: (
    maintainer: 'Staratelj LocalFlow',
    author: 'Autor LocalSend',
    contribution: 'Računa se svaki doprinos, čak i iz skladišta LocalSend, jer je ono jezgro ovog forka.',
  ),
  AppLocale.srCyrl: (
    maintainer: 'Старатељ LocalFlow',
    author: 'Аутор LocalSend',
    contribution: 'Рачуна се сваки допринос, чак и из складишта LocalSend, јер је оно језгро овог форка.',
  ),
  AppLocale.sv: (
    maintainer: 'Förvaltare av LocalFlow',
    author: 'Författare till LocalSend',
    contribution: 'Varje bidrag räknas, även från LocalSend-arkivet, eftersom det är kärnan i denna förgrening.',
  ),
  AppLocale.ta: (
    maintainer: 'LocalFlow பராமரிப்பாளர்',
    author: 'LocalSend ஆசிரியர்',
    contribution: 'LocalSend களஞ்சியத்தில் இருந்து வந்தவை உட்பட ஒவ்வொரு பங்களிப்பும் கணக்கிடப்படுகிறது, ஏனெனில் அதுவே இந்தப் பிரிவின் உள்ளீடு.',
  ),
  AppLocale.th: (
    maintainer: 'ผู้ดูแล LocalFlow',
    author: 'ผู้เขียน LocalSend',
    contribution: 'นับทุกการมีส่วนร่วม รวมถึงจากที่เก็บของ LocalSend เพราะนั่นคือแกนของฟอร์กนี้',
  ),
  AppLocale.tr: (
    maintainer: 'LocalFlow bakıcısı',
    author: 'LocalSend yazarı',
    contribution: 'LocalSend deposundakiler dahil her katkı sayılır, çünkü o bu çatallamanın çekirdeğidir.',
  ),
  AppLocale.uk: (
    maintainer: 'Доглядач LocalFlow',
    author: 'Автор LocalSend',
    contribution: 'Враховується весь внесок, навіть зі сховища LocalSend, бо воно є ядром цього форка.',
  ),
  AppLocale.ur: (
    maintainer: 'LocalFlow کا نگران',
    author: 'LocalSend کے مصنف',
    contribution: 'ہر تعاون شمار ہوتا ہے، LocalSend کے ذخیرے کا بھی، کیونکہ وہی اس شاخ کا مرکز ہے۔',
  ),
  AppLocale.uz: (
    maintainer: 'LocalFlow qarovchisi',
    author: 'LocalSend muallifi',
    contribution: 'Har bir hissa hisobga olinadi, hatto LocalSend repozitoriysidagi ham, chunki u bu tarmoqning o‘zagi.',
  ),
  AppLocale.vi: (
    maintainer: 'Người trông coi LocalFlow',
    author: 'Tác giả LocalSend',
    contribution: 'Mọi đóng góp đều được tính, kể cả từ kho LocalSend, vì đó là lõi của nhánh này.',
  ),
  AppLocale.filPh: (
    maintainer: 'Tagapag-alaga ng LocalFlow',
    author: 'May-akda ng LocalSend',
    contribution: 'Binibilang ang bawat ambag, pati mula sa repositoryo ng LocalSend, dahil iyon ang ubod ng fork na ito.',
  ),
  AppLocale.zhCn: (
    maintainer: 'LocalFlow 维护者',
    author: 'LocalSend 作者',
    contribution: '每一份贡献都计入，包括来自 LocalSend 仓库的，因为它是这个分支的核心。',
  ),
  AppLocale.zhHk: (
    maintainer: 'LocalFlow 維護者',
    author: 'LocalSend 作者',
    contribution: '每一份貢獻都計算在內，包括來自 LocalSend 倉庫的，因為它是這個分支的核心。',
  ),
  AppLocale.zhTw: (
    maintainer: 'LocalFlow 維護者',
    author: 'LocalSend 作者',
    contribution: '每一份貢獻都算進去，包括來自 LocalSend 儲存庫的，因為它是這個分支的核心。',
  ),
};
