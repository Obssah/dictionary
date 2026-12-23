import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'texts_am.dart';
import 'texts_en.dart';
import 'texts_om.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Texts
/// returned by `Texts.of(context)`.
///
/// Applications need to include `Texts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Texts.localizationsDelegates,
///   supportedLocales: Texts.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Texts.supportedLocales
/// property.
abstract class Texts {
  Texts(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Texts of(BuildContext context) {
    return Localizations.of<Texts>(context, Texts)!;
  }

  static const LocalizationsDelegate<Texts> delegate = _TextsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Harari Dictionary'**
  String get appName;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @sampleLetters.
  ///
  /// In en, this message translates to:
  /// **'Sample letters, not Harari'**
  String get sampleLetters;

  /// No description provided for @playSound.
  ///
  /// In en, this message translates to:
  /// **'Play sound'**
  String get playSound;

  /// No description provided for @playSlowly.
  ///
  /// In en, this message translates to:
  /// **'Play slowly'**
  String get playSlowly;

  /// No description provided for @noSound.
  ///
  /// In en, this message translates to:
  /// **'No recording yet'**
  String get noSound;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String stepOf(int n, int total);

  /// No description provided for @tabLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tabLearn;

  /// No description provided for @tabDictionary.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get tabDictionary;

  /// No description provided for @tabPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get tabPractice;

  /// No description provided for @tabCulture.
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get tabCulture;

  /// No description provided for @tabMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get tabMe;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hear it, read it, speak it'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A Harari dictionary where every word is a small lesson. Free, with no ads, and it works offline.'**
  String get welcomeBody;

  /// No description provided for @startLearning.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get startLearning;

  /// No description provided for @lookUpFirst.
  ///
  /// In en, this message translates to:
  /// **'Look up a word first'**
  String get lookUpFirst;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Which language should we explain in?'**
  String get languageTitle;

  /// No description provided for @languageBody.
  ///
  /// In en, this message translates to:
  /// **'Meanings and menus use this language. You can change it later.'**
  String get languageBody;

  /// No description provided for @whyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you learning Harari?'**
  String get whyTitle;

  /// No description provided for @whyBody.
  ///
  /// In en, this message translates to:
  /// **'This stays on your phone.'**
  String get whyBody;

  /// No description provided for @whyFamily.
  ///
  /// In en, this message translates to:
  /// **'To speak with my family'**
  String get whyFamily;

  /// No description provided for @whyLive.
  ///
  /// In en, this message translates to:
  /// **'I live in Harar or nearby'**
  String get whyLive;

  /// No description provided for @whyVisit.
  ///
  /// In en, this message translates to:
  /// **'I am visiting Harar'**
  String get whyVisit;

  /// No description provided for @whySchool.
  ///
  /// In en, this message translates to:
  /// **'For school, work or research'**
  String get whySchool;

  /// No description provided for @whyLove.
  ///
  /// In en, this message translates to:
  /// **'I love languages'**
  String get whyLove;

  /// No description provided for @readTitle.
  ///
  /// In en, this message translates to:
  /// **'Can you read these letters?'**
  String get readTitle;

  /// No description provided for @readNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get readNotYet;

  /// No description provided for @readNotYetHint.
  ///
  /// In en, this message translates to:
  /// **'Always show the Latin reading'**
  String get readNotYetHint;

  /// No description provided for @readLittle.
  ///
  /// In en, this message translates to:
  /// **'A little'**
  String get readLittle;

  /// No description provided for @readLittleHint.
  ///
  /// In en, this message translates to:
  /// **'Hide it for letters I have learned'**
  String get readLittleHint;

  /// No description provided for @readYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, easily'**
  String get readYes;

  /// No description provided for @readYesHint.
  ///
  /// In en, this message translates to:
  /// **'Hide the Latin reading'**
  String get readYesHint;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoal;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutes(int n);

  /// No description provided for @createPlan.
  ///
  /// In en, this message translates to:
  /// **'Create my plan'**
  String get createPlan;

  /// No description provided for @lessonNumber.
  ///
  /// In en, this message translates to:
  /// **'Lesson {n}'**
  String lessonNumber(int n);

  /// No description provided for @aboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {n} minutes'**
  String aboutMinutes(int n);

  /// No description provided for @startLesson.
  ///
  /// In en, this message translates to:
  /// **'Start lesson'**
  String get startLesson;

  /// No description provided for @continueLesson.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLesson;

  /// No description provided for @wordsToReview.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 word to review} other{{n} words to review}}'**
  String wordsToReview(int n);

  /// No description provided for @nothingToReview.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review today'**
  String get nothingToReview;

  /// No description provided for @nothingToReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Learned words come back here'**
  String get nothingToReviewHint;

  /// No description provided for @wordOfDay.
  ///
  /// In en, this message translates to:
  /// **'Word of the day'**
  String get wordOfDay;

  /// No description provided for @yourJourney.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get yourJourney;

  /// No description provided for @unitsDone.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} units finished'**
  String unitsDone(int n, int total);

  /// No description provided for @scriptTitle.
  ///
  /// In en, this message translates to:
  /// **'Script and sounds'**
  String get scriptTitle;

  /// No description provided for @scriptHint.
  ///
  /// In en, this message translates to:
  /// **'Learn the letters, one row at a time'**
  String get scriptHint;

  /// No description provided for @daysInRow.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String daysInRow(int n);

  /// No description provided for @allFinished.
  ///
  /// In en, this message translates to:
  /// **'You finished every lesson'**
  String get allFinished;

  /// No description provided for @allFinishedHint.
  ///
  /// In en, this message translates to:
  /// **'Keep your words fresh with reviews.'**
  String get allFinishedHint;

  /// No description provided for @journeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Jugol Journey'**
  String get journeyTitle;

  /// No description provided for @journeyBody.
  ///
  /// In en, this message translates to:
  /// **'Enter by a gate, cross the city, leave by the next.'**
  String get journeyBody;

  /// No description provided for @unitTitle.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, U01{Greetings at the gate} U02{The family house} U03{At the market} U04{Over coffee} U05{Around the city} U06{Time and days} U07{Body and feelings} U08{Nature and animals} U09{Daily life} U10{Describing things} other{{unit}}}'**
  String unitTitle(String unit);

  /// No description provided for @unitAim.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, U01{Greet, thank and say your name} U02{Introduce your family and home} U03{Ask a price and buy} U04{Offer, accept and refuse} U05{Ask the way} U06{Say when} U07{Say what is wrong} U08{Describe what you see} U09{Talk about your day} U10{Compare and connect ideas} other{}}'**
  String unitAim(String unit);

  /// No description provided for @lessonsDone.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} lessons'**
  String lessonsDone(int n, int total);

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @finishBefore.
  ///
  /// In en, this message translates to:
  /// **'Finish the unit before this one, or take a short test to skip ahead.'**
  String get finishBefore;

  /// No description provided for @takeTest.
  ///
  /// In en, this message translates to:
  /// **'Take the short test'**
  String get takeTest;

  /// No description provided for @testPassed.
  ///
  /// In en, this message translates to:
  /// **'You can skip this unit'**
  String get testPassed;

  /// No description provided for @testNotPassed.
  ///
  /// In en, this message translates to:
  /// **'Start with the first lesson'**
  String get testNotPassed;

  /// No description provided for @testResult.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} right at the first try.'**
  String testResult(int n, int total);

  /// No description provided for @dialogueLesson.
  ///
  /// In en, this message translates to:
  /// **'Dialogue'**
  String get dialogueLesson;

  /// No description provided for @newWords.
  ///
  /// In en, this message translates to:
  /// **'New words'**
  String get newWords;

  /// No description provided for @newLetters.
  ///
  /// In en, this message translates to:
  /// **'A row of letters'**
  String get newLetters;

  /// No description provided for @readDialogue.
  ///
  /// In en, this message translates to:
  /// **'Read the conversation'**
  String get readDialogue;

  /// No description provided for @whatMeans.
  ///
  /// In en, this message translates to:
  /// **'What does this mean?'**
  String get whatMeans;

  /// No description provided for @whichWord.
  ///
  /// In en, this message translates to:
  /// **'Which one means this?'**
  String get whichWord;

  /// No description provided for @whatHear.
  ///
  /// In en, this message translates to:
  /// **'What do you hear?'**
  String get whatHear;

  /// No description provided for @whichSound.
  ///
  /// In en, this message translates to:
  /// **'How does this letter sound?'**
  String get whichSound;

  /// No description provided for @whichLetter.
  ///
  /// In en, this message translates to:
  /// **'Which letter sounds like this?'**
  String get whichLetter;

  /// No description provided for @matchPairs.
  ///
  /// In en, this message translates to:
  /// **'Match the pairs'**
  String get matchPairs;

  /// No description provided for @buildSentence.
  ///
  /// In en, this message translates to:
  /// **'Build this sentence'**
  String get buildSentence;

  /// No description provided for @tapWords.
  ///
  /// In en, this message translates to:
  /// **'Tap the words in order'**
  String get tapWords;

  /// No description provided for @typeWord.
  ///
  /// In en, this message translates to:
  /// **'Write this in Harari'**
  String get typeWord;

  /// No description provided for @typeHear.
  ///
  /// In en, this message translates to:
  /// **'Type what you hear'**
  String get typeHear;

  /// No description provided for @typeHint.
  ///
  /// In en, this message translates to:
  /// **'Latin letters or Ethiopic. Both are accepted.'**
  String get typeHint;

  /// No description provided for @traceLetter.
  ///
  /// In en, this message translates to:
  /// **'Trace the letter'**
  String get traceLetter;

  /// No description provided for @traceHint.
  ///
  /// In en, this message translates to:
  /// **'Follow the grey shape with your finger.'**
  String get traceHint;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn to answer'**
  String get yourTurn;

  /// No description provided for @answerRight.
  ///
  /// In en, this message translates to:
  /// **'That’s right'**
  String get answerRight;

  /// No description provided for @answerClose.
  ///
  /// In en, this message translates to:
  /// **'Accepted. The usual spelling is:'**
  String get answerClose;

  /// No description provided for @answerNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get answerNotYet;

  /// No description provided for @theAnswerIs.
  ///
  /// In en, this message translates to:
  /// **'The answer is:'**
  String get theAnswerIs;

  /// No description provided for @comesBack.
  ///
  /// In en, this message translates to:
  /// **'It comes back later in this lesson.'**
  String get comesBack;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this lesson?'**
  String get leaveTitle;

  /// No description provided for @leaveBody.
  ///
  /// In en, this message translates to:
  /// **'This lesson starts again next time. Your other progress is safe.'**
  String get leaveBody;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @basketGrew.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Your basket grew by 1 word} other{Your basket grew by {n} words}}'**
  String basketGrew(int n);

  /// No description provided for @lessonFinished.
  ///
  /// In en, this message translates to:
  /// **'Lesson finished'**
  String get lessonFinished;

  /// No description provided for @firstTry.
  ///
  /// In en, this message translates to:
  /// **'right at the first try'**
  String get firstTry;

  /// No description provided for @inARow.
  ///
  /// In en, this message translates to:
  /// **'in a row'**
  String get inARow;

  /// No description provided for @comeBackTomorrow.
  ///
  /// In en, this message translates to:
  /// **'New words come back for review soon.'**
  String get comeBackTomorrow;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in any language'**
  String get searchHint;

  /// No description provided for @alphabet.
  ///
  /// In en, this message translates to:
  /// **'Alphabet'**
  String get alphabet;

  /// No description provided for @verbTables.
  ///
  /// In en, this message translates to:
  /// **'Verb tables'**
  String get verbTables;

  /// No description provided for @grammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get grammar;

  /// No description provided for @myWords.
  ///
  /// In en, this message translates to:
  /// **'My words'**
  String get myWords;

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get words;

  /// No description provided for @sentences.
  ///
  /// In en, this message translates to:
  /// **'Sentences'**
  String get sentences;

  /// No description provided for @noMatch.
  ///
  /// In en, this message translates to:
  /// **'No match for “{typed}”'**
  String noMatch(String typed);

  /// No description provided for @didYouMean.
  ///
  /// In en, this message translates to:
  /// **'Did you mean:'**
  String get didYouMean;

  /// No description provided for @noMatchHelp.
  ///
  /// In en, this message translates to:
  /// **'You can search in Harari, English, Amharic or Afaan Oromo.'**
  String get noMatchHelp;

  /// No description provided for @partOfSpeech.
  ///
  /// In en, this message translates to:
  /// **'{value, select, noun{Noun} verb{Verb} adjective{Adjective} adverb{Adverb} number{Number} phrase{Phrase} particle{Particle} conjunction{Conjunction} preposition{Preposition} other{{value}}}'**
  String partOfSpeech(String value);

  /// No description provided for @tone.
  ///
  /// In en, this message translates to:
  /// **'{value, select, neutral{Neutral tone} informal{Informal} respectful{Respectful} religious{Religious} other{{value}}}'**
  String tone(String value);

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'{value, select, masculine{Masculine} feminine{Feminine} both{Masculine or feminine} other{}}'**
  String gender(String value);

  /// No description provided for @addressedTo.
  ///
  /// In en, this message translates to:
  /// **'{value, select, a_man{Said to a man} a_woman{Said to a woman} an_elder{Said to an elder} a_child{Said to a child} a_group{Said to a group} other{Said to anyone}}'**
  String addressedTo(String value);

  /// No description provided for @plural.
  ///
  /// In en, this message translates to:
  /// **'Plural'**
  String get plural;

  /// No description provided for @otherForms.
  ///
  /// In en, this message translates to:
  /// **'Other forms'**
  String get otherForms;

  /// No description provided for @examples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get examples;

  /// No description provided for @wordByWord.
  ///
  /// In en, this message translates to:
  /// **'Word by word'**
  String get wordByWord;

  /// No description provided for @literalMeaning.
  ///
  /// In en, this message translates to:
  /// **'Literally'**
  String get literalMeaning;

  /// No description provided for @verbRoot.
  ///
  /// In en, this message translates to:
  /// **'Verb root'**
  String get verbRoot;

  /// No description provided for @whatItTeaches.
  ///
  /// In en, this message translates to:
  /// **'What it teaches'**
  String get whatItTeaches;

  /// No description provided for @whenToSayIt.
  ///
  /// In en, this message translates to:
  /// **'When to say it'**
  String get whenToSayIt;

  /// No description provided for @harariWords.
  ///
  /// In en, this message translates to:
  /// **'Harari words'**
  String get harariWords;

  /// No description provided for @saveWord.
  ///
  /// In en, this message translates to:
  /// **'Save word'**
  String get saveWord;

  /// No description provided for @removeWord.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeWord;

  /// No description provided for @showReading.
  ///
  /// In en, this message translates to:
  /// **'Show the reading'**
  String get showReading;

  /// No description provided for @notHere.
  ///
  /// In en, this message translates to:
  /// **'This is not in the app'**
  String get notHere;

  /// No description provided for @tense.
  ///
  /// In en, this message translates to:
  /// **'{value, select, present{Present} past{Past} command{Command} other{{value}}}'**
  String tense(String value);

  /// No description provided for @person.
  ///
  /// In en, this message translates to:
  /// **'{value, select, I{I} youman{you (to a man)} youwoman{you (to a woman)} youelder{you (to an elder)} yougroup{you (to a group)} he{he} she{she} we{we} they{they} other{{value}}}'**
  String person(String value);

  /// No description provided for @notAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added yet'**
  String get notAdded;

  /// No description provided for @alphabetBody.
  ///
  /// In en, this message translates to:
  /// **'Each row is a consonant. Each column changes its vowel.'**
  String get alphabetBody;

  /// No description provided for @itsForms.
  ///
  /// In en, this message translates to:
  /// **'All its forms'**
  String get itsForms;

  /// No description provided for @inAWord.
  ///
  /// In en, this message translates to:
  /// **'In a word'**
  String get inAWord;

  /// No description provided for @practiseRow.
  ///
  /// In en, this message translates to:
  /// **'Practise this row'**
  String get practiseRow;

  /// No description provided for @grammarBody.
  ///
  /// In en, this message translates to:
  /// **'Examples from Harari speakers. A rule appears when reviewers agree on it.'**
  String get grammarBody;

  /// No description provided for @startReview.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get startReview;

  /// No description provided for @practiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceTitle;

  /// No description provided for @allDoneToday.
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get allDoneToday;

  /// No description provided for @finishLessonFirst.
  ///
  /// In en, this message translates to:
  /// **'Finish one lesson first. Its words come back here.'**
  String get finishLessonFirst;

  /// No description provided for @practiseSaved.
  ///
  /// In en, this message translates to:
  /// **'Practise saved words'**
  String get practiseSaved;

  /// No description provided for @practiseAny.
  ///
  /// In en, this message translates to:
  /// **'Practise words I know'**
  String get practiseAny;

  /// No description provided for @showMeaning.
  ///
  /// In en, this message translates to:
  /// **'Show the meaning'**
  String get showMeaning;

  /// No description provided for @howWell.
  ///
  /// In en, this message translates to:
  /// **'How well did you know it?'**
  String get howWell;

  /// No description provided for @rateAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get rateAgain;

  /// No description provided for @rateHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get rateHard;

  /// No description provided for @rateGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rateGood;

  /// No description provided for @rateEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get rateEasy;

  /// No description provided for @gapDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String gapDays(int n);

  /// No description provided for @gapHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String gapHours(int n);

  /// No description provided for @reviewDone.
  ///
  /// In en, this message translates to:
  /// **'Review finished'**
  String get reviewDone;

  /// No description provided for @wordsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 word} other{{n} words}}'**
  String wordsCount(int n);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterReview.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get filterReview;

  /// No description provided for @filterSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get filterSaved;

  /// No description provided for @emptyWords.
  ///
  /// In en, this message translates to:
  /// **'Words you learn or save appear here.'**
  String get emptyWords;

  /// No description provided for @cultureTitle.
  ///
  /// In en, this message translates to:
  /// **'Harar, inside the walls'**
  String get cultureTitle;

  /// No description provided for @cultureBody.
  ///
  /// In en, this message translates to:
  /// **'Places, customs and stories behind the words.'**
  String get cultureBody;

  /// No description provided for @waitingAdvisers.
  ///
  /// In en, this message translates to:
  /// **'Harari advisers will write this story.'**
  String get waitingAdvisers;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source: {name}'**
  String source(String name);

  /// No description provided for @proverbs.
  ///
  /// In en, this message translates to:
  /// **'Proverbs'**
  String get proverbs;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get progressTitle;

  /// No description provided for @statWords.
  ///
  /// In en, this message translates to:
  /// **'words'**
  String get statWords;

  /// No description provided for @statDays.
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get statDays;

  /// No description provided for @statMonth.
  ///
  /// In en, this message translates to:
  /// **'min this month'**
  String get statMonth;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @goalLine.
  ///
  /// In en, this message translates to:
  /// **'Minutes each day. Your goal is {n}.'**
  String goalLine(int n);

  /// No description provided for @firstWeek.
  ///
  /// In en, this message translates to:
  /// **'Your first week starts today.'**
  String get firstWeek;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Baskets'**
  String get achievements;

  /// No description provided for @achievementsBody.
  ///
  /// In en, this message translates to:
  /// **'Every basket you finish stays on your wall.'**
  String get achievementsBody;

  /// No description provided for @badge.
  ///
  /// In en, this message translates to:
  /// **'{value, select, words{First ten words} hundred{A hundred words} week{Seven days} letters{The alphabet} unit{First gate} reviews{Fifty reviews remembered} other{}}'**
  String badge(String value);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @savedHere.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved on this phone only.'**
  String get savedHere;

  /// No description provided for @explainIn.
  ///
  /// In en, this message translates to:
  /// **'Explain in'**
  String get explainIn;

  /// No description provided for @latinReading.
  ///
  /// In en, this message translates to:
  /// **'Latin reading'**
  String get latinReading;

  /// No description provided for @readingAlways.
  ///
  /// In en, this message translates to:
  /// **'Always shown'**
  String get readingAlways;

  /// No description provided for @readingFades.
  ///
  /// In en, this message translates to:
  /// **'Fades as I learn'**
  String get readingFades;

  /// No description provided for @readingHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden, tap to show'**
  String get readingHidden;

  /// No description provided for @showArabic.
  ///
  /// In en, this message translates to:
  /// **'Show Arabic script'**
  String get showArabic;

  /// No description provided for @listeningSteps.
  ///
  /// In en, this message translates to:
  /// **'Listening exercises'**
  String get listeningSteps;

  /// No description provided for @speakingSteps.
  ///
  /// In en, this message translates to:
  /// **'Speaking exercises'**
  String get speakingSteps;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @exportProgress.
  ///
  /// In en, this message translates to:
  /// **'Save a copy of my progress'**
  String get exportProgress;

  /// No description provided for @bringBack.
  ///
  /// In en, this message translates to:
  /// **'Open a saved copy'**
  String get bringBack;

  /// No description provided for @bringBackAsk.
  ///
  /// In en, this message translates to:
  /// **'Use this copy?'**
  String get bringBackAsk;

  /// No description provided for @bringBackBody.
  ///
  /// In en, this message translates to:
  /// **'Made on: {date}\nWords: {words}\nFinished lessons: {lessons}\n\nIt replaces the progress on this phone.'**
  String bringBackBody(String date, int words, int lessons);

  /// No description provided for @bringBackYes.
  ///
  /// In en, this message translates to:
  /// **'Use the copy'**
  String get bringBackYes;

  /// No description provided for @broughtBack.
  ///
  /// In en, this message translates to:
  /// **'Your progress is back.'**
  String get broughtBack;

  /// No description provided for @notACopy.
  ///
  /// In en, this message translates to:
  /// **'This file is not a whole copy of your progress, or a newer app made it. Nothing was changed.'**
  String get notACopy;

  /// No description provided for @deleteProgress.
  ///
  /// In en, this message translates to:
  /// **'Delete my progress'**
  String get deleteProgress;

  /// No description provided for @deleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete all progress?'**
  String get deleteAsk;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your words, reviews and finished lessons are removed from this phone. This cannot be undone.'**
  String get deleteBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @contentVersion.
  ///
  /// In en, this message translates to:
  /// **'Content: {version}'**
  String contentVersion(String version);

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @helpLettersQ.
  ///
  /// In en, this message translates to:
  /// **'I cannot read the Harari letters'**
  String get helpLettersQ;

  /// No description provided for @helpLettersA.
  ///
  /// In en, this message translates to:
  /// **'You do not need to. Each word also has a Latin reading. In Settings, “{reading}” is where you choose when to see it. To learn the letters, open “{script}” on the Learn page.'**
  String helpLettersA(String reading, String script);

  /// No description provided for @helpSilentQ.
  ///
  /// In en, this message translates to:
  /// **'I hear nothing'**
  String get helpSilentQ;

  /// No description provided for @helpSilentA.
  ///
  /// In en, this message translates to:
  /// **'Turn up the volume of your phone. A loudspeaker with an × means that nobody has recorded this word yet.'**
  String get helpSilentA;

  /// No description provided for @helpQuietQ.
  ///
  /// In en, this message translates to:
  /// **'I cannot listen or speak right now'**
  String get helpQuietQ;

  /// No description provided for @helpQuietA.
  ///
  /// In en, this message translates to:
  /// **'In a listening exercise, choose “{button}”. To leave such exercises out for longer, turn off “{listening}” or “{speaking}” in Settings.'**
  String helpQuietA(String button, String listening, String speaking);

  /// No description provided for @helpAgainQ.
  ///
  /// In en, this message translates to:
  /// **'Why do old words come back?'**
  String get helpAgainQ;

  /// No description provided for @helpAgainA.
  ///
  /// In en, this message translates to:
  /// **'So that you keep them. The app asks a word again just before you might forget it. Words you know well come back less and less often.'**
  String get helpAgainA;

  /// No description provided for @helpMissedQ.
  ///
  /// In en, this message translates to:
  /// **'I missed a day'**
  String get helpMissedQ;

  /// No description provided for @helpMissedA.
  ///
  /// In en, this message translates to:
  /// **'Your words and lessons stay. After six days of learning in a row, one missed day is a rest day, and your row goes on.'**
  String get helpMissedA;

  /// No description provided for @helpPhoneQ.
  ///
  /// In en, this message translates to:
  /// **'I have a new phone'**
  String get helpPhoneQ;

  /// No description provided for @helpPhoneA.
  ///
  /// In en, this message translates to:
  /// **'On the old phone, open Settings, choose “{save}” and send the file to yourself. On the new phone, choose “{open}” in Settings and pick that file.'**
  String helpPhoneA(String save, String open);

  /// No description provided for @helpReminderQ.
  ///
  /// In en, this message translates to:
  /// **'The reminder does not come'**
  String get helpReminderQ;

  /// No description provided for @helpReminderA.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for this app in your phone’s settings. To spare the battery, the reminder may come up to an hour late.'**
  String get helpReminderA;

  /// No description provided for @helpWrongQ.
  ///
  /// In en, this message translates to:
  /// **'Something in the app is wrong'**
  String get helpWrongQ;

  /// No description provided for @helpWrongA.
  ///
  /// In en, this message translates to:
  /// **'Please tell us. On the page of a word, choose “{report}”.'**
  String helpWrongA(String report);

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyShort.
  ///
  /// In en, this message translates to:
  /// **'The app collects nothing about you.'**
  String get privacyShort;

  /// No description provided for @privacyProgress.
  ///
  /// In en, this message translates to:
  /// **'Your progress, saved words and settings stay on this phone. There is no account. In Settings you can copy or delete your progress.'**
  String get privacyProgress;

  /// No description provided for @privacyVoice.
  ///
  /// In en, this message translates to:
  /// **'The microphone is used only while you record yourself. The recording is deleted when you leave the page.'**
  String get privacyVoice;

  /// No description provided for @privacyNone.
  ///
  /// In en, this message translates to:
  /// **'There are no ads, and nobody follows what you do. The app works without internet.'**
  String get privacyNone;

  /// No description provided for @privacyShare.
  ///
  /// In en, this message translates to:
  /// **'When you share a word or report a problem, you choose where it goes. Reports on GitHub can be read by everyone.'**
  String get privacyShare;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Thanks to'**
  String get credits;

  /// No description provided for @creditsNobody.
  ///
  /// In en, this message translates to:
  /// **'The Harari in this app comes from native speakers. Those who want to be named will stand here.'**
  String get creditsNobody;

  /// No description provided for @creditsLicence.
  ///
  /// In en, this message translates to:
  /// **'Words and sentences: CC BY-SA 4.0. You may use and share them if you name Harari Dictionary and keep this licence. Voices belong to the speakers.'**
  String get creditsLicence;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licences;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'The lessons did not open'**
  String get errorTitle;

  /// No description provided for @errorBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress is safe. Close the app and open it again. If this comes back, install the newest version.'**
  String get errorBody;

  /// No description provided for @damagedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress could not be read'**
  String get damagedTitle;

  /// No description provided for @damagedBody.
  ///
  /// In en, this message translates to:
  /// **'The file with your words and lessons is damaged, so you start fresh. The old file is still on this phone.'**
  String get damagedBody;

  /// No description provided for @sayIt.
  ///
  /// In en, this message translates to:
  /// **'Say it, then compare'**
  String get sayIt;

  /// No description provided for @sayItHint.
  ///
  /// In en, this message translates to:
  /// **'Listen, record yourself, and hear both.'**
  String get sayItHint;

  /// No description provided for @nativeSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Native speaker'**
  String get nativeSpeaker;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @recordMe.
  ///
  /// In en, this message translates to:
  /// **'Record me'**
  String get recordMe;

  /// No description provided for @recordAgain.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get recordAgain;

  /// No description provided for @stopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get stopRecording;

  /// No description provided for @playMine.
  ///
  /// In en, this message translates to:
  /// **'Play my recording'**
  String get playMine;

  /// No description provided for @recordingStays.
  ///
  /// In en, this message translates to:
  /// **'Your recording stays on this phone. It is deleted when you leave.'**
  String get recordingStays;

  /// No description provided for @soundsRight.
  ///
  /// In en, this message translates to:
  /// **'Sounds right'**
  String get soundsRight;

  /// No description provided for @cannotSpeak.
  ///
  /// In en, this message translates to:
  /// **'I can’t speak now'**
  String get cannotSpeak;

  /// No description provided for @cannotListen.
  ///
  /// In en, this message translates to:
  /// **'I can’t listen now'**
  String get cannotListen;

  /// No description provided for @noMicrophone.
  ///
  /// In en, this message translates to:
  /// **'The app may not use the microphone. Allow it in your phone’s settings, or skip this step.'**
  String get noMicrophone;

  /// No description provided for @shareWord.
  ///
  /// In en, this message translates to:
  /// **'Share this word'**
  String get shareWord;

  /// No description provided for @cardColour.
  ///
  /// In en, this message translates to:
  /// **'Card colour'**
  String get cardColour;

  /// No description provided for @sharePicture.
  ///
  /// In en, this message translates to:
  /// **'Share picture'**
  String get sharePicture;

  /// No description provided for @savePicture.
  ///
  /// In en, this message translates to:
  /// **'Save to phone'**
  String get savePicture;

  /// No description provided for @pictureSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your photos.'**
  String get pictureSaved;

  /// No description provided for @pictureNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Allow access to photos.'**
  String get pictureNotSaved;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @reportWhat.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get reportWhat;

  /// No description provided for @reportKind.
  ///
  /// In en, this message translates to:
  /// **'{value, select, meaning{The meaning} spelling{The spelling} sound{The sound} tone{How it is used} other{Something else}}'**
  String reportKind(String value);

  /// No description provided for @reportMore.
  ///
  /// In en, this message translates to:
  /// **'What should it be? You may leave this empty.'**
  String get reportMore;

  /// No description provided for @reportPublic.
  ///
  /// In en, this message translates to:
  /// **'Reports are public. Please do not write your name or phone number.'**
  String get reportPublic;

  /// No description provided for @reportOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the report page'**
  String get reportOpen;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Send it another way'**
  String get reportOther;

  /// No description provided for @reportNoPage.
  ///
  /// In en, this message translates to:
  /// **'The page did not open. Send it another way.'**
  String get reportNoPage;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @reminderAt.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String reminderAt(String time);

  /// No description provided for @reminderLimit.
  ///
  /// In en, this message translates to:
  /// **'Choose a time between 6:00 and 20:00.'**
  String get reminderLimit;

  /// No description provided for @reminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications in your phone’s settings first.'**
  String get reminderDenied;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a little Harari'**
  String get reminderTitle;

  /// No description provided for @reminderNew.
  ///
  /// In en, this message translates to:
  /// **'A new lesson is ready.'**
  String get reminderNew;

  /// No description provided for @appIcon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get appIcon;

  /// No description provided for @appIconBody.
  ///
  /// In en, this message translates to:
  /// **'Pick the wall colour you like.'**
  String get appIconBody;

  /// No description provided for @gateName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, teal{Teal gate} pink{Pink gate} saffron{Saffron gate} clay{Clay gate} blue{Blue gate} other{Night gate}}'**
  String gateName(String value);

  /// No description provided for @useIcon.
  ///
  /// In en, this message translates to:
  /// **'Use this icon'**
  String get useIcon;

  /// No description provided for @iconNotChanged.
  ///
  /// In en, this message translates to:
  /// **'The icon did not change. Try again.'**
  String get iconNotChanged;

  /// No description provided for @homeWidget.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widget'**
  String get homeWidget;

  /// No description provided for @homeWidgetBody.
  ///
  /// In en, this message translates to:
  /// **'A new word on your phone each morning. It works offline.'**
  String get homeWidgetBody;

  /// No description provided for @addWidget.
  ///
  /// In en, this message translates to:
  /// **'Add widget'**
  String get addWidget;

  /// No description provided for @addWidgetHow.
  ///
  /// In en, this message translates to:
  /// **'Press and hold an empty place on your home screen, choose Widgets, then Harari Dictionary.'**
  String get addWidgetHow;

  /// No description provided for @sceneOpen.
  ///
  /// In en, this message translates to:
  /// **'Explore a Harari house'**
  String get sceneOpen;

  /// No description provided for @sceneTitle.
  ///
  /// In en, this message translates to:
  /// **'In the house'**
  String get sceneTitle;

  /// No description provided for @sceneHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the plus signs to find words.'**
  String get sceneHint;

  /// No description provided for @sceneFound.
  ///
  /// In en, this message translates to:
  /// **'Found {n} of {total}'**
  String sceneFound(int n, int total);

  /// No description provided for @scenePicture.
  ///
  /// In en, this message translates to:
  /// **'Drawing of a room in a traditional Harari house'**
  String get scenePicture;

  /// No description provided for @seeWord.
  ///
  /// In en, this message translates to:
  /// **'See word'**
  String get seeWord;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;
}

class _TextsDelegate extends LocalizationsDelegate<Texts> {
  const _TextsDelegate();

  @override
  Future<Texts> load(Locale locale) {
    return SynchronousFuture<Texts>(lookupTexts(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextsDelegate old) => false;
}

Texts lookupTexts(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return TextsAm();
    case 'en':
      return TextsEn();
    case 'om':
      return TextsOm();
  }

  throw FlutterError(
    'Texts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
