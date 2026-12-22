import 'dart:async';
import 'dart:convert';

import 'package:file_selector/file_selector.dart' show openFile;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';

import '../data/open/open.dart';

/// Everything the app asks of the phone around it. Tests put a pretend phone here.
final phoneProvider = Provider<Phone>((_) => Phone());

/// Before Android 9 (28) a screen reader is told what was typed in a field, but not what the field is for.
final namelessFieldsProvider = FutureProvider<bool>((ref) async => (await ref.watch(phoneProvider).android() ?? 28) < 28);

typedef Reminder = ({DateTime at, String title, String body});

class Phone {
  static const _channel = MethodChannel('harari/phone');
  final _notes = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  /// Reminders, the widget and app icons exist on phones, not in a browser.
  bool get isMobile => !kIsWeb && (isApple || defaultTargetPlatform == TargetPlatform.android);
  bool get isApple => defaultTargetPlatform == TargetPlatform.iOS;

  /// Which Android this is, as a number: 24 is Android 7. Null on anything else.
  Future<int?> android() async {
    if (!isMobile || isApple) return null;
    try {
      return await _channel.invokeMethod<int>('android');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> openLink(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }

  /// [from] is the button that was touched. iPads show the menu next to it.
  Future<void> shareText(String text, Rect from) => SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: from));
  Future<void> sharePicture(Uint8List png, String name, Rect from) =>
      SharePlus.instance.share(ShareParams(files: [XFile.fromData(png, mimeType: 'image/png', name: '$name.png')], fileNameOverrides: ['$name.png'], sharePositionOrigin: from));

  /// The learner chooses where the file goes: their email, a chat with themselves, their cloud.
  Future<void> shareFile(String text, String name, Rect from) =>
      SharePlus.instance.share(ShareParams(files: [XFile.fromData(utf8.encode(text), mimeType: 'application/json', name: name)], fileNameOverrides: [name], sharePositionOrigin: from));

  /// The text of a file the learner picks. Null when they pick none, and empty when it cannot be read.
  /// Any kind can be picked, because many apps forget what kind of file they were given.
  Future<String?> openText() async {
    try {
      final file = await openFile();
      if (file == null) return null;
      return await file.length() > 20 << 20 ? '' : utf8.decode(await file.readAsBytes(), allowMalformed: true);
    } on Exception {
      return '';
    }
  }

  Future<bool> savePicture(Uint8List png, String name) async {
    try {
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) return false;
      await Gal.putImageBytes(png, name: name);
      return true;
    } on GalException {
      return false;
    }
  }

  Future<bool> setIcon(String name) async {
    try {
      return await _channel.invokeMethod<bool>('setIcon', name) ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Hands the next words to the home-screen widget, which then needs no help from the app.
  Future<void> fillWidget(Map<String, Object?> content) => _channel.invokeMethod('fillWidget', jsonEncode(content));

  /// Asks the phone to add the widget. False where the learner has to do it by hand.
  Future<bool> addWidget() async => !isApple && (await _channel.invokeMethod<bool>('addWidget') ?? false);

  Future<void> _prepare() => _ready ??= _notes.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('note'),
      // Asking waits until the learner turns reminders on.
      iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
    ),
  );

  Future<bool> askForReminders() async {
    await _prepare();
    return await (isApple
            ? _notes.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()!.requestPermissions(alert: true, sound: true)
            : _notes.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!.requestNotificationsPermission()) ??
        false;
  }

  /// Replaces all planned reminders.
  Future<void> plan(List<Reminder> reminders, String channelName) async {
    await _prepare();
    await _notes.cancelAllPendingNotifications();
    for (final (i, r) in reminders.indexed) {
      await _notes.zonedSchedule(
        id: i,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails('reminder', channelName, importance: Importance.defaultImportance),
          iOS: const DarwinNotificationDetails(),
        ),
        // Up to an hour late, but it needs no special permission and spares the battery.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// An iPhone allows quiet reminders without asking, so a test needs nobody to tap "Allow".
  @visibleForTesting
  Future<void> allowQuietReminders() async {
    await _prepare();
    await _notes.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()!.requestPermissions(alert: true, provisional: true);
  }

  @visibleForTesting
  Future<int> planned() async => (await _notes.pendingNotificationRequests()).length;
}

final voiceProvider = Provider.autoDispose<Voice>((ref) {
  final voice = Voice();
  ref.onDispose(voice.dispose);
  return voice;
});

/// The learner's own voice. One recording at a time, and none is kept.
class Voice {
  final _recorder = AudioRecorder(), _player = AudioPlayer();
  String? _file;

  Future<bool> allowed() => _recorder.hasPermission();

  Future<void> start() async {
    await _player.stop();
    await _delete();
    await _recorder.start(const RecordConfig(encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc, numChannels: 1), path: await voiceFile());
  }

  /// True when there is something to hear.
  Future<bool> stop() async => (_file = await _recorder.stop()) != null;

  Future<void> play() async {
    final file = _file;
    if (file == null) return;
    await (kIsWeb ? _player.setUrl(file) : _player.setFilePath(file));
    await _player.play();
    await _player.stop();
  }

  Future<void> _delete() async {
    final file = _file;
    _file = null;
    if (file != null) await deleteVoice(file);
  }

  Future<void> dispose() async {
    await _player.dispose();
    await _recorder.cancel();
    await _recorder.dispose();
    await _delete();
  }
}
