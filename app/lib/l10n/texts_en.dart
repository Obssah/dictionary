// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextsEn extends Texts {
  TextsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Harari Dictionary';

  @override
  String get continueLabel => 'Continue';

  @override
  String get skip => 'Skip';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get tryAgain => 'Try again';

  @override
  String get check => 'Check';

  @override
  String get sampleLetters => 'Sample letters, not Harari';

  @override
  String get playSound => 'Play sound';

  @override
  String get playSlowly => 'Play slowly';

  @override
  String get noSound => 'No recording yet';

  @override
  String stepOf(int n, int total) {
    return '$n of $total';
  }

  @override
  String get tabLearn => 'Learn';

  @override
  String get tabDictionary => 'Dictionary';

  @override
  String get tabPractice => 'Practice';

  @override
  String get tabCulture => 'Culture';

  @override
  String get tabMe => 'Me';

  @override
  String get welcomeTitle => 'Hear it, read it, speak it';

  @override
  String get welcomeBody =>
      'A Harari dictionary where every word is a small lesson. Free, with no ads, and it works offline.';

  @override
  String get startLearning => 'Start learning';

  @override
  String get lookUpFirst => 'Look up a word first';

  @override
  String get languageTitle => 'Which language should we explain in?';

  @override
  String get languageBody =>
      'Meanings and menus use this language. You can change it later.';

  @override
  String get whyTitle => 'Why are you learning Harari?';

  @override
  String get whyBody => 'This stays on your phone.';

  @override
  String get whyFamily => 'To speak with my family';

  @override
  String get whyLive => 'I live in Harar or nearby';

  @override
  String get whyVisit => 'I am visiting Harar';

  @override
  String get whySchool => 'For school, work or research';

  @override
  String get whyLove => 'I love languages';

  @override
  String get readTitle => 'Can you read these letters?';

  @override
  String get readNotYet => 'Not yet';

  @override
  String get readNotYetHint => 'Always show the Latin reading';

  @override
  String get readLittle => 'A little';

  @override
  String get readLittleHint => 'Hide it for letters I have learned';

  @override
  String get readYes => 'Yes, easily';

  @override
  String get readYesHint => 'Hide the Latin reading';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String minutes(int n) {
    return '$n min';
  }

  @override
  String get createPlan => 'Create my plan';

  @override
  String lessonNumber(int n) {
    return 'Lesson $n';
  }

  @override
  String aboutMinutes(int n) {
    return 'About $n minutes';
  }

  @override
  String get startLesson => 'Start lesson';

  @override
  String get continueLesson => 'Continue';

  @override
  String wordsToReview(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words to review',
      one: '1 word to review',
    );
    return '$_temp0';
  }

  @override
  String get nothingToReview => 'Nothing to review today';

  @override
  String get nothingToReviewHint => 'Learned words come back here';

  @override
  String get wordOfDay => 'Word of the day';

  @override
  String get yourJourney => 'Your journey';

  @override
  String unitsDone(int n, int total) {
    return '$n of $total units finished';
  }

  @override
  String get scriptTitle => 'Script and sounds';

  @override
  String get scriptHint => 'Learn the letters, one row at a time';

  @override
  String daysInRow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get allFinished => 'You finished every lesson';

  @override
  String get allFinishedHint => 'Keep your words fresh with reviews.';

  @override
  String get journeyTitle => 'Jugol Journey';

  @override
  String get journeyBody =>
      'Enter by a gate, cross the city, leave by the next.';

  @override
  String unitTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'U01': 'Greetings at the gate',
      'U02': 'The family house',
      'U03': 'At the market',
      'U04': 'Over coffee',
      'U05': 'Around the city',
      'U06': 'Time and days',
      'U07': 'Body and feelings',
      'U08': 'Nature and animals',
      'U09': 'Daily life',
      'U10': 'Describing things',
      'other': '$unit',
    });
    return '$_temp0';
  }

  @override
  String unitAim(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'U01': 'Greet, thank and say your name',
      'U02': 'Introduce your family and home',
      'U03': 'Ask a price and buy',
      'U04': 'Offer, accept and refuse',
      'U05': 'Ask the way',
      'U06': 'Say when',
      'U07': 'Say what is wrong',
      'U08': 'Describe what you see',
      'U09': 'Talk about your day',
      'U10': 'Compare and connect ideas',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String lessonsDone(int n, int total) {
    return '$n of $total lessons';
  }

  @override
  String get complete => 'Complete';

  @override
  String get finishBefore =>
      'Finish the unit before this one, or take a short test to skip ahead.';

  @override
  String get takeTest => 'Take the short test';

  @override
  String get testPassed => 'You can skip this unit';

  @override
  String get testNotPassed => 'Start with the first lesson';

  @override
  String testResult(int n, int total) {
    return '$n of $total right at the first try.';
  }

  @override
  String get dialogueLesson => 'Dialogue';

  @override
  String get newWords => 'New words';

  @override
  String get newLetters => 'A row of letters';

  @override
  String get readDialogue => 'Read the conversation';

  @override
  String get whatMeans => 'What does this mean?';

  @override
  String get whichWord => 'Which one means this?';

  @override
  String get whatHear => 'What do you hear?';

  @override
  String get whichSound => 'How does this letter sound?';

  @override
  String get whichLetter => 'Which letter sounds like this?';

  @override
  String get matchPairs => 'Match the pairs';

  @override
  String get buildSentence => 'Build this sentence';

  @override
  String get tapWords => 'Tap the words in order';

  @override
  String get typeWord => 'Write this in Harari';

  @override
  String get typeHear => 'Type what you hear';

  @override
  String get typeHint => 'Latin letters or Ethiopic. Both are accepted.';

  @override
  String get traceLetter => 'Trace the letter';

  @override
  String get traceHint => 'Follow the grey shape with your finger.';

  @override
  String get clear => 'Clear';

  @override
  String get done => 'Done';

  @override
  String get yourTurn => 'Your turn to answer';

  @override
  String get answerRight => 'That’s right';

  @override
  String get answerClose => 'Accepted. The usual spelling is:';

  @override
  String get answerNotYet => 'Not yet';

  @override
  String get theAnswerIs => 'The answer is:';

  @override
  String get comesBack => 'It comes back later in this lesson.';

  @override
  String get gotIt => 'Got it';

  @override
  String get leaveTitle => 'Leave this lesson?';

  @override
  String get leaveBody =>
      'This lesson starts again next time. Your other progress is safe.';

  @override
  String get leave => 'Leave';

  @override
  String get stay => 'Stay';

  @override
  String basketGrew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Your basket grew by $n words',
      one: 'Your basket grew by 1 word',
    );
    return '$_temp0';
  }

  @override
  String get lessonFinished => 'Lesson finished';

  @override
  String get firstTry => 'right at the first try';

  @override
  String get inARow => 'in a row';

  @override
  String get comeBackTomorrow => 'New words come back for review soon.';

  @override
  String get searchHint => 'Search in any language';

  @override
  String get alphabet => 'Alphabet';

  @override
  String get verbTables => 'Verb tables';

  @override
  String get grammar => 'Grammar';

  @override
  String get myWords => 'My words';

  @override
  String get topics => 'Topics';

  @override
  String get words => 'Words';

  @override
  String get sentences => 'Sentences';

  @override
  String noMatch(String typed) {
    return 'No match for “$typed”';
  }

  @override
  String get didYouMean => 'Did you mean:';

  @override
  String get noMatchHelp =>
      'You can search in Harari, English, Amharic or Afaan Oromo.';

  @override
  String partOfSpeech(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'noun': 'Noun',
      'verb': 'Verb',
      'adjective': 'Adjective',
      'adverb': 'Adverb',
      'number': 'Number',
      'phrase': 'Phrase',
      'particle': 'Particle',
      'conjunction': 'Conjunction',
      'preposition': 'Preposition',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String tone(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'neutral': 'Neutral tone',
      'informal': 'Informal',
      'respectful': 'Respectful',
      'religious': 'Religious',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String gender(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'masculine': 'Masculine',
      'feminine': 'Feminine',
      'both': 'Masculine or feminine',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String addressedTo(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'a_man': 'Said to a man',
      'a_woman': 'Said to a woman',
      'an_elder': 'Said to an elder',
      'a_child': 'Said to a child',
      'a_group': 'Said to a group',
      'other': 'Said to anyone',
    });
    return '$_temp0';
  }

  @override
  String get plural => 'Plural';

  @override
  String get otherForms => 'Other forms';

  @override
  String get examples => 'Examples';

  @override
  String get wordByWord => 'Word by word';

  @override
  String get literalMeaning => 'Literally';

  @override
  String get verbRoot => 'Verb root';

  @override
  String get whatItTeaches => 'What it teaches';

  @override
  String get whenToSayIt => 'When to say it';

  @override
  String get harariWords => 'Harari words';

  @override
  String get saveWord => 'Save word';

  @override
  String get removeWord => 'Remove from saved';

  @override
  String get showReading => 'Show the reading';

  @override
  String get notHere => 'This is not in the app';

  @override
  String tense(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'present': 'Present',
      'past': 'Past',
      'command': 'Command',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String person(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'I': 'I',
      'youman': 'you (to a man)',
      'youwoman': 'you (to a woman)',
      'youelder': 'you (to an elder)',
      'yougroup': 'you (to a group)',
      'he': 'he',
      'she': 'she',
      'we': 'we',
      'they': 'they',
      'other': '$value',
    });
    return '$_temp0';
  }

  @override
  String get notAdded => 'Not added yet';

  @override
  String get alphabetBody =>
      'Each row is a consonant. Each column changes its vowel.';

  @override
  String get itsForms => 'All its forms';

  @override
  String get inAWord => 'In a word';

  @override
  String get practiseRow => 'Practise this row';

  @override
  String get grammarBody =>
      'Examples from Harari speakers. A rule appears when reviewers agree on it.';

  @override
  String get startReview => 'Start review';

  @override
  String get practiceTitle => 'Practice';

  @override
  String get allDoneToday => 'All done for today';

  @override
  String get finishLessonFirst =>
      'Finish one lesson first. Its words come back here.';

  @override
  String get practiseSaved => 'Practise saved words';

  @override
  String get practiseAny => 'Practise words I know';

  @override
  String get showMeaning => 'Show the meaning';

  @override
  String get howWell => 'How well did you know it?';

  @override
  String get rateAgain => 'Again';

  @override
  String get rateHard => 'Hard';

  @override
  String get rateGood => 'Good';

  @override
  String get rateEasy => 'Easy';

  @override
  String gapDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String gapHours(int n) {
    return '$n h';
  }

  @override
  String get reviewDone => 'Review finished';

  @override
  String wordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterReview => 'To review';

  @override
  String get filterSaved => 'Saved';

  @override
  String get emptyWords => 'Words you learn or save appear here.';

  @override
  String get cultureTitle => 'Harar, inside the walls';

  @override
  String get cultureBody => 'Places, customs and stories behind the words.';

  @override
  String get waitingAdvisers => 'Harari advisers will write this story.';

  @override
  String source(String name) {
    return 'Source: $name';
  }

  @override
  String get proverbs => 'Proverbs';

  @override
  String get progressTitle => 'Your progress';

  @override
  String get statWords => 'words';

  @override
  String get statDays => 'days in a row';

  @override
  String get statMonth => 'min this month';

  @override
  String get thisWeek => 'This week';

  @override
  String goalLine(int n) {
    return 'Minutes each day. Your goal is $n.';
  }

  @override
  String get firstWeek => 'Your first week starts today.';

  @override
  String get achievements => 'Baskets';

  @override
  String get achievementsBody => 'Every basket you finish stays on your wall.';

  @override
  String badge(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'words': 'First ten words',
      'hundred': 'A hundred words',
      'week': 'Seven days',
      'letters': 'The alphabet',
      'unit': 'First gate',
      'reviews': 'Fifty reviews remembered',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get settings => 'Settings';

  @override
  String get savedHere => 'Your progress is saved on this phone only.';

  @override
  String get explainIn => 'Explain in';

  @override
  String get latinReading => 'Latin reading';

  @override
  String get readingAlways => 'Always shown';

  @override
  String get readingFades => 'Fades as I learn';

  @override
  String get readingHidden => 'Hidden, tap to show';

  @override
  String get showArabic => 'Show Arabic script';

  @override
  String get listeningSteps => 'Listening exercises';

  @override
  String get speakingSteps => 'Speaking exercises';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get exportProgress => 'Save a copy of my progress';

  @override
  String get bringBack => 'Open a saved copy';

  @override
  String get bringBackAsk => 'Use this copy?';

  @override
  String bringBackBody(String date, int words, int lessons) {
    return 'Made on: $date\nWords: $words\nFinished lessons: $lessons\n\nIt replaces the progress on this phone.';
  }

  @override
  String get bringBackYes => 'Use the copy';

  @override
  String get broughtBack => 'Your progress is back.';

  @override
  String get notACopy =>
      'This file is not a whole copy of your progress, or a newer app made it. Nothing was changed.';

  @override
  String get deleteProgress => 'Delete my progress';

  @override
  String get deleteAsk => 'Delete all progress?';

  @override
  String get deleteBody =>
      'Your words, reviews and finished lessons are removed from this phone. This cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get about => 'About';

  @override
  String contentVersion(String version) {
    return 'Content: $version';
  }

  @override
  String get help => 'Help';

  @override
  String get helpLettersQ => 'I cannot read the Harari letters';

  @override
  String helpLettersA(String reading, String script) {
    return 'You do not need to. Each word also has a Latin reading. In Settings, “$reading” is where you choose when to see it. To learn the letters, open “$script” on the Learn page.';
  }

  @override
  String get helpSilentQ => 'I hear nothing';

  @override
  String get helpSilentA =>
      'Turn up the volume of your phone. A loudspeaker with an × means that nobody has recorded this word yet.';

  @override
  String get helpQuietQ => 'I cannot listen or speak right now';

  @override
  String helpQuietA(String button, String listening, String speaking) {
    return 'In a listening exercise, choose “$button”. To leave such exercises out for longer, turn off “$listening” or “$speaking” in Settings.';
  }

  @override
  String get helpAgainQ => 'Why do old words come back?';

  @override
  String get helpAgainA =>
      'So that you keep them. The app asks a word again just before you might forget it. Words you know well come back less and less often.';

  @override
  String get helpMissedQ => 'I missed a day';

  @override
  String get helpMissedA =>
      'Your words and lessons stay. After six days of learning in a row, one missed day is a rest day, and your row goes on.';

  @override
  String get helpPhoneQ => 'I have a new phone';

  @override
  String helpPhoneA(String save, String open) {
    return 'On the old phone, open Settings, choose “$save” and send the file to yourself. On the new phone, choose “$open” in Settings and pick that file.';
  }

  @override
  String get helpReminderQ => 'The reminder does not come';

  @override
  String get helpReminderA =>
      'Allow notifications for this app in your phone’s settings. To spare the battery, the reminder may come up to an hour late.';

  @override
  String get helpWrongQ => 'Something in the app is wrong';

  @override
  String helpWrongA(String report) {
    return 'Please tell us. On the page of a word, choose “$report”.';
  }

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyShort => 'The app collects nothing about you.';

  @override
  String get privacyProgress =>
      'Your progress, saved words and settings stay on this phone. There is no account. In Settings you can copy or delete your progress.';

  @override
  String get privacyVoice =>
      'The microphone is used only while you record yourself. The recording is deleted when you leave the page.';

  @override
  String get privacyNone =>
      'There are no ads, and nobody follows what you do. The app works without internet.';

  @override
  String get privacyShare =>
      'When you share a word or report a problem, you choose where it goes. Reports on GitHub can be read by everyone.';

  @override
  String get credits => 'Thanks to';

  @override
  String get creditsNobody =>
      'The Harari in this app comes from native speakers. Those who want to be named will stand here.';

  @override
  String get creditsLicence =>
      'Words and sentences: CC BY-SA 4.0. You may use and share them if you name Harari Dictionary and keep this licence. Voices belong to the speakers.';

  @override
  String get licences => 'Licences';

  @override
  String get errorTitle => 'The lessons did not open';

  @override
  String get errorBody =>
      'Your progress is safe. Close the app and open it again. If this comes back, install the newest version.';

  @override
  String get damagedTitle => 'Your progress could not be read';

  @override
  String get damagedBody =>
      'The file with your words and lessons is damaged, so you start fresh. The old file is still on this phone.';

  @override
  String get sayIt => 'Say it, then compare';

  @override
  String get sayItHint => 'Listen, record yourself, and hear both.';

  @override
  String get nativeSpeaker => 'Native speaker';

  @override
  String get you => 'You';

  @override
  String get recordMe => 'Record me';

  @override
  String get recordAgain => 'Record again';

  @override
  String get stopRecording => 'Stop recording';

  @override
  String get playMine => 'Play my recording';

  @override
  String get recordingStays =>
      'Your recording stays on this phone. It is deleted when you leave.';

  @override
  String get soundsRight => 'Sounds right';

  @override
  String get cannotSpeak => 'I can’t speak now';

  @override
  String get cannotListen => 'I can’t listen now';

  @override
  String get noMicrophone =>
      'The app may not use the microphone. Allow it in your phone’s settings, or skip this step.';

  @override
  String get shareWord => 'Share this word';

  @override
  String get cardColour => 'Card colour';

  @override
  String get sharePicture => 'Share picture';

  @override
  String get savePicture => 'Save to phone';

  @override
  String get pictureSaved => 'Saved to your photos.';

  @override
  String get pictureNotSaved => 'Could not save. Allow access to photos.';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reportWhat => 'What is wrong?';

  @override
  String reportKind(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'meaning': 'The meaning',
      'spelling': 'The spelling',
      'sound': 'The sound',
      'tone': 'How it is used',
      'other': 'Something else',
    });
    return '$_temp0';
  }

  @override
  String get reportMore => 'What should it be? You may leave this empty.';

  @override
  String get reportPublic =>
      'Reports are public. Please do not write your name or phone number.';

  @override
  String get reportOpen => 'Open the report page';

  @override
  String get reportOther => 'Send it another way';

  @override
  String get reportNoPage => 'The page did not open. Send it another way.';

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String reminderAt(String time) {
    return 'Every day at $time';
  }

  @override
  String get reminderLimit => 'Choose a time between 6:00 and 20:00.';

  @override
  String get reminderDenied =>
      'Allow notifications in your phone’s settings first.';

  @override
  String get reminderTitle => 'Time for a little Harari';

  @override
  String get reminderNew => 'A new lesson is ready.';

  @override
  String get appIcon => 'App icon';

  @override
  String get appIconBody => 'Pick the wall colour you like.';

  @override
  String gateName(String value) {
    String _temp0 = intl.Intl.selectLogic(value, {
      'teal': 'Teal gate',
      'pink': 'Pink gate',
      'saffron': 'Saffron gate',
      'clay': 'Clay gate',
      'blue': 'Blue gate',
      'other': 'Night gate',
    });
    return '$_temp0';
  }

  @override
  String get useIcon => 'Use this icon';

  @override
  String get iconNotChanged => 'The icon did not change. Try again.';

  @override
  String get homeWidget => 'Home-screen widget';

  @override
  String get homeWidgetBody =>
      'A new word on your phone each morning. It works offline.';

  @override
  String get addWidget => 'Add widget';

  @override
  String get addWidgetHow =>
      'Press and hold an empty place on your home screen, choose Widgets, then Harari Dictionary.';

  @override
  String get sceneOpen => 'Explore a Harari house';

  @override
  String get sceneTitle => 'In the house';

  @override
  String get sceneHint => 'Tap the plus signs to find words.';

  @override
  String sceneFound(int n, int total) {
    return 'Found $n of $total';
  }

  @override
  String get scenePicture => 'Drawing of a room in a traditional Harari house';

  @override
  String get seeWord => 'See word';

  @override
  String get share => 'Share';
}
