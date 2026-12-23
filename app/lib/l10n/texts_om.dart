// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class TextsOm extends Texts {
  TextsOm([String locale = 'om']) : super(locale);

  @override
  String get appName => 'Galmee Jechoota Hararii';

  @override
  String get continueLabel => 'Itti fufi';

  @override
  String get skip => 'Irra darbi';

  @override
  String get back => 'Duubatti';

  @override
  String get close => 'Cufi';

  @override
  String get cancel => 'Dhiisi';

  @override
  String get tryAgain => 'Ammas yaali';

  @override
  String get check => 'Mirkaneessi';

  @override
  String get sampleLetters => 'Qubee fakkeenyaa, Afaan Hararii miti';

  @override
  String get playSound => 'Sagalee taphachiisi';

  @override
  String get playSlowly => 'Suuta taphachiisi';

  @override
  String get noSound => 'Ammaaf hin waraabamne';

  @override
  String stepOf(int n, int total) {
    return '$total keessaa $n';
  }

  @override
  String get tabLearn => 'Baradhu';

  @override
  String get tabDictionary => 'Galmee';

  @override
  String get tabPractice => 'Shaakali';

  @override
  String get tabCulture => 'Aadaa';

  @override
  String get tabMe => 'Ana';

  @override
  String get welcomeTitle => 'Dhaggeeffadhu, dubbisi, dubbadhu';

  @override
  String get welcomeBody =>
      'Galmee jechoota Hararii kan jechi hundi barnoota xiqqaa itti ta\'e. Bilisa, beeksisa hin qabu, interneetii malees ni hojjeta.';

  @override
  String get startLearning => 'Barachuu jalqabi';

  @override
  String get lookUpFirst => 'Dura jecha barbaadi';

  @override
  String get languageTitle => 'Afaan kamiin haa ibsinu?';

  @override
  String get languageBody =>
      'Hiikni fi baafanni afaan kanaan ta\'u. Booda jijjiiruu dandeessa.';

  @override
  String get whyTitle => 'Afaan Hararii maaliif baratta?';

  @override
  String get whyBody => 'Kun bilbila kee irra qofa taa\'a.';

  @override
  String get whyFamily => 'Maatii koo waliin dubbachuuf';

  @override
  String get whyLive => 'Harar yookaan naannoo ishee jiraadha';

  @override
  String get whyVisit => 'Harar daawwachuufan jira';

  @override
  String get whySchool => 'Barnootaaf, hojiif yookaan qorannoof';

  @override
  String get whyLove => 'Afaanota nan jaalladha';

  @override
  String get readTitle => 'Qubeewwan kana dubbisuu dandeessaa?';

  @override
  String get readNotYet => 'Ammaaf miti';

  @override
  String get readNotYetHint => 'Dubbisa Laatinii yeroo hunda agarsiisi';

  @override
  String get readLittle => 'Xiqqoo';

  @override
  String get readLittleHint => 'Qubee ani baradheef dhoksi';

  @override
  String get readYes => 'Eeyyee, salphaatti';

  @override
  String get readYesHint => 'Dubbisa Laatinii dhoksi';

  @override
  String get dailyGoal => 'Galma guyyaa';

  @override
  String minutes(int n) {
    return 'Daqiiqaa $n';
  }

  @override
  String get createPlan => 'Karoora koo qopheessi';

  @override
  String lessonNumber(int n) {
    return 'Barnoota $n';
  }

  @override
  String aboutMinutes(int n) {
    return 'Gara daqiiqaa $n';
  }

  @override
  String get startLesson => 'Barnoota jalqabi';

  @override
  String get continueLesson => 'Itti fufi';

  @override
  String wordsToReview(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jechoota $n irra deebi\'amuu qaban',
    );
    return '$_temp0';
  }

  @override
  String get nothingToReview => 'Har\'a wanti irra deebi\'amu hin jiru';

  @override
  String get nothingToReviewHint => 'Jechoonni ati baratte as deebi\'u';

  @override
  String get wordOfDay => 'Jecha guyyaa';

  @override
  String get yourJourney => 'Imala kee';

  @override
  String unitsDone(int n, int total) {
    return 'Kutaa $total keessaa $n xumurameera';
  }

  @override
  String get scriptTitle => 'Qubee fi sagalee';

  @override
  String get scriptHint => 'Qubee tarree tokko tokkoon baradhu';

  @override
  String daysInRow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Guyyaa $n',
    );
    return '$_temp0';
  }

  @override
  String get allFinished => 'Barnoota hunda xumurteetta';

  @override
  String get allFinishedHint => 'Irra deebi\'uun jechoota kee yaadadhu.';

  @override
  String get journeyTitle => 'Imala Jugol';

  @override
  String get journeyBody =>
      'Karra tokkoon seeni, magaalaa keessa darbi, isa itti aanuun ba\'i.';

  @override
  String unitTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'U01': 'Nagaa karra irratti',
      'U02': 'Mana maatii',
      'U03': 'Gabaa irratti',
      'U04': 'Buna irratti',
      'U05': 'Magaalaa keessa',
      'U06': 'Yeroo fi guyyoota',
      'U07': 'Qaama fi miira',
      'U08': 'Uumama fi bineensota',
      'U09': 'Jireenya guyyaa guyyaa',
      'U10': 'Wantoota ibsuu',
      'other': '$unit',
    });
    return '$_temp0';
  }

  @override
  String unitAim(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'U01': 'Nagaa gaafadhu, galateeffadhu, maqaa kee himi',
      'U02': 'Maatii fi mana kee beeksisi',
      'U03': 'Gatii gaafadhuutii biti',
      'U04': 'Afeeri, fudhadhu, didi',
      'U05': 'Karaa gaafadhu',
      'U06': 'Yoom akka ta\'e himi',
      'U07': 'Maaltu akka sitti dhaga\'ame himi',
      'U08': 'Waan argite ibsi',
      'U09': 'Waa\'ee guyyaa keetii dubbadhu',
      'U10': 'Yaada wal bira qabi, walitti hidhi',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lessonsDone(int n, int total) {
    return 'Barnoota $total keessaa $n';
  }

  @override
  String get complete => 'Xumurameera';

  @override
  String get finishBefore =>
      'Kutaa kana dura jiru xumuri, yookaan irra darbuuf qormaata gabaabaa fudhadhu.';

  @override
  String get takeTest => 'Qormaata gabaabaa fudhadhu';

  @override
  String get testPassed => 'Kutaa kana irra darbuu dandeessa';

  @override
  String get testNotPassed => 'Barnoota jalqabaa irraa jalqabi';

  @override
  String testResult(int n, int total) {
    return '$total keessaa $n yaalii jalqabaan sirrii.';
  }

  @override
  String get dialogueLesson => 'Marii';

  @override
  String get newWords => 'Jechoota haaraa';

  @override
  String get newLetters => 'Tarree qubee';

  @override
  String get readDialogue => 'Marii kana dubbisi';

  @override
  String get whatMeans => 'Kun maal jechuudha?';

  @override
  String get whichWord => 'Kana kan jedhu kami?';

  @override
  String get whatHear => 'Maal dhageessa?';

  @override
  String get whichSound => 'Qubeen kun akkamitti dubbifama?';

  @override
  String get whichLetter => 'Qubeen akkas dubbifamu kami?';

  @override
  String get matchPairs => 'Walitti firoomsi';

  @override
  String get buildSentence => 'Hima kana ijaari';

  @override
  String get tapWords => 'Jechoota tartiibaan tuqi';

  @override
  String get typeWord => 'Kana Afaan Harariitiin barreessi';

  @override
  String get typeHear => 'Waan dhageessu barreessi';

  @override
  String get typeHint =>
      'Qubee Laatinii yookaan Itoophiyaa. Lamaanuu ni fudhatamu.';

  @override
  String get traceLetter => 'Qubee irra deemii barreessi';

  @override
  String get traceHint => 'Boca daalachaa quba keetiin hordofi.';

  @override
  String get clear => 'Haqi';

  @override
  String get done => 'Xumureera';

  @override
  String get yourTurn => 'Deebisuun dabaree keeti';

  @override
  String get answerRight => 'Sirriidha';

  @override
  String get answerClose => 'Fudhatameera. Barreeffamni barame:';

  @override
  String get answerNotYet => 'Ammaaf miti';

  @override
  String get theAnswerIs => 'Deebiin isaa:';

  @override
  String get comesBack => 'Barnoota kana keessatti ni deebi\'a.';

  @override
  String get gotIt => 'Naa galeera';

  @override
  String get leaveTitle => 'Barnoota kana ni dhiistaa?';

  @override
  String get leaveBody =>
      'Barnootni kun yeroo itti aanu irra deebi\'ee jalqaba. Guddinni kee kaan ni olkaa\'ama.';

  @override
  String get leave => 'Ba\'i';

  @override
  String get stay => 'Turi';

  @override
  String basketGrew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Guuboon kee jechoota ${n}n guddate',
    );
    return '$_temp0';
  }

  @override
  String get lessonFinished => 'Barnootni xumurameera';

  @override
  String get firstTry => 'yaalii jalqabaan sirrii';

  @override
  String get inARow => 'walitti aansee';

  @override
  String get comeBackTomorrow =>
      'Jechoonni haaraan dhiyootti irra deebi\'amuuf dhufu.';

  @override
  String get searchHint => 'Afaan kamiinuu barbaadi';

  @override
  String get alphabet => 'Qubee';

  @override
  String get verbTables => 'Gabatee gochimaa';

  @override
  String get grammar => 'Seerluga';

  @override
  String get myWords => 'Jechoota koo';

  @override
  String get topics => 'Mata dureewwan';

  @override
  String get words => 'Jechoota';

  @override
  String get sentences => 'Himoota';

  @override
  String noMatch(String typed) {
    return '“$typed” hin argamne';
  }

  @override
  String get didYouMean => 'Kana jechuu keetii?';

  @override
  String get noMatchHelp =>
      'Hararii, Ingiliffaa, Amaariffaa yookaan Afaan Oromootiin barbaaduu dandeessa.';

  @override
  String partOfSpeech(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'noun': 'Maqaa',
      'verb': 'Gochima',
      'adjective': 'Maqibsa',
      'adverb': 'Xumibsa',
      'number': 'Lakkoofsa',
      'phrase': 'Gaalee',
      'particle': 'Maxxantuu',
      'conjunction': 'Walqabsiistuu',
      'preposition': 'Durduubee',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String tone(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'neutral': 'Haala idilee',
      'informal': 'Kan firaa',
      'respectful': 'Kan kabajaa',
      'religious': 'Kan amantii',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String gender(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'masculine': 'Dhiira',
      'feminine': 'Dubartii',
      'both': 'Dhiira yookaan dubartii',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String addressedTo(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'a_man': 'Dhiiraan kan jedhamu',
      'a_woman': 'Dubartiin kan jedhamu',
      'an_elder': 'Jaarsaan kan jedhamu',
      'a_child': 'Mucaan kan jedhamu',
      'a_group': 'Garee namaatiin kan jedhamu',
      'other': 'Nama hundaan kan jedhamu',
    });
    return '$_temp0';
  }

  @override
  String get plural => 'Danuu';

  @override
  String get otherForms => 'Bifa biroo';

  @override
  String get examples => 'Fakkeenyota';

  @override
  String get wordByWord => 'Jecha jechaan';

  @override
  String get literalMeaning => 'Kallattiin';

  @override
  String get verbRoot => 'Hundee gochimaa';

  @override
  String get whatItTeaches => 'Waan inni barsiisu';

  @override
  String get whenToSayIt => 'Yoom akka jedhamu';

  @override
  String get harariWords => 'Jechoota Hararii';

  @override
  String get saveWord => 'Jecha olkaa\'i';

  @override
  String get removeWord => 'Kan olkaa\'ame keessaa baasi';

  @override
  String get showReading => 'Dubbisa agarsiisi';

  @override
  String get notHere => 'Kun appicha keessa hin jiru';

  @override
  String tense(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'present': 'Ammee',
      'past': 'Darbee',
      'command': 'Ajaja',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String person(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'I': 'ani',
      'youman': 'ati (dhiira)',
      'youwoman': 'ati (dubartii)',
      'youelder': 'isin (kabajaa)',
      'yougroup': 'isin (garee)',
      'he': 'inni',
      'she': 'isheen',
      'we': 'nuti',
      'they': 'isaan',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get notAdded => 'Ammaaf hin dabalamne';

  @override
  String get alphabetBody =>
      'Tarreen hundi dubbifamaadha. Utubaan hundi dubbachiiftuu jijjiira.';

  @override
  String get itsForms => 'Bifa isaa hunda';

  @override
  String get inAWord => 'Jecha keessatti';

  @override
  String get practiseRow => 'Tarree kana shaakali';

  @override
  String get grammarBody =>
      'Fakkeenyota dubbattoota Hararii irraa. Seerri kan mul\'atu yeroo madaaltonni walii galanidha.';

  @override
  String get startReview => 'Irra deebii jalqabi';

  @override
  String get practiceTitle => 'Shaakala';

  @override
  String get allDoneToday => 'Kan har\'aa xumurteetta';

  @override
  String get finishLessonFirst =>
      'Dura barnoota tokko xumuri. Jechoonni isaa as deebi\'u.';

  @override
  String get practiseSaved => 'Kan olkaa\'aman shaakali';

  @override
  String get practiseAny => 'Jechoota ani beeku shaakali';

  @override
  String get showMeaning => 'Hiika agarsiisi';

  @override
  String get howWell => 'Hammam beekta turte?';

  @override
  String get rateAgain => 'Irra deebi\'i';

  @override
  String get rateHard => 'Ulfaataa';

  @override
  String get rateGood => 'Gaarii';

  @override
  String get rateEasy => 'Salphaa';

  @override
  String gapDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Guyyaa $n',
    );
    return '$_temp0';
  }

  @override
  String gapHours(int n) {
    return 'Sa\'aatii $n';
  }

  @override
  String get reviewDone => 'Irra deebiin xumurameera';

  @override
  String wordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jechoota $n',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Hunda';

  @override
  String get filterReview => 'Irra deebi\'amu';

  @override
  String get filterSaved => 'Olkaa\'aman';

  @override
  String get emptyWords =>
      'Jechoonni ati barattu yookaan olkaa\'attu as mul\'atu.';

  @override
  String get cultureTitle => 'Harar, dallaa keessa';

  @override
  String get cultureBody => 'Bakkeewwan, aadaa fi seenaa jechoota duuba jiran.';

  @override
  String get waitingAdvisers => 'Seenaa kana gorsitoota Hararitu barreessa.';

  @override
  String source(String name) {
    return 'Madda: $name';
  }

  @override
  String get proverbs => 'Mammaaksa';

  @override
  String get progressTitle => 'Guddina kee';

  @override
  String get statWords => 'jechoota';

  @override
  String get statDays => 'guyyaa walitti aansee';

  @override
  String get statMonth => 'daqiiqaa ji\'a kana';

  @override
  String get thisWeek => 'Torban kana';

  @override
  String goalLine(int n) {
    return 'Daqiiqaa guyyaa guyyaa. Galmi kee $n dha.';
  }

  @override
  String get firstWeek => 'Torbeen kee jalqabaa har\'a jalqaba.';

  @override
  String get achievements => 'Guuboowwan';

  @override
  String get achievementsBody =>
      'Guuboon ati xumurte hundi dhaaba kee irra tura.';

  @override
  String badge(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'words': 'Jechoota kudhan jalqabaa',
      'hundred': 'Jechoota dhibba',
      'week': 'Guyyoota torba',
      'letters': 'Qubee',
      'unit': 'Karra jalqabaa',
      'reviews': 'Yaadannoo shantama',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get settings => 'Qindaa\'ina';

  @override
  String get savedHere => 'Guddinni kee bilbila kana irra qofa olkaa\'ama.';

  @override
  String get explainIn => 'Afaan ibsaa';

  @override
  String get latinReading => 'Dubbisa Laatinii';

  @override
  String get readingAlways => 'Yeroo hunda mul\'ata';

  @override
  String get readingFades => 'Yeroon baradhu ni bada';

  @override
  String get readingHidden => 'Dhokataa, arguuf tuqi';

  @override
  String get showArabic => 'Qubee Arabaa agarsiisi';

  @override
  String get listeningSteps => 'Shaakala dhaggeeffachuu';

  @override
  String get speakingSteps => 'Shaakala dubbachuu';

  @override
  String get theme => 'Bifa';

  @override
  String get themeSystem => 'Akka bilbilaa';

  @override
  String get themeLight => 'Ifa';

  @override
  String get themeDark => 'Dukkana';

  @override
  String get exportProgress => 'Garagalcha guddina koo olkaa\'i';

  @override
  String get bringBack => 'Garagalcha olkaa\'ame bani';

  @override
  String get bringBackAsk => 'Garagalcha kana fayyadamuu?';

  @override
  String bringBackBody(String date, int words, int lessons) {
    return 'Guyyaa hojjetame: $date\nJechoota: $words\nBarnoota xumurame: $lessons\n\nGuddina bilbila kana irra jiru ni bakka bu\'a.';
  }

  @override
  String get bringBackYes => 'Garagalcha fayyadami';

  @override
  String get broughtBack => 'Guddinni kee deebi\'eera.';

  @override
  String get notACopy =>
      'Faayiliin kun garagalcha guutuu guddina keetii miti, yookaan appii haaraatu isa hojjete. Wanti jijjiirame hin jiru.';

  @override
  String get deleteProgress => 'Guddina koo haqi';

  @override
  String get deleteAsk => 'Guddinni hundi haa haqamuu?';

  @override
  String get deleteBody =>
      'Jechoonni, irra deebiin fi barnoonni xumurte bilbila kana irraa haqamu. Deebisuun hin danda\'amu.';

  @override
  String get delete => 'Haqi';

  @override
  String get about => 'Waa\'ee';

  @override
  String contentVersion(String version) {
    return 'Qabiyyee: $version';
  }

  @override
  String get help => 'Gargaarsa';

  @override
  String get helpLettersQ => 'Qubee Hararii dubbisuu hin danda\'u';

  @override
  String helpLettersA(String reading, String script) {
    return 'Dirqama miti. Jechi hundi dubbisa Laatiniis qaba. Yoom akka mul\'atu Qindaa\'ina keessatti “$reading” irratti filatta. Qubee barachuuf fuula barnootaa irratti “$script” bani.';
  }

  @override
  String get helpSilentQ => 'Sagalee hin dhaga\'u';

  @override
  String get helpSilentA =>
      'Sagalee bilbila keetii ol kaasi. Mallattoon sagalee × yoo qabaate, jechi sun ammaaf hin waraabamne jechuudha.';

  @override
  String get helpQuietQ => 'Amma dhaggeeffachuu yookaan dubbachuu hin danda\'u';

  @override
  String helpQuietA(String button, String listening, String speaking) {
    return 'Shaakala dhaggeeffachuu keessatti “$button” filadhu. Yeroo dheeraaf dhiisuuf, Qindaa\'ina keessatti “$listening” yookaan “$speaking” cufi.';
  }

  @override
  String get helpAgainQ => 'Jechoonni durii maaliif deebi\'u?';

  @override
  String get helpAgainA =>
      'Akka isaan hin dagannef. Appiin kun yeroo ati jecha tokko dagachuu geessu deebisee si gaafata. Jechoonni ati gaarii beektu turanii turanii dhufu.';

  @override
  String get helpMissedQ => 'Guyyaa tokko na darbe';

  @override
  String get helpMissedA =>
      'Jechoonni fi barnoonni kee ni turu. Guyyoota jaha walitti aansitee erga barattee booda, guyyaan tokko si darbe akka boqonnaatti lakkaa\'ama; tartiibni guyyoota keetii itti fufa.';

  @override
  String get helpPhoneQ => 'Bilbila haaraa qaba';

  @override
  String helpPhoneA(String save, String open) {
    return 'Bilbila moofaa irratti Qindaa\'ina bani, “$save” filadhuutii faayilicha ofii keetiif ergi. Bilbila haaraa irratti Qindaa\'ina keessatti “$open” filadhuutii faayila sana fili.';
  }

  @override
  String get helpReminderQ => 'Yaadachiisni hin dhufu';

  @override
  String get helpReminderA =>
      'Qindaa\'ina bilbila keetii keessatti appii kanaaf beeksisa hayyami. Baatirii qusachuuf, yaadachiisni hanga sa\'aatii tokkootti turuu danda\'a.';

  @override
  String get helpWrongQ => 'Appii keessa dogoggorri jira';

  @override
  String helpWrongA(String report) {
    return 'Maaloo nutti himi. Fuula jechaa irratti “$report” filadhu.';
  }

  @override
  String get privacy => 'Iccitii dhuunfaa';

  @override
  String get privacyShort =>
      'Appiin kun waa\'ee kee odeeffannoo tokko illee hin sassaabu.';

  @override
  String get privacyProgress =>
      'Guddinni kee, jechoonni ati olkaa\'attee fi qindaa\'inni kee bilbila kana irra qofa turu. Herrega banuun hin barbaachisu. Qindaa\'ina keessatti guddina kee garagalchuu yookaan haquu dandeessa.';

  @override
  String get privacyVoice =>
      'Maayikiroofooniin kan hojjetu yeroo sagalee kee waraabdu qofa. Yeroo fuula kana keessaa baatu waraabbiin ni haqama.';

  @override
  String get privacyNone =>
      'Beeksisni hin jiru; wanta ati gootus namni hordofu hin jiru. Appiin kun intarneetii malee ni hojjeta.';

  @override
  String get privacyShare =>
      'Yeroo jecha qooddu yookaan rakkoo gabaastu, eessa akka deemu kan filatu si\'i. Gabaasa GitHub irratti ergamu namni hundi dubbisuu danda\'a.';

  @override
  String get credits => 'Galata';

  @override
  String get creditsNobody =>
      'Afaan Hararii appii kana keessa jiru dubbattoota afaan dhalootaa irraa dhufa. Kanneen maqaan isaanii akka ibsamu barbaadan asitti barreeffamu.';

  @override
  String get creditsLicence =>
      'Jechootaa fi himoota: CC BY-SA 4.0. Harari Dictionary yoo maqaa dhoofte fi hayyama kana yoo eegde, itti fayyadamuu fi qooduu dandeessa. Sagaleen kan dubbattootaati.';

  @override
  String get licences => 'Hayyamoota';

  @override
  String get errorTitle => 'Barnoonni hin banamne';

  @override
  String get errorBody =>
      'Guddinni kee nagaadha. Appicha cufiitii deebisii bani. Yoo itti fufe, isa haaraa fe\'i.';

  @override
  String get damagedTitle => 'Guddinni kee dubbifamuu hin dandeenye';

  @override
  String get damagedBody =>
      'Faayiliin jechootaa fi barnoota keetii miidhameera; kanaafuu haaraa jalqabda. Faayiliin moofaan ammas bilbila kana irra jira.';

  @override
  String get sayIt => 'Jedhii, ergasii wal bira qabi';

  @override
  String get sayItHint =>
      'Dhaggeeffadhu, sagalee kee waraabi, lamaanuu dhaga\'i.';

  @override
  String get nativeSpeaker => 'Dubbataa afaanichaa';

  @override
  String get you => 'Ati';

  @override
  String get recordMe => 'Sagalee koo waraabi';

  @override
  String get recordAgain => 'Ammas waraabi';

  @override
  String get stopRecording => 'Waraabuu dhaabi';

  @override
  String get playMine => 'Waraabbii koo taphachiisi';

  @override
  String get recordingStays =>
      'Waraabbiin kee bilbila kana irra tura. Yeroo baatu ni haqama.';

  @override
  String get soundsRight => 'Wal fakkaata';

  @override
  String get cannotSpeak => 'Amma dubbachuu hin danda\'u';

  @override
  String get cannotListen => 'Amma dhaggeeffachuu hin danda\'u';

  @override
  String get noMicrophone =>
      'Appichi maayikiraafoonii fayyadamuu hin danda\'u. Qindaa\'ina bilbilaa keessatti hayyami yookaan irra darbi.';

  @override
  String get shareWord => 'Jecha kana qoodi';

  @override
  String get cardColour => 'Halluu kaardii';

  @override
  String get sharePicture => 'Suuraa qoodi';

  @override
  String get savePicture => 'Bilbilatti olkaa\'i';

  @override
  String get pictureSaved => 'Suuraalee kee keessatti olkaa\'ameera.';

  @override
  String get pictureNotSaved =>
      'Olkaa\'uun hin danda\'amne. Suuraalee bira ga\'uu hayyami.';

  @override
  String get reportProblem => 'Rakkoo gabaasi';

  @override
  String get reportWhat => 'Maaltu dogoggora?';

  @override
  String reportKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'meaning': 'Hiika',
      'spelling': 'Barreeffama',
      'sound': 'Sagalee',
      'tone': 'Akkaataa itti fayyadamaa',
      'other': 'Waan biraa',
    });
    return '$_temp0';
  }

  @override
  String get reportMore => 'Maal ta\'uu qaba? Duwwaa dhiisuu dandeessa.';

  @override
  String get reportPublic =>
      'Gabaasni hundaaf mul\'ata. Maqaa yookaan lakkoofsa bilbilaa kee hin barreessin.';

  @override
  String get reportOpen => 'Fuula gabaasaa bani';

  @override
  String get reportOther => 'Karaa biraatiin ergi';

  @override
  String get reportNoPage => 'Fuulichi hin banamne. Karaa biraatiin ergi.';

  @override
  String get reminder => 'Yaadachiisa';

  @override
  String get reminderOff => 'Cufaa';

  @override
  String reminderAt(String time) {
    return 'Guyyaa hunda $time';
  }

  @override
  String get reminderLimit => 'Yeroo 6:00 fi 20:00 gidduu jiru fili.';

  @override
  String get reminderDenied =>
      'Dura qindaa\'ina bilbilaa keessatti beeksisa hayyami.';

  @override
  String get reminderTitle => 'Yeroo Afaan Hararii xiqqoo';

  @override
  String get reminderNew => 'Barnoonni haaraan qophaa\'eera.';

  @override
  String get appIcon => 'Mallattoo appii';

  @override
  String get appIconBody => 'Halluu dhaabaa jaallattu fili.';

  @override
  String gateName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'teal': 'Karra magariisa',
      'pink': 'Karra diimaa',
      'saffron': 'Karra keelloo',
      'clay': 'Karra suphee',
      'blue': 'Karra cuquliisa',
      'other': 'Karra halkanii',
    });
    return '$_temp0';
  }

  @override
  String get useIcon => 'Mallattoo kana fayyadami';

  @override
  String get iconNotChanged => 'Mallattoon hin jijjiiramne. Ammas yaali.';

  @override
  String get homeWidget => 'Wijeetii fuula jalqabaa';

  @override
  String get homeWidgetBody =>
      'Ganama hunda bilbila kee irratti jecha haaraa. Interneetii malees ni hojjeta.';

  @override
  String get addWidget => 'Wijeetii dabali';

  @override
  String get addWidgetHow =>
      'Fuula jalqabaa kee irratti bakka duwwaa dhiibii qabi, Wijeetii fili, itti aansii Galmee Jechoota Hararii.';

  @override
  String get sceneOpen => 'Mana Hararii daawwadhu';

  @override
  String get sceneTitle => 'Mana keessa';

  @override
  String get sceneHint => 'Jechoota argachuuf mallattoo ida\'uu tuqi.';

  @override
  String sceneFound(int n, int total) {
    return '$total keessaa $n argaman';
  }

  @override
  String get scenePicture => 'Fakkii kutaa mana aadaa Hararii';

  @override
  String get seeWord => 'Jecha ilaali';

  @override
  String get share => 'Qoodi';
}
