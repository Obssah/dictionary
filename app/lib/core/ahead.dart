import 'parts.dart';
import 'phone.dart';

/// What the phone shows while the app is closed: reminders and the widget.
/// Both are planned ahead, so nothing runs in the background.

const reminderDays = 14, widgetDays = 30;

/// From six in the morning to eight in the evening. Android may bring a reminder up to an hour late,
/// and none may come after nine.
bool mayRemindAt(int hour, int minute) => hour >= 6 && (hour < 20 || hour == 20 && minute == 0);

DateTime _dayAfter(DateTime from, int days, [int hour = 0, int minute = 0]) => DateTime(from.year, from.month, from.day + days, hour, minute);

/// "19:30" as hours and minutes, or null when reminders are off.
(int, int)? reminderTime(LearnerState s) {
  final [h, m] = (s.settings['reminder'] ?? '').contains(':') ? s.settings['reminder']!.split(':') : const ['', ''];
  return h.isEmpty ? null : (int.parse(h), int.parse(m));
}

/// One reminder a day for two weeks. None on a day when the learner has already been here.
/// They stop by themselves after that: someone who does not come back is left in peace.
List<Reminder> remindersFor(LearnerState s, DateTime now, Texts t) {
  final time = reminderTime(s);
  return [
    if (time != null)
      for (var i = 0; i < reminderDays; i++)
        if (_dayAfter(now, i, time.$1, time.$2) case final at when at.isAfter(now) && !(i == 0 && s.days.containsKey(dayKey(now))))
          (at: at, title: t.reminderTitle, body: switch (s.due(at).length) { 0 => t.reminderNew, final n => t.wordsToReview(n) }),
  ];
}

/// A month of words. The widget picks today's by date, and keeps the last one if the month runs out.
Map<String, Object?> widgetContent(Content content, LearnerState s, DateTime now, Texts t) => {
  'title': t.wordOfDay,
  'note': content.isSample ? t.sampleLetters : '',
  'days': [
    for (var i = 0; i < widgetDays; i++)
      if (_dayAfter(now, i) case final day)
        if (content.wordOf(day) case final word?)
          {
            'day': dayKey(day),
            'ethiopic': word.ethiopic,
            'latin': s.reading == Reading.hidden ? '' : word.latin,
            'meaning': word.meaning(s.language),
            'review': switch (s.due(_dayAfter(day, 1)).length) { 0 => '', final n => t.wordsToReview(n) },
          },
  ],
};
