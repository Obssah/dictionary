import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

/// Flutter has no Afaan Oromo ("om") for its own parts, so we add it.
/// Texts not listed here fall back to English. The Oromo words are drafts for a native reader.
class OromoMaterialLocalizations extends MaterialLocalizationEn {
  OromoMaterialLocalizations()
    : super(
        localeName: 'om',
        fullYearFormat: intl.DateFormat.y('en'),
        compactDateFormat: intl.DateFormat.yMd('en'),
        shortDateFormat: intl.DateFormat.yMMMd('en'),
        mediumDateFormat: intl.DateFormat.MMMEd('en'),
        longDateFormat: intl.DateFormat.yMMMMEEEEd('en'),
        yearMonthFormat: intl.DateFormat.yMMMM('en'),
        shortMonthDayFormat: intl.DateFormat.MMMd('en'),
        decimalFormat: intl.NumberFormat.decimalPattern('en'),
        twoDigitZeroPaddedFormat: intl.NumberFormat('00', 'en'),
      );

  @override
  String get okButtonLabel => 'Tole';
  @override
  String get closeButtonLabel => 'Cufi';
  @override
  String get cancelButtonLabel => 'Dhiisi';
  @override
  String get backButtonTooltip => 'Duubatti';
  @override
  List<String> get narrowWeekdays => const ['D', 'W', 'K', 'R', 'K', 'J', 'S'];

  /// From Sunday to Saturday.
  static const weekdays = ['Dilbata', 'Wiixata', 'Kibxata', 'Roobii', 'Kamiisa', 'Jimaata', 'Sanbata'];

  // The month as a number, day first. English names of months would stand here otherwise.
  @override
  String formatShortDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
  @override
  String formatMediumDate(DateTime date) => '${weekdays[date.weekday % 7]}, ${date.day}/${date.month}';
}

class OromoDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const OromoDelegate();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';
  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    await initializeDateFormatting('en');
    return OromoMaterialLocalizations();
  }
  @override
  bool shouldReload(OromoDelegate old) => false;
}

class OromoWidgetsDelegate extends LocalizationsDelegate<WidgetsLocalizations> {
  const OromoWidgetsDelegate();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';
  @override
  Future<WidgetsLocalizations> load(Locale locale) => DefaultWidgetsLocalizations.load(locale);
  @override
  bool shouldReload(OromoWidgetsDelegate old) => false;
}

class OromoCupertinoDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const OromoCupertinoDelegate();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';
  @override
  Future<CupertinoLocalizations> load(Locale locale) => DefaultCupertinoLocalizations.load(locale);
  @override
  bool shouldReload(OromoCupertinoDelegate old) => false;
}
