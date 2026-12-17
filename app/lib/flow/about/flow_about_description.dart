import 'package:localsend_app/gen/strings.g.dart';

const flowAboutDescriptionEn =
    'LocalFlow is a specialized fork of LocalSend that offers a deeper level of control over file transfers. It is designed specifically to facilitate the management of a large number of devices and tasks.\n\n'
    'The application is available for Android, macOS, Windows, and Linux.\n\n'
    'On iOS it can be used, but that is not recommended: many core features are unavailable due to sandbox restrictions, so at the moment the LocalSend client is the one to use. A separate version for jailbroken devices will be developed in the future.';

/// About text for the current language. A missing locale falls back to English.
String flowAboutDescriptionFor(AppLocale locale) {
  return _descriptions[locale] ?? flowAboutDescriptionEn;
}

String _three(String first, String second, String third) => '$first\n\n$second\n\n$third';

final _descriptions = <AppLocale, String>{
  AppLocale.en: flowAboutDescriptionEn,
  AppLocale.enIn: flowAboutDescriptionEn,
  AppLocale.ar: _three(
    'LocalFlow هو نسخة متخصصة من LocalSend توفّر مستوى أعمق من التحكم في نقل الملفات. صُمّم خصيصًا لتسهيل إدارة عدد كبير من الأجهزة والمهام.',
    'التطبيق متاح لنظام Android وmacOS وWindows وLinux.',
    'يمكن استخدامه على iOS، لكن ذلك غير مستحسن: العديد من الميزات الأساسية غير متاحة بسبب قيود العزل، لذلك يُنصح في الوقت الحالي باستخدام عميل LocalSend. سيتم تطوير إصدار منفصل للأجهزة المكسورة الحماية في المستقبل.',
  ),
  AppLocale.az: _three(
    'LocalFlow, LocalSend-in ixtisaslaşmış çəngəlidir və fayl ötürülmələri üzərində daha dərin nəzarət təklif edir. O, xüsusilə çox sayda cihazın və tapşırığın idarə olunmasını asanlaşdırmaq üçün hazırlanıb.',
    'Tətbiq Android, macOS, Windows və Linux üçün əlçatandır.',
    'Onu iOS-da istifadə etmək olar, lakin tövsiyə olunmur: qum qutusu məhdudiyyətləri səbəbindən bir çox əsas funksiya əlçatan deyil, ona görə hazırda LocalSend müştərisindən istifadə etmək lazımdır. Gələcəkdə sındırılmış cihazlar üçün ayrıca versiya hazırlanacaq.',
  ),
  AppLocale.be: _three(
    'LocalFlow — гэта спецыялізаваны форк LocalSend, які дае глыбейшы кантроль над перадачай файлаў. Ён створаны спецыяльна, каб спрасціць кіраванне вялікай колькасцю прылад і задач.',
    'Праграма даступная для Android, macOS, Windows і Linux.',
    'Яе можна выкарыстоўваць на iOS, але гэта не рэкамендуецца: многія асноўныя магчымасці недаступныя праз абмежаванні пясочніцы, таму на дадзены момант варта карыстацца кліентам LocalSend. У будучыні будзе распрацавана асобная версія для ўзламаных прылад.',
  ),
  AppLocale.bg: _three(
    'LocalFlow е специализиран форк на LocalSend, който предлага по-дълбоко ниво на контрол върху прехвърлянето на файлове. Създаден е специално, за да улесни управлението на голям брой устройства и задачи.',
    'Приложението е достъпно за Android, macOS, Windows и Linux.',
    'Може да се използва и на iOS, но това не се препоръчва: много основни функции не са налични заради ограниченията на пясъчника, затова в момента трябва да се използва клиентът на LocalSend. В бъдеще ще бъде разработена отделна версия за устройства с джейлбрейк.',
  ),
  AppLocale.bn: _three(
    'LocalFlow হলো LocalSend-এর একটি বিশেষায়িত ফর্ক, যা ফাইল স্থানান্তরের ওপর আরও গভীর নিয়ন্ত্রণ দেয়। এটি বিশেষভাবে তৈরি করা হয়েছে যাতে অনেক ডিভাইস ও কাজ পরিচালনা করা সহজ হয়।',
    'অ্যাপটি Android, macOS, Windows এবং Linux-এর জন্য পাওয়া যায়।',
    'iOS-এ এটি ব্যবহার করা যায়, তবে সুপারিশ করা হয় না: স্যান্ডবক্সের সীমাবদ্ধতার কারণে অনেক মূল সুবিধা পাওয়া যায় না, তাই এই মুহূর্তে LocalSend ক্লায়েন্ট ব্যবহার করাই উচিত। ভবিষ্যতে জেলব্রোক করা ডিভাইসের জন্য আলাদা সংস্করণ তৈরি করা হবে।',
  ),
  AppLocale.ca: _three(
    'LocalFlow és una bifurcació especialitzada de LocalSend que ofereix un nivell més profund de control sobre les transferències de fitxers. Està dissenyat específicament per facilitar la gestió d’un gran nombre de dispositius i tasques.',
    'L’aplicació està disponible per a Android, macOS, Windows i Linux.',
    'Es pot fer servir a iOS, però no es recomana: moltes funcions essencials no estan disponibles a causa de les restriccions de l’entorn aïllat, així que de moment cal fer servir el client de LocalSend. En el futur es desenvoluparà una versió separada per a dispositius amb jailbreak.',
  ),
  AppLocale.cs: _three(
    'LocalFlow je specializovaný fork LocalSend, který nabízí hlubší kontrolu nad přenosem souborů. Je navržen právě proto, aby usnadnil správu velkého počtu zařízení a úloh.',
    'Aplikace je dostupná pro Android, macOS, Windows a Linux.',
    'Na iOS ji použít lze, ale nedoporučuje se to: mnoho základních funkcí není dostupných kvůli omezením sandboxu, a proto se v tuto chvíli má používat klient LocalSend. V budoucnu bude vyvinuta samostatná verze pro zařízení s jailbreakem.',
  ),
  AppLocale.da: _three(
    'LocalFlow er en specialiseret forgrening af LocalSend, som giver dybere kontrol over filoverførsler. Den er lavet specielt for at gøre det lettere at håndtere et stort antal enheder og opgaver.',
    'Appen findes til Android, macOS, Windows og Linux.',
    'Den kan bruges på iOS, men det anbefales ikke: mange centrale funktioner er ikke tilgængelige på grund af sandbox-begrænsninger, så i øjeblikket er det LocalSend-klienten, der skal bruges. En særskilt version til jailbreakede enheder bliver udviklet i fremtiden.',
  ),
  AppLocale.de: _three(
    'LocalFlow ist eine spezialisierte Abspaltung von LocalSend und bietet eine tiefere Kontrolle über Dateiübertragungen. Sie ist eigens dafür gedacht, die Verwaltung einer großen Zahl von Geräten und Aufgaben zu erleichtern.',
    'Die Anwendung ist für Android, macOS, Windows und Linux verfügbar.',
    'Auf iOS lässt sie sich verwenden, das wird aber nicht empfohlen: viele Kernfunktionen sind wegen der Sandbox-Beschränkungen nicht verfügbar, deshalb sollte derzeit der LocalSend-Client verwendet werden. Eine eigene Version für Geräte mit Jailbreak wird später entwickelt.',
  ),
  AppLocale.el: _three(
    'Το LocalFlow είναι μια εξειδικευμένη διακλάδωση του LocalSend που προσφέρει βαθύτερο έλεγχο στις μεταφορές αρχείων. Σχεδιάστηκε ειδικά για να διευκολύνει τη διαχείριση μεγάλου αριθμού συσκευών και εργασιών.',
    'Η εφαρμογή είναι διαθέσιμη για Android, macOS, Windows και Linux.',
    'Μπορεί να χρησιμοποιηθεί σε iOS, αλλά δεν συνιστάται: πολλές βασικές λειτουργίες δεν είναι διαθέσιμες λόγω των περιορισμών του sandbox, γι’ αυτό προς το παρόν πρέπει να χρησιμοποιείται το πρόγραμμα LocalSend. Στο μέλλον θα αναπτυχθεί ξεχωριστή έκδοση για συσκευές με jailbreak.',
  ),
  AppLocale.et: _three(
    'LocalFlow on LocalSendi spetsialiseeritud haru, mis annab failiedastuste üle sügavama kontrolli. See on loodud just selleks, et hõlbustada suure hulga seadmete ja ülesannete haldamist.',
    'Rakendus on saadaval Androidile, macOS-ile, Windowsile ja Linuxile.',
    'Seda saab kasutada ka iOS-is, kuid seda ei soovitata: paljud põhifunktsioonid pole liivakasti piirangute tõttu saadaval, seepärast tuleb praegu kasutada LocalSendi klienti. Tulevikus töötatakse välja eraldi versioon muudetud süsteemiga seadmetele.',
  ),
  AppLocale.eu: _three(
    'LocalFlow LocalSend-en adar espezializatua da, eta fitxategi-transferentzien gaineko kontrol sakonagoa eskaintzen du. Gailu eta zeregin asko kudeatzea errazteko diseinatu da bereziki.',
    'Aplikazioa Android, macOS, Windows eta Linuxerako dago eskuragarri.',
    'iOS-en erabil daiteke, baina ez da gomendatzen: oinarrizko funtzio asko ez daude erabilgarri sandbox-aren mugen ondorioz, beraz oraingoz LocalSend bezeroa erabili behar da. Etorkizunean jailbreak egindako gailuetarako bertsio bereizi bat garatuko da.',
  ),
  AppLocale.fa: _three(
    'LocalFlow یک انشعاب تخصصی از LocalSend است که کنترل عمیق‌تری بر انتقال فایل‌ها فراهم می‌کند. این برنامه به‌طور خاص برای آسان کردن مدیریت تعداد زیادی دستگاه و وظیفه طراحی شده است.',
    'این برنامه برای Android، macOS، Windows و Linux در دسترس است.',
    'می‌توان آن را در iOS هم استفاده کرد، اما توصیه نمی‌شود: بسیاری از قابلیت‌های اصلی به دلیل محدودیت‌های جعبه شنی در دسترس نیستند، بنابراین در حال حاضر باید از کارخواه LocalSend استفاده کرد. در آینده نسخه جداگانه‌ای برای دستگاه‌های جیلبریک‌شده ساخته خواهد شد.',
  ),
  AppLocale.fi: _three(
    'LocalFlow on LocalSendin erikoistunut haarautuma, joka antaa tiedostosiirtoihin syvemmän hallinnan. Se on tehty nimenomaan helpottamaan suuren laite- ja tehtävämäärän hallintaa.',
    'Sovellus on saatavilla Androidille, macOS:lle, Windowsille ja Linuxille.',
    'Sitä voi käyttää iOS:ssä, mutta sitä ei suositella: monet keskeiset ominaisuudet eivät ole käytettävissä hiekkalaatikon rajoitusten vuoksi, joten tällä hetkellä on käytettävä LocalSend-asiakasohjelmaa. Jailbreakatuille laitteille kehitetään myöhemmin erillinen versio.',
  ),
  AppLocale.fr: _three(
    'LocalFlow est un fork spécialisé de LocalSend qui offre un contrôle plus poussé des transferts de fichiers. Il est conçu expressément pour faciliter la gestion d’un grand nombre d’appareils et de tâches.',
    'L’application est disponible pour Android, macOS, Windows et Linux.',
    'Elle peut être utilisée sur iOS, mais ce n’est pas recommandé : de nombreuses fonctions essentielles sont indisponibles à cause des restrictions du bac à sable, c’est pourquoi il faut pour le moment utiliser le client LocalSend. Une version distincte pour les appareils jailbreakés sera développée plus tard.',
  ),
  AppLocale.ga: _three(
    'Is forc speisialaithe de LocalSend é LocalFlow a thugann smacht níos doimhne ar aistrithe comhad. Dearadh é d’aon turas chun bainistiú líon mór gléasanna agus tascanna a éascú.',
    'Tá an feidhmchlár ar fáil do Android, macOS, Windows agus Linux.',
    'Is féidir é a úsáid ar iOS, ach ní mholtar é: níl go leor de na gnéithe lárnacha ar fáil de bharr srianta an bhosca gainimh, mar sin faoi láthair is é cliant LocalSend is ceart a úsáid. Forbrófar leagan ar leith do ghléasanna jailbreak sa todhchaí.',
  ),
  AppLocale.gl: _three(
    'LocalFlow é unha bifurcación especializada de LocalSend que ofrece un control máis fondo sobre as transferencias de ficheiros. Está deseñado especificamente para facilitar a xestión dun gran número de dispositivos e tarefas.',
    'A aplicación está dispoñible para Android, macOS, Windows e Linux.',
    'Pódese usar en iOS, pero non se recomenda: moitas funcións esenciais non están dispoñibles polas restricións do illamento, así que neste momento hai que usar o cliente de LocalSend. No futuro desenvolverase unha versión á parte para dispositivos con jailbreak.',
  ),
  AppLocale.gu: _three(
    'LocalFlow એ LocalSendનો વિશેષ ફોર્ક છે, જે ફાઇલ ટ્રાન્સફર પર વધુ ઊંડું નિયંત્રણ આપે છે. તે ખાસ કરીને મોટી સંખ્યામાં ઉપકરણો અને કાર્યોનું સંચાલન સરળ બનાવવા માટે બનાવાયું છે.',
    'આ એપ Android, macOS, Windows અને Linux માટે ઉપલબ્ધ છે.',
    'iOS પર તેનો ઉપયોગ થઈ શકે, પણ તેની ભલામણ નથી: સેન્ડબોક્સના નિયંત્રણોને કારણે ઘણી મુખ્ય સુવિધાઓ ઉપલબ્ધ નથી, તેથી અત્યારે LocalSend ક્લાયન્ટ વાપરવું જોઈએ. ભવિષ્યમાં જેલબ્રેક કરેલા ઉપકરણો માટે અલગ આવૃત્તિ વિકસાવાશે.',
  ),
  AppLocale.he: _three(
    'LocalFlow הוא פיצול מתמחה של LocalSend שמציע שליטה עמוקה יותר בהעברות קבצים. הוא תוכנן במיוחד כדי להקל על ניהול מספר גדול של מכשירים ומשימות.',
    'היישום זמין ל-Android, ל-macOS, ל-Windows ול-Linux.',
    'אפשר להשתמש בו ב-iOS, אך זה לא מומלץ: תכונות ליבה רבות אינן זמינות בגלל מגבלות ארגז החול, ולכן כרגע יש להשתמש בלקוח LocalSend. בעתיד תפותח גרסה נפרדת למכשירים עם jailbreak.',
  ),
  AppLocale.hi: _three(
    'LocalFlow, LocalSend का एक विशेष फोर्क है जो फ़ाइल स्थानांतरण पर अधिक गहरा नियंत्रण देता है। इसे खास तौर पर बड़ी संख्या में डिवाइस और कार्यों के प्रबंधन को आसान बनाने के लिए बनाया गया है।',
    'यह ऐप Android, macOS, Windows और Linux के लिए उपलब्ध है।',
    'इसे iOS पर इस्तेमाल किया जा सकता है, लेकिन इसकी सलाह नहीं दी जाती: सैंडबॉक्स की सीमाओं के कारण कई मुख्य सुविधाएँ उपलब्ध नहीं हैं, इसलिए इस समय LocalSend क्लाइंट का ही उपयोग करना चाहिए। भविष्य में जेलब्रेक किए गए डिवाइसों के लिए अलग संस्करण बनाया जाएगा।',
  ),
  AppLocale.hu: _three(
    'A LocalFlow a LocalSend specializált elágazása, amely mélyebb irányítást ad a fájlátvitelek felett. Kifejezetten arra készült, hogy megkönnyítse nagyszámú eszköz és feladat kezelését.',
    'Az alkalmazás Androidra, macOS-re, Windowsra és Linuxra érhető el.',
    'iOS-en is használható, de ez nem ajánlott: a homokozó korlátai miatt sok alapfunkció nem érhető el, ezért jelenleg a LocalSend klienst kell használni. A jövőben külön változat készül a jailbreakelt eszközökre.',
  ),
  AppLocale.hy: _three(
    'LocalFlow-ը LocalSend-ի մասնագիտացված ճյուղավորում է, որը ֆայլերի փոխանցման ավելի խոր վերահսկողություն է տալիս։ Այն ստեղծվել է հատուկ մեծ թվով սարքերի և առաջադրանքների կառավարումը հեշտացնելու համար։',
    'Հավելվածը հասանելի է Android-ի, macOS-ի, Windows-ի և Linux-ի համար։',
    'Այն կարելի է օգտագործել iOS-ում, բայց դա խորհուրդ չի տրվում. ավազատուփի սահմանափակումների պատճառով հիմնական հնարավորություններից շատերը հասանելի չեն, ուստի այս պահին պետք է օգտագործել LocalSend-ի հաճախորդը։ Ապագայում կմշակվի առանձին տարբերակ jailbreak արված սարքերի համար։',
  ),
  AppLocale.id: _three(
    'LocalFlow adalah fork khusus dari LocalSend yang memberi kendali lebih dalam atas transfer berkas. Aplikasi ini dirancang khusus untuk memudahkan pengelolaan sejumlah besar perangkat dan tugas.',
    'Aplikasi ini tersedia untuk Android, macOS, Windows, dan Linux.',
    'Aplikasi ini dapat digunakan di iOS, tetapi tidak disarankan: banyak fitur inti tidak tersedia karena batasan sandbox, jadi saat ini klien LocalSend yang sebaiknya digunakan. Versi terpisah untuk perangkat yang di-jailbreak akan dikembangkan di masa depan.',
  ),
  AppLocale.it: _three(
    'LocalFlow è un fork specializzato di LocalSend che offre un controllo più profondo sui trasferimenti di file. È pensato appositamente per facilitare la gestione di un gran numero di dispositivi e attività.',
    'L’applicazione è disponibile per Android, macOS, Windows e Linux.',
    'Si può usare su iOS, ma non è consigliato: molte funzioni essenziali non sono disponibili a causa dei limiti della sandbox, perciò al momento va usato il client LocalSend. In futuro sarà sviluppata una versione separata per i dispositivi con jailbreak.',
  ),
  AppLocale.ja: _three(
    'LocalFlow は LocalSend の専門的なフォークで、ファイル転送をより細かく制御できます。多数の機器と作業を管理しやすくするために作られています。',
    'このアプリは Android、macOS、Windows、Linux で利用できます。',
    'iOS でも使えますが、推奨しません。サンドボックスの制限により中核となる機能の多くが使えないため、現時点では LocalSend クライアントを使ってください。脱獄した端末向けの別版は、今後開発する予定です。',
  ),
  AppLocale.km: _three(
    'LocalFlow គឺជាសាខាឯកទេសរបស់ LocalSend ដែលផ្តល់ការគ្រប់គ្រងកាន់តែស៊ីជម្រៅលើការផ្ទេរឯកសារ។ វាត្រូវបានរចនាឡើងជាពិសេស ដើម្បីសម្រួលការគ្រប់គ្រងឧបករណ៍ និងកិច្ចការជាច្រើន។',
    'កម្មវិធីនេះមានសម្រាប់ Android, macOS, Windows និង Linux។',
    'វាអាចប្រើនៅលើ iOS បាន ប៉ុន្តែមិនត្រូវបានណែនាំទេ៖ មុខងារស្នូលជាច្រើនមិនអាចប្រើបាន ដោយសារការកម្រិតរបស់ sandbox ដូច្នេះនៅពេលនេះត្រូវប្រើកម្មវិធីភ្ញៀវ LocalSend។ កំណែដាច់ដោយឡែកសម្រាប់ឧបករណ៍ដែលបាន jailbreak នឹងត្រូវបានបង្កើតនៅពេលអនាគត។',
  ),
  AppLocale.ko: _three(
    'LocalFlow는 LocalSend의 전문화된 포크로, 파일 전송을 더 깊게 제어할 수 있습니다. 많은 기기와 작업을 관리하기 쉽도록 특별히 만들어졌습니다.',
    '이 앱은 Android, macOS, Windows, Linux에서 사용할 수 있습니다.',
    'iOS에서도 사용할 수는 있지만 권하지 않습니다. 샌드박스 제한 때문에 핵심 기능의 많은 부분을 쓸 수 없으므로, 현재는 LocalSend 클라이언트를 사용해야 합니다. 탈옥한 기기를 위한 별도 버전은 나중에 개발될 예정입니다.',
  ),
  AppLocale.ky: _three(
    'LocalFlow — бул LocalSendдин адистештирилген бутагы. Ал файл өткөрүүнү тереңирээк көзөмөлдөөгө мүмкүнчүлүк берет. Көп сандагы түзмөктөрдү жана тапшырмаларды башкарууну жеңилдетүү үчүн атайын жасалган.',
    'Колдонмо Android, macOS, Windows жана Linux үчүн жеткиликтүү.',
    'Аны iOSто колдонсо болот, бирок бул сунушталбайт: кум кутусунун чектөөлөрүнөн улам көптөгөн негизги мүмкүнчүлүктөр жеткиликсиз, ошондуктан азырынча LocalSend кардарын колдонуу керек. Келечекте жайлбрейк жасалган түзмөктөр үчүн өзүнчө версия иштелип чыгат.',
  ),
  AppLocale.lo: _three(
    'LocalFlow ເປັນສາຂາສະເພາະຂອງ LocalSend ທີ່ໃຫ້ການຄວບຄຸມການໂອນໄຟລ໌ໄດ້ເລິກເຊິ່ງຂຶ້ນ. ມັນຖືກອອກແບບມາໂດຍສະເພາະເພື່ອໃຫ້ຈັດການອຸປະກອນ ແລະ ວຽກຈຳນວນຫຼາຍໄດ້ງ່າຍຂຶ້ນ.',
    'ແອັບນີ້ມີໃຫ້ໃຊ້ສຳລັບ Android, macOS, Windows ແລະ Linux.',
    'ສາມາດໃຊ້ໃນ iOS ໄດ້, ແຕ່ບໍ່ແນະນຳ: ຟັງຊັນຫຼັກຫຼາຍຢ່າງບໍ່ສາມາດໃຊ້ໄດ້ ເນື່ອງຈາກຂໍ້ຈຳກັດຂອງ sandbox, ສະນັ້ນໃນຕອນນີ້ຕ້ອງໃຊ້ໂປຣແກຣມລູກຂ່າຍ LocalSend. ເວີຊັນແຍກສຳລັບອຸປະກອນທີ່ jailbreak ຈະຖືກພັດທະນາໃນອະນາຄົດ.',
  ),
  AppLocale.ml: _three(
    'LocalFlow, LocalSend-ന്റെ ഒരു പ്രത്യേക ഫോർക്കാണ്. ഫയൽ കൈമാറ്റത്തിൽ കൂടുതൽ ആഴത്തിലുള്ള നിയന്ത്രണം ഇത് നൽകുന്നു. ധാരാളം ഉപകരണങ്ങളും ജോലികളും കൈകാര്യം ചെയ്യുന്നത് എളുപ്പമാക്കാൻ ഇത് പ്രത്യേകം രൂപകൽപ്പന ചെയ്തതാണ്.',
    'ഈ ആപ്പ് Android, macOS, Windows, Linux എന്നിവയിൽ ലഭ്യമാണ്.',
    'iOS-ൽ ഉപയോഗിക്കാം, പക്ഷേ ശുപാർശ ചെയ്യുന്നില്ല: സാൻഡ്‌ബോക്സ് നിയന്ത്രണങ്ങൾ കാരണം പല പ്രധാന സവിശേഷതകളും ലഭ്യമല്ല, അതിനാൽ ഇപ്പോൾ LocalSend ക്ലയന്റ് ഉപയോഗിക്കണം. ജയിൽബ്രേക്ക് ചെയ്ത ഉപകരണങ്ങൾക്കായി പ്രത്യേക പതിപ്പ് ഭാവിയിൽ വികസിപ്പിക്കും.',
  ),
  AppLocale.mn: _three(
    'LocalFlow нь LocalSend-ийн мэргэшсэн салаа бөгөөд файлын дамжуулалтыг илүү гүн хянах боломж олгоно. Олон төхөөрөмж, даалгаврыг удирдахад хялбар болгохын тулд тусгайлан бүтээгдсэн.',
    'Энэ апп Android, macOS, Windows, Linux дээр байдаг.',
    'iOS дээр ашиглаж болно, гэхдээ зөвлөдөггүй: элсэн хайрцгийн хязгаараас болж олон үндсэн боломж байхгүй, тиймээс одоогоор LocalSend клиентийг ашиглах хэрэгтэй. Jailbreak хийсэн төхөөрөмжид зориулсан тусдаа хувилбарыг ирээдүйд хөгжүүлнэ.',
  ),
  AppLocale.ms: _three(
    'LocalFlow ialah cabang khusus LocalSend yang menawarkan kawalan lebih mendalam terhadap pemindahan fail. Ia direka khas untuk memudahkan pengurusan sejumlah besar peranti dan tugasan.',
    'Aplikasi ini tersedia untuk Android, macOS, Windows dan Linux.',
    'Ia boleh digunakan pada iOS, tetapi tidak disyorkan: banyak ciri teras tidak tersedia kerana sekatan kotak pasir, jadi buat masa ini klien LocalSend yang patut digunakan. Versi berasingan untuk peranti yang di-jailbreak akan dibangunkan pada masa hadapan.',
  ),
  AppLocale.ne: _three(
    'LocalFlow, LocalSend को एक विशेष फोर्क हो जसले फाइल स्थानान्तरणमा अझ गहिरो नियन्त्रण दिन्छ। यो ठूलो सङ्ख्यामा उपकरण र कार्यहरूको व्यवस्थापन सजिलो बनाउन विशेष रूपमा बनाइएको हो।',
    'यो एप Android, macOS, Windows र Linux का लागि उपलब्ध छ।',
    'iOS मा प्रयोग गर्न सकिन्छ, तर सिफारिस गरिँदैन: स्यान्डबक्सका सीमाका कारण धेरै मुख्य सुविधाहरू उपलब्ध छैनन्, त्यसैले अहिले LocalSend क्लाइन्ट प्रयोग गर्नुपर्छ। भविष्यमा जेलब्रेक गरिएका उपकरणका लागि छुट्टै संस्करण बनाइनेछ।',
  ),
  AppLocale.nl: _three(
    'LocalFlow is een gespecialiseerde fork van LocalSend die een diepere controle over bestandsoverdrachten biedt. Hij is speciaal gemaakt om het beheer van een groot aantal apparaten en taken te vergemakkelijken.',
    'De app is beschikbaar voor Android, macOS, Windows en Linux.',
    'Hij kan op iOS worden gebruikt, maar dat wordt afgeraden: veel kernfuncties zijn niet beschikbaar door de beperkingen van de sandbox, dus op dit moment moet de LocalSend-client worden gebruikt. Een aparte versie voor apparaten met een jailbreak wordt later ontwikkeld.',
  ),
  AppLocale.pl: _three(
    'LocalFlow to wyspecjalizowany fork LocalSend, który daje głębszą kontrolę nad przesyłaniem plików. Został stworzony specjalnie po to, aby ułatwić zarządzanie dużą liczbą urządzeń i zadań.',
    'Aplikacja jest dostępna dla Android, macOS, Windows i Linux.',
    'Można jej używać na iOS, ale nie jest to zalecane: wiele podstawowych funkcji jest niedostępnych z powodu ograniczeń piaskownicy, dlatego w tej chwili należy korzystać z klienta LocalSend. Osobna wersja dla urządzeń z jailbreakiem zostanie opracowana w przyszłości.',
  ),
  AppLocale.ptBr: _three(
    'O LocalFlow é um fork especializado do LocalSend que oferece um controle mais profundo das transferências de arquivos. Ele foi feito especificamente para facilitar a gestão de um grande número de dispositivos e tarefas.',
    'O aplicativo está disponível para Android, macOS, Windows e Linux.',
    'Pode ser usado no iOS, mas isso não é recomendado: muitos recursos essenciais ficam indisponíveis por causa das restrições do sandbox, por isso no momento deve-se usar o cliente LocalSend. Uma versão separada para dispositivos com jailbreak será desenvolvida no futuro.',
  ),
  AppLocale.ptPt: _three(
    'O LocalFlow é uma bifurcação especializada do LocalSend que oferece um controlo mais profundo das transferências de ficheiros. Foi concebido especificamente para facilitar a gestão de um grande número de dispositivos e tarefas.',
    'A aplicação está disponível para Android, macOS, Windows e Linux.',
    'Pode ser usada no iOS, mas isso não é recomendado: muitas funcionalidades essenciais ficam indisponíveis devido às restrições da sandbox, por isso de momento deve usar-se o cliente LocalSend. Uma versão separada para dispositivos com jailbreak será desenvolvida no futuro.',
  ),
  AppLocale.ro: _three(
    'LocalFlow este un fork specializat al LocalSend, care oferă un control mai profund asupra transferurilor de fișiere. Este conceput anume pentru a ușura gestionarea unui număr mare de dispozitive și sarcini.',
    'Aplicația este disponibilă pentru Android, macOS, Windows și Linux.',
    'Poate fi folosită pe iOS, dar nu este recomandat: multe funcții de bază nu sunt disponibile din cauza restricțiilor sandbox-ului, așa că în acest moment trebuie folosit clientul LocalSend. O versiune separată pentru dispozitivele cu jailbreak va fi dezvoltată în viitor.',
  ),
  AppLocale.ru: _three(
    'LocalFlow — это специализированный форк LocalSend, который даёт более глубокий контроль над передачей файлов. Он создан специально, чтобы упростить управление большим числом устройств и задач.',
    'Приложение доступно для Android, macOS, Windows и Linux.',
    'На iOS им можно пользоваться, но это не рекомендуется: из-за ограничений песочницы недоступны многие основные возможности, поэтому на данный момент следует использовать клиент LocalSend. Отдельная версия для устройств с джейлбрейком будет разработана в будущем.',
  ),
  AppLocale.si: _three(
    'LocalFlow යනු LocalSend හි විශේෂිත ශාඛාවකි. එය ගොනු මාරු කිරීම් මත වඩා ගැඹුරු පාලනයක් ලබා දෙයි. උපාංග සහ කාර්ය විශාල සංඛ්‍යාවක් කළමනාකරණය කිරීම පහසු කිරීම සඳහා එය විශේෂයෙන් නිර්මාණය කර ඇත.',
    'මෙම යෙදුම Android, macOS, Windows සහ Linux සඳහා ලබා ගත හැක.',
    'iOS මත එය භාවිතා කළ හැක, නමුත් එය නිර්දේශ නොකෙරේ: sandbox සීමාවන් නිසා බොහෝ මූලික විශේෂාංග ලබා ගත නොහැක, එබැවින් මේ මොහොතේ LocalSend සේවාලාභියා භාවිත කළ යුතුය. jailbreak කළ උපාංග සඳහා වෙනම අනුවාදයක් අනාගතයේ සංවර්ධනය කෙරේ.',
  ),
  AppLocale.sk: _three(
    'LocalFlow je špecializovaný fork LocalSend, ktorý ponúka hlbšiu kontrolu nad prenosom súborov. Je navrhnutý práve na to, aby uľahčil správu veľkého počtu zariadení a úloh.',
    'Aplikácia je dostupná pre Android, macOS, Windows a Linux.',
    'Na iOS sa dá použiť, ale neodporúča sa to: mnohé základné funkcie nie sú dostupné kvôli obmedzeniam sandboxu, preto sa momentálne má používať klient LocalSend. V budúcnosti bude vyvinutá samostatná verzia pre zariadenia s jailbreakom.',
  ),
  AppLocale.sl: _three(
    'LocalFlow je specializiran fork LocalSend, ki omogoča globlji nadzor nad prenosi datotek. Zasnovan je posebej zato, da olajša upravljanje velikega števila naprav in opravil.',
    'Aplikacija je na voljo za Android, macOS, Windows in Linux.',
    'Na iOS jo je mogoče uporabljati, vendar to ni priporočljivo: veliko osnovnih funkcij ni na voljo zaradi omejitev peskovnika, zato je trenutno treba uporabljati odjemalec LocalSend. V prihodnosti bo razvita ločena različica za naprave z jailbreakom.',
  ),
  AppLocale.esEs: _three(
    'LocalFlow es una bifurcación especializada de LocalSend que ofrece un control más profundo de las transferencias de archivos. Está diseñada específicamente para facilitar la gestión de un gran número de dispositivos y tareas.',
    'La aplicación está disponible para Android, macOS, Windows y Linux.',
    'Se puede usar en iOS, pero no se recomienda: muchas funciones esenciales no están disponibles por las restricciones del aislamiento, así que por el momento hay que usar el cliente de LocalSend. En el futuro se desarrollará una versión aparte para dispositivos con jailbreak.',
  ),
  AppLocale.sr: _three(
    'LocalFlow je specijalizovani fork LocalSend-a koji daje dublju kontrolu nad prenosom datoteka. Napravljen je posebno da olakša upravljanje velikim brojem uređaja i zadataka.',
    'Aplikacija je dostupna za Android, macOS, Windows i Linux.',
    'Može se koristiti na iOS-u, ali to se ne preporučuje: mnoge osnovne mogućnosti nisu dostupne zbog ograničenja sandbox-a, zato trenutno treba koristiti klijent LocalSend. Posebna verzija za uređaje sa jailbreak-om biće razvijena u budućnosti.',
  ),
  AppLocale.srCyrl: _three(
    'LocalFlow је специјализовани форк LocalSend-а који даје дубљу контролу над преносом датотека. Направљен је посебно да олакша управљање великим бројем уређаја и задатака.',
    'Апликација је доступна за Android, macOS, Windows и Linux.',
    'Може се користити на iOS-у, али то се не препоручује: многе основне могућности нису доступне због ограничења sandbox-а, зато тренутно треба користити клијент LocalSend. Посебна верзија за уређаје са jailbreak-ом биће развијена у будућности.',
  ),
  AppLocale.sv: _three(
    'LocalFlow är en specialiserad förgrening av LocalSend som ger djupare kontroll över filöverföringar. Den är gjord särskilt för att underlätta hanteringen av ett stort antal enheter och uppgifter.',
    'Appen finns för Android, macOS, Windows och Linux.',
    'Den kan användas på iOS, men det rekommenderas inte: många centrala funktioner är otillgängliga på grund av sandlådans begränsningar, så för tillfället ska LocalSend-klienten användas. En separat version för jailbreakade enheter kommer att utvecklas i framtiden.',
  ),
  AppLocale.ta: _three(
    'LocalFlow என்பது LocalSend-இன் சிறப்புப் பிரிவாகும். கோப்பு பரிமாற்றத்தின் மீது ஆழமான கட்டுப்பாட்டை இது தருகிறது. அதிக எண்ணிக்கையிலான சாதனங்களையும் பணிகளையும் நிர்வகிப்பதை எளிதாக்க இது சிறப்பாக வடிவமைக்கப்பட்டுள்ளது.',
    'இந்தச் செயலி Android, macOS, Windows, Linux ஆகியவற்றில் கிடைக்கிறது.',
    'iOS-இல் இதைப் பயன்படுத்தலாம், ஆனால் பரிந்துரைக்கப்படவில்லை: sandbox கட்டுப்பாடுகள் காரணமாக பல முக்கிய அம்சங்கள் கிடைக்காது, எனவே தற்போது LocalSend கிளையண்டையே பயன்படுத்த வேண்டும். jailbreak செய்யப்பட்ட சாதனங்களுக்கான தனிப் பதிப்பு எதிர்காலத்தில் உருவாக்கப்படும்.',
  ),
  AppLocale.th: _three(
    'LocalFlow เป็นฟอร์กเฉพาะทางของ LocalSend ที่ให้การควบคุมการถ่ายโอนไฟล์ได้ลึกขึ้น ออกแบบมาโดยเฉพาะเพื่อให้จัดการอุปกรณ์และงานจำนวนมากได้ง่ายขึ้น',
    'แอปนี้ใช้ได้บน Android, macOS, Windows และ Linux',
    'สามารถใช้บน iOS ได้ แต่ไม่แนะนำ เพราะข้อจำกัดของแซนด์บ็อกซ์ทำให้ฟีเจอร์หลักหลายอย่างใช้ไม่ได้ ดังนั้นขณะนี้ควรใช้ไคลเอนต์ LocalSend เวอร์ชันแยกสำหรับอุปกรณ์ที่เจลเบรกจะพัฒนาในอนาคต',
  ),
  AppLocale.tr: _three(
    'LocalFlow, dosya aktarımları üzerinde daha derin bir denetim sunan, LocalSend’in özelleşmiş bir çatallamasıdır. Çok sayıda aygıtı ve görevi yönetmeyi kolaylaştırmak için özel olarak tasarlanmıştır.',
    'Uygulama Android, macOS, Windows ve Linux için kullanılabilir.',
    'iOS’ta da kullanılabilir, ancak bu önerilmez: korumalı alan kısıtlamaları nedeniyle birçok temel özellik kullanılamaz, bu yüzden şu anda LocalSend istemcisi kullanılmalıdır. Jailbreak yapılmış aygıtlar için ayrı bir sürüm ileride geliştirilecektir.',
  ),
  AppLocale.uk: _three(
    'LocalFlow — це спеціалізований форк LocalSend, який дає глибший контроль над передаванням файлів. Його створено спеціально, щоб спростити керування великою кількістю пристроїв і завдань.',
    'Застосунок доступний для Android, macOS, Windows і Linux.',
    'На iOS ним можна користуватися, але це не рекомендовано: через обмеження пісочниці недоступні багато основних можливостей, тому наразі слід використовувати клієнт LocalSend. Окрема версія для пристроїв із джейлбрейком буде розроблена в майбутньому.',
  ),
  AppLocale.ur: _three(
    'LocalFlow، LocalSend کی ایک خصوصی شاخ ہے جو فائل کی منتقلی پر گہرا کنٹرول دیتی ہے۔ اسے خاص طور پر بڑی تعداد میں آلات اور کاموں کے انتظام کو آسان بنانے کے لیے بنایا گیا ہے۔',
    'یہ ایپ Android، macOS، Windows اور Linux کے لیے دستیاب ہے۔',
    'اسے iOS پر استعمال کیا جا سکتا ہے، مگر اس کی سفارش نہیں کی جاتی: سینڈ باکس کی پابندیوں کی وجہ سے بہت سی بنیادی خصوصیات دستیاب نہیں ہیں، اس لیے اس وقت LocalSend کلائنٹ ہی استعمال کرنا چاہیے۔ جیل بریک کیے ہوئے آلات کے لیے الگ ورژن مستقبل میں تیار کیا جائے گا۔',
  ),
  AppLocale.uz: _three(
    'LocalFlow — bu LocalSendning ixtisoslashgan tarmog‘i bo‘lib, fayl uzatish ustidan chuqurroq nazorat beradi. U ko‘p sonli qurilmalar va vazifalarni boshqarishni osonlashtirish uchun maxsus yaratilgan.',
    'Ilova Android, macOS, Windows va Linux uchun mavjud.',
    'Uni iOS’da ishlatish mumkin, lekin bu tavsiya etilmaydi: sandbox cheklovlari tufayli ko‘plab asosiy imkoniyatlar mavjud emas, shuning uchun hozircha LocalSend mijozidan foydalanish kerak. Jailbreak qilingan qurilmalar uchun alohida versiya kelajakda ishlab chiqiladi.',
  ),
  AppLocale.vi: _three(
    'LocalFlow là một nhánh chuyên biệt của LocalSend, cho phép kiểm soát sâu hơn việc truyền tệp. Ứng dụng được thiết kế riêng để việc quản lý số lượng lớn thiết bị và tác vụ trở nên dễ dàng hơn.',
    'Ứng dụng có trên Android, macOS, Windows và Linux.',
    'Có thể dùng trên iOS, nhưng không được khuyến nghị: nhiều tính năng cốt lõi không dùng được vì giới hạn của hộp cát, nên hiện tại phải dùng ứng dụng khách LocalSend. Một phiên bản riêng cho thiết bị đã jailbreak sẽ được phát triển trong tương lai.',
  ),
  AppLocale.filPh: _three(
    'Ang LocalFlow ay isang espesyal na fork ng LocalSend na nagbibigay ng mas malalim na kontrol sa paglilipat ng mga file. Dinisenyo ito nang partikular para mapadali ang pamamahala ng maraming device at gawain.',
    'Available ang app para sa Android, macOS, Windows, at Linux.',
    'Magagamit ito sa iOS, ngunit hindi ito inirerekomenda: maraming pangunahing tampok ang hindi magagamit dahil sa mga paghihigpit ng sandbox, kaya sa ngayon ang kliyente ng LocalSend ang dapat gamitin. Isang hiwalay na bersyon para sa mga naka-jailbreak na device ang bubuuin sa hinaharap.',
  ),
  AppLocale.zhCn: _three(
    'LocalFlow 是 LocalSend 的专用分支，对文件传输提供更深一层的控制。它专为便于管理大量设备和任务而设计。',
    '本应用可用于 Android、macOS、Windows 和 Linux。',
    '也可以在 iOS 上使用，但不建议这样做：由于沙盒限制，许多核心功能不可用，因此目前应使用 LocalSend 客户端。面向已越狱设备的单独版本将在日后开发。',
  ),
  AppLocale.zhHk: _three(
    'LocalFlow 是 LocalSend 的專用分支，對檔案傳輸提供更深一層的控制。它專為方便管理大量裝置和任務而設計。',
    '本應用可用於 Android、macOS、Windows 和 Linux。',
    '也可以在 iOS 上使用，但不建議這樣做：由於沙盒限制，許多核心功能無法使用，因此目前應使用 LocalSend 用戶端。面向已越獄裝置的獨立版本將於日後開發。',
  ),
  AppLocale.zhTw: _three(
    'LocalFlow 是 LocalSend 的專用分支，對檔案傳輸提供更深一層的控制。它專為方便管理大量裝置與工作而設計。',
    '本應用程式可用於 Android、macOS、Windows 與 Linux。',
    '也可以在 iOS 上使用，但不建議這麼做：由於沙盒限制，許多核心功能無法使用，因此目前應使用 LocalSend 用戶端。針對已越獄裝置的獨立版本將於日後開發。',
  ),
};
