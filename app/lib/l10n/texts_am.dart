// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class TextsAm extends Texts {
  TextsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'የሐረሪ መዝገበ ቃላት';

  @override
  String get continueLabel => 'ቀጥል';

  @override
  String get skip => 'እለፍ';

  @override
  String get back => 'ተመለስ';

  @override
  String get close => 'ዝጋ';

  @override
  String get cancel => 'ተው';

  @override
  String get tryAgain => 'እንደገና ሞክር';

  @override
  String get check => 'አረጋግጥ';

  @override
  String get sampleLetters => 'የናሙና ፊደላት እንጂ ሐረሪ አይደሉም';

  @override
  String get playSound => 'ድምፅ አጫውት';

  @override
  String get playSlowly => 'በቀስታ አጫውት';

  @override
  String get noSound => 'ገና አልተቀዳም';

  @override
  String stepOf(int n, int total) {
    return 'ከ$total $n';
  }

  @override
  String get tabLearn => 'ተማር';

  @override
  String get tabDictionary => 'መዝገበ ቃላት';

  @override
  String get tabPractice => 'ተለማመድ';

  @override
  String get tabCulture => 'ባህል';

  @override
  String get tabMe => 'እኔ';

  @override
  String get welcomeTitle => 'ስማው፣ አንብበው፣ ተናገረው';

  @override
  String get welcomeBody =>
      'እያንዳንዱ ቃል ትንሽ ትምህርት የሆነበት የሐረሪ መዝገበ ቃላት። ነፃ ነው፣ ማስታወቂያ የለውም፣ ያለ ኢንተርኔትም ይሠራል።';

  @override
  String get startLearning => 'መማር ጀምር';

  @override
  String get lookUpFirst => 'መጀመሪያ ቃል ፈልግ';

  @override
  String get languageTitle => 'በየትኛው ቋንቋ እናስረዳ?';

  @override
  String get languageBody => 'ትርጉሞችና ምናሌዎች በዚህ ቋንቋ ይሆናሉ። በኋላ መቀየር ይቻላል።';

  @override
  String get whyTitle => 'ሐረሪን ለምን ትማራለህ?';

  @override
  String get whyBody => 'ይህ በስልክህ ላይ ብቻ ይቀመጣል።';

  @override
  String get whyFamily => 'ከቤተሰቤ ጋር ለመነጋገር';

  @override
  String get whyLive => 'ሐረር ወይም አቅራቢያው እኖራለሁ';

  @override
  String get whyVisit => 'ሐረርን ልጎበኝ ነው';

  @override
  String get whySchool => 'ለትምህርት፣ ለሥራ ወይም ለጥናት';

  @override
  String get whyLove => 'ቋንቋዎችን እወዳለሁ';

  @override
  String get readTitle => 'እነዚህን ፊደላት ማንበብ ትችላለህ?';

  @override
  String get readNotYet => 'ገና አልችልም';

  @override
  String get readNotYetHint => 'የላቲን ንባቡን ሁልጊዜ አሳይ';

  @override
  String get readLittle => 'ትንሽ';

  @override
  String get readLittleHint => 'ለተማርኳቸው ፊደላት ደብቀው';

  @override
  String get readYes => 'አዎ፣ በቀላሉ';

  @override
  String get readYesHint => 'የላቲን ንባቡን ደብቅ';

  @override
  String get dailyGoal => 'የዕለት ግብ';

  @override
  String minutes(int n) {
    return '$n ደቂቃ';
  }

  @override
  String get createPlan => 'ዕቅዴን አዘጋጅ';

  @override
  String lessonNumber(int n) {
    return 'ትምህርት $n';
  }

  @override
  String aboutMinutes(int n) {
    return 'ወደ $n ደቂቃ';
  }

  @override
  String get startLesson => 'ትምህርት ጀምር';

  @override
  String get continueLesson => 'ቀጥል';

  @override
  String wordsToReview(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n የሚከለሱ ቃላት',
    );
    return '$_temp0';
  }

  @override
  String get nothingToReview => 'ዛሬ የሚከለስ የለም';

  @override
  String get nothingToReviewHint => 'የተማርካቸው ቃላት እዚህ ይመለሳሉ';

  @override
  String get wordOfDay => 'የዕለቱ ቃል';

  @override
  String get yourJourney => 'ጉዞህ';

  @override
  String unitsDone(int n, int total) {
    return 'ከ$total ክፍሎች $n ተጠናቀቁ';
  }

  @override
  String get scriptTitle => 'ፊደላትና ድምፆች';

  @override
  String get scriptHint => 'ፊደላትን አንድ ረድፍ በአንድ ጊዜ ተማር';

  @override
  String daysInRow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ቀናት',
    );
    return '$_temp0';
  }

  @override
  String get allFinished => 'ሁሉንም ትምህርቶች ጨርሰሃል';

  @override
  String get allFinishedHint => 'ቃላቱን በክለሳ አትርሳቸው።';

  @override
  String get journeyTitle => 'የጁገል ጉዞ';

  @override
  String get journeyBody => 'በአንድ በር ግባ፣ ከተማውን አቋርጥ፣ በሚቀጥለው ውጣ።';

  @override
  String unitTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'U01': 'ሰላምታ በበሩ',
      'U02': 'የቤተሰብ ቤት',
      'U03': 'ገበያ ላይ',
      'U04': 'ቡና ላይ',
      'U05': 'በከተማው ውስጥ',
      'U06': 'ሰዓትና ቀናት',
      'U07': 'አካልና ስሜት',
      'U08': 'ተፈጥሮና እንስሳት',
      'U09': 'የዕለት ተዕለት ኑሮ',
      'U10': 'ነገሮችን መግለጽ',
      'other': '$unit',
    });
    return '$_temp0';
  }

  @override
  String unitAim(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'U01': 'ሰላምታ ስጥ፣ አመስግን፣ ስምህን ተናገር',
      'U02': 'ቤተሰብህንና ቤትህን አስተዋውቅ',
      'U03': 'ዋጋ ጠይቅና ግዛ',
      'U04': 'ጋብዝ፣ ተቀበል፣ እምቢ በል',
      'U05': 'መንገድ ጠይቅ',
      'U06': 'መቼ እንደሆነ ተናገር',
      'U07': 'ምን እንደተሰማህ ተናገር',
      'U08': 'ያየኸውን ግለጽ',
      'U09': 'ስለ ቀንህ ተናገር',
      'U10': 'ሐሳቦችን አነጻጽርና አገናኝ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lessonsDone(int n, int total) {
    return 'ከ$total ትምህርቶች $n';
  }

  @override
  String get complete => 'ተጠናቋል';

  @override
  String get finishBefore => 'ከዚህ በፊት ያለውን ክፍል ጨርስ፣ ወይም ለመዝለል አጭር ፈተና ውሰድ።';

  @override
  String get takeTest => 'አጭሩን ፈተና ውሰድ';

  @override
  String get testPassed => 'ይህን ክፍል መዝለል ትችላለህ';

  @override
  String get testNotPassed => 'ከመጀመሪያው ትምህርት ጀምር';

  @override
  String testResult(int n, int total) {
    return 'ከ$total $n በመጀመሪያ ሙከራ ትክክል።';
  }

  @override
  String get dialogueLesson => 'ውይይት';

  @override
  String get newWords => 'አዲስ ቃላት';

  @override
  String get newLetters => 'የፊደላት ረድፍ';

  @override
  String get readDialogue => 'ውይይቱን አንብብ';

  @override
  String get whatMeans => 'ይህ ምን ማለት ነው?';

  @override
  String get whichWord => 'ይህን የሚለው የትኛው ነው?';

  @override
  String get whatHear => 'ምን ትሰማለህ?';

  @override
  String get whichSound => 'ይህ ፊደል እንዴት ይነበባል?';

  @override
  String get whichLetter => 'እንዲህ የሚነበበው የትኛው ፊደል ነው?';

  @override
  String get matchPairs => 'ጥንዶችን አዛምድ';

  @override
  String get buildSentence => 'ይህን ዓረፍተ ነገር ገንባ';

  @override
  String get tapWords => 'ቃላቱን በቅደም ተከተል ንካ';

  @override
  String get typeWord => 'ይህን በሐረሪ ጻፍ';

  @override
  String get typeHear => 'የምትሰማውን ጻፍ';

  @override
  String get typeHint => 'የላቲን ወይም የኢትዮጵያ ፊደላት። ሁለቱም ይቀበላሉ።';

  @override
  String get traceLetter => 'ፊደሉን ተከትለህ ጻፍ';

  @override
  String get traceHint => 'ግራጫውን ቅርጽ በጣትህ ተከተል።';

  @override
  String get clear => 'አጥፋ';

  @override
  String get done => 'ጨርሻለሁ';

  @override
  String get yourTurn => 'መልስ የመስጠት ተራህ ነው';

  @override
  String get answerRight => 'ትክክል ነው';

  @override
  String get answerClose => 'ተቀብሏል። የተለመደው አጻጻፍ፦';

  @override
  String get answerNotYet => 'ገና ነው';

  @override
  String get theAnswerIs => 'መልሱ፦';

  @override
  String get comesBack => 'በዚህ ትምህርት ውስጥ ይመለሳል።';

  @override
  String get gotIt => 'ገባኝ';

  @override
  String get leaveTitle => 'ከዚህ ትምህርት ትወጣለህ?';

  @override
  String get leaveBody => 'ይህ ትምህርት በሚቀጥለው ጊዜ እንደገና ይጀምራል። ሌላው እድገትህ ተቀምጧል።';

  @override
  String get leave => 'ውጣ';

  @override
  String get stay => 'ቆይ';

  @override
  String basketGrew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'መሶብህ በ$n ቃላት አደገ',
    );
    return '$_temp0';
  }

  @override
  String get lessonFinished => 'ትምህርቱ ተጠናቀቀ';

  @override
  String get firstTry => 'በመጀመሪያ ሙከራ ትክክል';

  @override
  String get inARow => 'በተከታታይ';

  @override
  String get comeBackTomorrow => 'አዲስ ቃላት በቅርቡ ለክለሳ ይመለሳሉ።';

  @override
  String get searchHint => 'በማንኛውም ቋንቋ ፈልግ';

  @override
  String get alphabet => 'ፊደላት';

  @override
  String get verbTables => 'የግስ ሠንጠረዦች';

  @override
  String get grammar => 'ሰዋስው';

  @override
  String get myWords => 'ቃላቴ';

  @override
  String get topics => 'ርዕሶች';

  @override
  String get words => 'ቃላት';

  @override
  String get sentences => 'ዓረፍተ ነገሮች';

  @override
  String noMatch(String typed) {
    return '“$typed” አልተገኘም';
  }

  @override
  String get didYouMean => 'ይህን ማለትህ ነው?';

  @override
  String get noMatchHelp => 'በሐረሪ፣ በእንግሊዝኛ፣ በአማርኛ ወይም በኦሮምኛ መፈለግ ትችላለህ።';

  @override
  String partOfSpeech(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'noun': 'ስም',
      'verb': 'ግስ',
      'adjective': 'ቅጽል',
      'adverb': 'ተውሳከ ግስ',
      'number': 'ቁጥር',
      'phrase': 'ሐረግ',
      'particle': 'ቃል ክፍል',
      'conjunction': 'መስተጻምር',
      'preposition': 'መስተዋድድ',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String tone(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'neutral': 'መደበኛ አነጋገር',
      'informal': 'የቅርብ አነጋገር',
      'respectful': 'የአክብሮት',
      'religious': 'ሃይማኖታዊ',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String gender(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'masculine': 'ተባዕታይ',
      'feminine': 'አንስታይ',
      'both': 'ተባዕታይ ወይም አንስታይ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String addressedTo(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'a_man': 'ለወንድ የሚባል',
      'a_woman': 'ለሴት የሚባል',
      'an_elder': 'ለታላቅ ሰው የሚባል',
      'a_child': 'ለልጅ የሚባል',
      'a_group': 'ለብዙ ሰዎች የሚባል',
      'other': 'ለማንኛውም ሰው የሚባል',
    });
    return '$_temp0';
  }

  @override
  String get plural => 'ብዙ ቁጥር';

  @override
  String get otherForms => 'ሌሎች ቅርጾች';

  @override
  String get examples => 'ምሳሌዎች';

  @override
  String get wordByWord => 'ቃል በቃል';

  @override
  String get literalMeaning => 'በቀጥታ ትርጉሙ';

  @override
  String get verbRoot => 'የግሡ ሥር';

  @override
  String get whatItTeaches => 'የሚያስተምረው';

  @override
  String get whenToSayIt => 'መቼ እንደሚባል';

  @override
  String get harariWords => 'የሐረሪ ቃላት';

  @override
  String get saveWord => 'ቃሉን አስቀምጥ';

  @override
  String get removeWord => 'ከተቀመጡት አውጣ';

  @override
  String get showReading => 'ንባቡን አሳይ';

  @override
  String get notHere => 'ይህ በመተግበሪያው ውስጥ የለም';

  @override
  String tense(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'present': 'የአሁን',
      'past': 'ያለፈ',
      'command': 'ትእዛዝ',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String person(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'I': 'እኔ',
      'youman': 'አንተ',
      'youwoman': 'አንቺ',
      'youelder': 'እርስዎ',
      'yougroup': 'እናንተ',
      'he': 'እሱ',
      'she': 'እሷ',
      'we': 'እኛ',
      'they': 'እነሱ',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get notAdded => 'ገና አልተጨመረም';

  @override
  String get alphabetBody => 'እያንዳንዱ ረድፍ ተነባቢ ነው። እያንዳንዱ ዓምድ አናባቢውን ይቀይራል።';

  @override
  String get itsForms => 'ሁሉም ቅርጾቹ';

  @override
  String get inAWord => 'በቃል ውስጥ';

  @override
  String get practiseRow => 'ይህን ረድፍ ተለማመድ';

  @override
  String get grammarBody => 'ከሐረሪ ተናጋሪዎች የተገኙ ምሳሌዎች። ገምጋሚዎች ሲስማሙ ደንቡ ይታያል።';

  @override
  String get startReview => 'ክለሳ ጀምር';

  @override
  String get practiceTitle => 'ልምምድ';

  @override
  String get allDoneToday => 'ለዛሬ ጨርሰሃል';

  @override
  String get finishLessonFirst => 'መጀመሪያ አንድ ትምህርት ጨርስ። ቃላቱ እዚህ ይመለሳሉ።';

  @override
  String get practiseSaved => 'የተቀመጡትን ተለማመድ';

  @override
  String get practiseAny => 'የማውቃቸውን ተለማመድ';

  @override
  String get showMeaning => 'ትርጉሙን አሳይ';

  @override
  String get howWell => 'ምን ያህል አወቅኸው?';

  @override
  String get rateAgain => 'እንደገና';

  @override
  String get rateHard => 'ከባድ';

  @override
  String get rateGood => 'ጥሩ';

  @override
  String get rateEasy => 'ቀላል';

  @override
  String gapDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ቀን',
    );
    return '$_temp0';
  }

  @override
  String gapHours(int n) {
    return '$n ሰዓት';
  }

  @override
  String get reviewDone => 'ክለሳው ተጠናቀቀ';

  @override
  String wordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ቃላት',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'ሁሉም';

  @override
  String get filterReview => 'የሚከለሱ';

  @override
  String get filterSaved => 'የተቀመጡ';

  @override
  String get emptyWords => 'የምትማራቸው ወይም የምታስቀምጣቸው ቃላት እዚህ ይታያሉ።';

  @override
  String get cultureTitle => 'ሐረር፣ ከግንቡ ውስጥ';

  @override
  String get cultureBody => 'ከቃላቱ ጀርባ ያሉ ቦታዎች፣ ልማዶችና ታሪኮች።';

  @override
  String get waitingAdvisers => 'ይህን ታሪክ የሐረሪ አማካሪዎች ይጽፉታል።';

  @override
  String source(String name) {
    return 'ምንጭ፦ $name';
  }

  @override
  String get proverbs => 'ምሳሌያዊ አነጋገሮች';

  @override
  String get progressTitle => 'እድገትህ';

  @override
  String get statWords => 'ቃላት';

  @override
  String get statDays => 'ቀናት በተከታታይ';

  @override
  String get statMonth => 'ደቂቃ በዚህ ወር';

  @override
  String get thisWeek => 'በዚህ ሳምንት';

  @override
  String goalLine(int n) {
    return 'በቀን ደቂቃዎች። ግብህ $n ነው።';
  }

  @override
  String get firstWeek => 'የመጀመሪያ ሳምንትህ ዛሬ ይጀምራል።';

  @override
  String get achievements => 'መሶቦች';

  @override
  String get achievementsBody => 'የጨረስከው መሶብ ሁሉ በግድግዳህ ላይ ይቆያል።';

  @override
  String badge(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'words': 'የመጀመሪያ አሥር ቃላት',
      'hundred': 'መቶ ቃላት',
      'week': 'ሰባት ቀናት',
      'letters': 'ፊደላት',
      'unit': 'የመጀመሪያው በር',
      'reviews': 'ሃምሳ ቃላት ታወሱ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get settings => 'ቅንብሮች';

  @override
  String get savedHere => 'እድገትህ በዚህ ስልክ ላይ ብቻ ይቀመጣል።';

  @override
  String get explainIn => 'የማስረጃ ቋንቋ';

  @override
  String get latinReading => 'የላቲን ንባብ';

  @override
  String get readingAlways => 'ሁልጊዜ ይታያል';

  @override
  String get readingFades => 'ስማር እየደበዘዘ ይሄዳል';

  @override
  String get readingHidden => 'የተደበቀ፣ ለማየት ንካ';

  @override
  String get showArabic => 'የዓረብኛ ፊደል አሳይ';

  @override
  String get listeningSteps => 'የማዳመጥ ልምምዶች';

  @override
  String get speakingSteps => 'የመናገር ልምምዶች';

  @override
  String get theme => 'ገጽታ';

  @override
  String get themeSystem => 'እንደ ስልኩ';

  @override
  String get themeLight => 'ብሩህ';

  @override
  String get themeDark => 'ጨለማ';

  @override
  String get exportProgress => 'የእድገቴን ቅጂ አስቀምጥ';

  @override
  String get bringBack => 'የተቀመጠ ቅጂ ክፈት';

  @override
  String get bringBackAsk => 'ይህን ቅጂ ልጠቀም?';

  @override
  String bringBackBody(String date, int words, int lessons) {
    return 'የተሠራበት ቀን፦ $date\nቃላት፦ $words\nየተጠናቀቁ ትምህርቶች፦ $lessons\n\nበዚህ ስልክ ላይ ያለውን እድገት ይተካል።';
  }

  @override
  String get bringBackYes => 'ቅጂውን ተጠቀም';

  @override
  String get broughtBack => 'እድገትህ ተመልሷል።';

  @override
  String get notACopy =>
      'ይህ ፋይል የእድገትህ ሙሉ ቅጂ አይደለም፣ ወይም አዲስ የመተግበሪያ እትም የሠራው ነው። ምንም አልተቀየረም።';

  @override
  String get deleteProgress => 'እድገቴን ሰርዝ';

  @override
  String get deleteAsk => 'ሁሉም እድገት ይሰረዝ?';

  @override
  String get deleteBody =>
      'ቃላትህ፣ ክለሳዎችህና የጨረስካቸው ትምህርቶች ከዚህ ስልክ ይወገዳሉ። መመለስ አይቻልም።';

  @override
  String get delete => 'ሰርዝ';

  @override
  String get about => 'ስለ መተግበሪያው';

  @override
  String contentVersion(String version) {
    return 'ይዘት፦ $version';
  }

  @override
  String get help => 'እገዛ';

  @override
  String get helpLettersQ => 'የሐረሪ ፊደላትን ማንበብ አልችልም';

  @override
  String helpLettersA(String reading, String script) {
    return 'ግድ አይደለም። እያንዳንዱ ቃል የላቲን ንባብም አለው። መቼ እንደሚታይ በቅንብሮች ውስጥ “$reading” የሚለው ላይ ትመርጣለህ። ፊደላቱን ለመማር በመማሪያው ገጽ ላይ “$script” የሚለውን ክፈት።';
  }

  @override
  String get helpSilentQ => 'ምንም ድምፅ አልሰማም';

  @override
  String get helpSilentA =>
      'የስልክህን ድምፅ ጨምር። የድምፅ ምልክቱ × ካለው ቃሉ ገና አልተቀዳም ማለት ነው።';

  @override
  String get helpQuietQ => 'አሁን ማዳመጥ ወይም መናገር አልችልም';

  @override
  String helpQuietA(String button, String listening, String speaking) {
    return 'በማዳመጥ ልምምድ ውስጥ “$button” የሚለውን ምረጥ። እንዲህ ያሉ ልምምዶችን ለረጅም ጊዜ ለመተው በቅንብሮች ውስጥ “$listening” ወይም “$speaking” የሚለውን አጥፋ።';
  }

  @override
  String get helpAgainQ => 'የቆዩ ቃላት ለምን ይመለሳሉ?';

  @override
  String get helpAgainA =>
      'እንዳትረሳቸው ነው። መተግበሪያው አንድን ቃል ልትረሳው ስትቃረብ እንደገና ይጠይቅሃል። በደንብ የምታውቃቸው ቃላት እየቆዩ ይመጣሉ።';

  @override
  String get helpMissedQ => 'አንድ ቀን አመለጠኝ';

  @override
  String get helpMissedA =>
      'ቃላትህና ትምህርቶችህ አይጠፉም። ስድስት ተከታታይ ቀናት ከተማርክ በኋላ ያመለጠህ አንድ ቀን እንደ እረፍት ይቆጠራል፤ ተከታታይ ቀናትህም ይቀጥላሉ።';

  @override
  String get helpPhoneQ => 'አዲስ ስልክ አለኝ';

  @override
  String helpPhoneA(String save, String open) {
    return 'በአሮጌው ስልክ ላይ ቅንብሮችን ክፈት፣ “$save” የሚለውን ምረጥና ፋይሉን ለራስህ ላክ። በአዲሱ ስልክ ላይ በቅንብሮች ውስጥ “$open” የሚለውን መርጠህ ያንን ፋይል ምረጥ።';
  }

  @override
  String get helpReminderQ => 'ማስታወሻው አይመጣም';

  @override
  String get helpReminderA =>
      'በስልክህ ቅንብሮች ውስጥ ለዚህ መተግበሪያ ማሳወቂያዎችን ፍቀድ። ባትሪ ለመቆጠብ ማስታወሻው እስከ አንድ ሰዓት ሊዘገይ ይችላል።';

  @override
  String get helpWrongQ => 'በመተግበሪያው ውስጥ ስህተት አለ';

  @override
  String helpWrongA(String report) {
    return 'እባክህ አሳውቀን። በቃሉ ገጽ ላይ “$report” የሚለውን ምረጥ።';
  }

  @override
  String get privacy => 'ግላዊነት';

  @override
  String get privacyShort => 'መተግበሪያው ስለ አንተ ምንም መረጃ አይሰበስብም።';

  @override
  String get privacyProgress =>
      'እድገትህ፣ ያስቀመጥካቸው ቃላትና ቅንብሮች በዚህ ስልክ ላይ ብቻ ይቆያሉ። መለያ መክፈት አያስፈልግም። በቅንብሮች ውስጥ እድገትህን መቅዳት ወይም መሰረዝ ትችላለህ።';

  @override
  String get privacyVoice =>
      'ማይክሮፎኑ የሚሠራው ድምፅህን ስትቀዳ ብቻ ነው። ከገጹ ስትወጣ ቅጂው ይሰረዛል።';

  @override
  String get privacyNone =>
      'ማስታወቂያ የለም፤ የምታደርገውንም ማንም አይከታተልም። መተግበሪያው ያለ ኢንተርኔት ይሠራል።';

  @override
  String get privacyShare =>
      'ቃል ስታጋራ ወይም ችግር ስታሳውቅ የት እንደሚሄድ የምትመርጠው አንተ ነህ። በGitHub ላይ የሚላኩ ሪፖርቶችን ሁሉም ሰው ማንበብ ይችላል።';

  @override
  String get credits => 'ምስጋና';

  @override
  String get creditsNobody =>
      'በዚህ መተግበሪያ ውስጥ ያለው ሐረሪ የሚመጣው ከአፍ መፍቻ ተናጋሪዎች ነው። ስማቸው እንዲጠቀስ የሚፈልጉ እዚህ ይጻፋሉ።';

  @override
  String get creditsLicence =>
      'ቃላትና ዓረፍተ ነገሮች፦ CC BY-SA 4.0። Harari Dictionaryን ከጠቀስክና ይህንን ፈቃድ ከጠበቅክ መጠቀምና ማጋራት ትችላለህ። ድምፆቹ የተናጋሪዎቹ ናቸው።';

  @override
  String get licences => 'ፈቃዶች';

  @override
  String get errorTitle => 'ትምህርቶቹ አልተከፈቱም';

  @override
  String get errorBody =>
      'እድገትህ ደህና ነው። መተግበሪያውን ዘግተህ እንደገና ክፈት። ከተደገመ አዲሱን ስሪት ጫን።';

  @override
  String get damagedTitle => 'እድገትህ ሊነበብ አልቻለም';

  @override
  String get damagedBody =>
      'ቃላትህንና ትምህርቶችህን የያዘው ፋይል ተበላሽቷል፤ ስለዚህ እንደ አዲስ ትጀምራለህ። የድሮው ፋይል አሁንም በዚህ ስልክ ላይ አለ።';

  @override
  String get sayIt => 'በለው፣ ከዚያ አወዳድር';

  @override
  String get sayItHint => 'አዳምጥ፣ ራስህን ቅዳ፣ ሁለቱንም ስማ።';

  @override
  String get nativeSpeaker => 'የቋንቋው ተናጋሪ';

  @override
  String get you => 'አንተ';

  @override
  String get recordMe => 'ድምፄን ቅዳ';

  @override
  String get recordAgain => 'እንደገና ቅዳ';

  @override
  String get stopRecording => 'መቅዳት አቁም';

  @override
  String get playMine => 'የእኔን ቅጂ አጫውት';

  @override
  String get recordingStays => 'ቅጂህ በዚህ ስልክ ላይ ይቆያል። ስትወጣ ይሰረዛል።';

  @override
  String get soundsRight => 'ይመሳሰላል';

  @override
  String get cannotSpeak => 'አሁን መናገር አልችልም';

  @override
  String get cannotListen => 'አሁን ማዳመጥ አልችልም';

  @override
  String get noMicrophone =>
      'መተግበሪያው ማይክሮፎኑን መጠቀም አይችልም። በስልክህ ቅንብሮች ፍቀድ ወይም ይህን እለፍ።';

  @override
  String get shareWord => 'ይህን ቃል አጋራ';

  @override
  String get cardColour => 'የካርድ ቀለም';

  @override
  String get sharePicture => 'ምስሉን አጋራ';

  @override
  String get savePicture => 'ወደ ስልክ አስቀምጥ';

  @override
  String get pictureSaved => 'በፎቶዎችህ ውስጥ ተቀምጧል።';

  @override
  String get pictureNotSaved => 'ማስቀመጥ አልተቻለም። ፎቶዎችን መድረስ ፍቀድ።';

  @override
  String get reportProblem => 'ችግር አሳውቅ';

  @override
  String get reportWhat => 'ምን ስህተት አለ?';

  @override
  String reportKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'meaning': 'ትርጉሙ',
      'spelling': 'አጻጻፉ',
      'sound': 'ድምፁ',
      'tone': 'አጠቃቀሙ',
      'other': 'ሌላ ነገር',
    });
    return '$_temp0';
  }

  @override
  String get reportMore => 'ምን መሆን አለበት? ባዶ መተው ትችላለህ።';

  @override
  String get reportPublic => 'ሪፖርቶች ለሁሉም ይታያሉ። ስምህን ወይም ስልክ ቁጥርህን አትጻፍ።';

  @override
  String get reportOpen => 'የሪፖርት ገጹን ክፈት';

  @override
  String get reportOther => 'በሌላ መንገድ ላክ';

  @override
  String get reportNoPage => 'ገጹ አልተከፈተም። በሌላ መንገድ ላክ።';

  @override
  String get reminder => 'ማስታወሻ';

  @override
  String get reminderOff => 'ጠፍቷል';

  @override
  String reminderAt(String time) {
    return 'በየቀኑ $time';
  }

  @override
  String get reminderLimit => 'ከ6:00 እስከ 20:00 ባለው ጊዜ ምረጥ።';

  @override
  String get reminderDenied => 'መጀመሪያ በስልክህ ቅንብሮች ማሳወቂያዎችን ፍቀድ።';

  @override
  String get reminderTitle => 'ለትንሽ ሐረሪ ጊዜው ነው';

  @override
  String get reminderNew => 'አዲስ ትምህርት ተዘጋጅቷል።';

  @override
  String get appIcon => 'የመተግበሪያ ምልክት';

  @override
  String get appIconBody => 'የምትወደውን የግድግዳ ቀለም ምረጥ።';

  @override
  String gateName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'teal': 'አረንጓዴ በር',
      'pink': 'ሐምራዊ በር',
      'saffron': 'ቢጫ በር',
      'clay': 'የሸክላ በር',
      'blue': 'ሰማያዊ በር',
      'other': 'የሌሊት በር',
    });
    return '$_temp0';
  }

  @override
  String get useIcon => 'ይህን ምልክት ተጠቀም';

  @override
  String get iconNotChanged => 'ምልክቱ አልተቀየረም። እንደገና ሞክር።';

  @override
  String get homeWidget => 'የመነሻ ገጽ መግብር';

  @override
  String get homeWidgetBody => 'በየጠዋቱ በስልክህ ላይ አዲስ ቃል። ያለ ኢንተርኔት ይሠራል።';

  @override
  String get addWidget => 'መግብር ጨምር';

  @override
  String get addWidgetHow =>
      'በመነሻ ገጽህ ባዶ ቦታ ላይ ተጭነህ ያዝ፣ መግብሮችን ምረጥ፣ ከዚያ የሐረሪ መዝገበ ቃላትን።';

  @override
  String get sceneOpen => 'የሐረሪ ቤትን ጎብኝ';

  @override
  String get sceneTitle => 'በቤት ውስጥ';

  @override
  String get sceneHint => 'ቃላትን ለማግኘት የመደመር ምልክቶችን ንካ።';

  @override
  String sceneFound(int n, int total) {
    return 'ከ$total $n ተገኝተዋል';
  }

  @override
  String get scenePicture => 'የባህላዊ ሐረሪ ቤት ክፍል ሥዕል';

  @override
  String get seeWord => 'ቃሉን ተመልከት';

  @override
  String get share => 'አጋራ';
}
