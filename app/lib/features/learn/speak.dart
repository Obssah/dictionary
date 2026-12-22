import 'dart:async';

import '../../core/parts.dart';
import '../../core/phone.dart';

/// Listen, record, and hear both. The learner judges, not a machine.
class SpeakPad extends ConsumerStatefulWidget {
  const SpeakPad(this.item, {super.key, required this.onDone});
  final Item item;
  final VoidCallback onDone;
  @override
  ConsumerState<SpeakPad> createState() => _SpeakPadState();
}

enum _Mic { ready, listening, done, refused }

class _SpeakPadState extends ConsumerState<SpeakPad> {
  static const longest = Duration(seconds: 15);
  late final Voice _voice = ref.read(voiceProvider);
  _Mic _mic = _Mic.ready;
  Timer? _limit;

  @override
  void initState() {
    super.initState();
    // Keeps the recorder until this step is left. Then the recording is deleted.
    ref.listenManual(voiceProvider, (_, _) {});
  }

  @override
  void dispose() {
    _limit?.cancel();
    super.dispose();
  }

  Future<void> _tapMic() async {
    if (_mic == _Mic.listening) return _stop();
    try {
      if (!await _voice.allowed()) return _show(_Mic.refused);
      await ref.read(playerProvider).stop();
      await _voice.start();
    } catch (_) {
      // A phone without a microphone, or another app holding it.
      return _show(_Mic.refused);
    }
    _show(_Mic.listening);
    _limit = Timer(longest, _stop);
  }

  Future<void> _stop() async {
    _limit?.cancel();
    if (_mic != _Mic.listening) return;
    final heard = await _voice.stop();
    _show(heard ? _Mic.done : _Mic.ready);
  }

  void _show(_Mic mic) {
    if (mounted) setState(() => _mic = mic);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t, l = context.look, listening = _mic == _Mic.listening;
    final micLabel = listening ? t.stopRecording : _mic == _Mic.done ? t.recordAgain : t.recordMe;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Note(child: Column(children: [Harari(widget.item, size: 36, weight: FontWeight.w700, centre: true), Meaning(widget.item, centre: true)])),
        const SizedBox(height: 8),
        LineRow(lead: SoundButton(widget.item), title: t.nativeSpeaker, end: SoundButton(widget.item, slow: true, filled: false)),
        LineRow(
          lead: IconButton.outlined(tooltip: t.playMine, onPressed: _mic == _Mic.done ? _voice.play : null, icon: const Icon(LucideIcons.play)),
          title: t.you,
          last: true,
        ),
        const SizedBox(height: 12),
        if (_mic == _Mic.refused) Note(tint: true, child: Semantics(liveRegion: true, child: Text(t.noMicrophone))) else Text(t.recordingStays, style: context.type.bodySmall, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Center(
          child: IconButton(
            tooltip: micLabel,
            onPressed: _tapMic,
            style: IconButton.styleFrom(minimumSize: const Size.square(84), backgroundColor: listening ? l.c.error : l.a.wall, foregroundColor: listening ? l.c.onFeedback : l.a.on),
            icon: Icon(listening ? LucideIcons.square : LucideIcons.mic, size: 36),
          ),
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(child: Text(micLabel, textAlign: TextAlign.center, style: Type.small)),
        const SizedBox(height: 20),
        FilledButton(onPressed: _mic == _Mic.done ? widget.onDone : null, child: Text(t.soundsRight)),
        TextButton(onPressed: widget.onDone, child: Text(t.cannotSpeak)),
      ],
    );
  }
}

/// The same outside a lesson, opened from a word.
class SpeakScreen extends ConsumerWidget {
  const SpeakScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider), item = content.items[id];
    if (item == null || !content.canSpeak(item)) return const NotFound(area: Area.learn);
    return AppPage(
      area: Area.learn,
      plain: true,
      title: context.t.sayIt,
      children: [const SampleTag(), SpeakPad(item, onDone: () => context.canPop() ? context.pop() : context.go('/word/$id'))],
    );
  }
}
