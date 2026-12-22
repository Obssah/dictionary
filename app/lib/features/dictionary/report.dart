import '../../core/parts.dart';
import '../../core/phone.dart';

/// What a report holds: the entry, the content version and what is wrong. Nothing about the learner.
/// It is in English, because the people who read reports share it.
(String, String) reportText(Item item, String version, String kind, String more) => (
  'Entry ${item.id}: $kind',
  ['Entry: ${item.id} (${item.meaning('en')})', 'Harari shown: ${item.ethiopic}', 'Content version: $version', 'What is wrong: $kind', if (more.trim().isNotEmpty) 'It should be: ${more.trim()}'].join('\n'),
);

/// Reports go to the project's public page until there is a support address.
Uri reportPage(String title, String body) => Uri.https('github.com', '/Obssah/dictionary/issues/new', {'title': title, 'body': body});

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen(this.id, {super.key});
  final String id;
  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _more = TextEditingController();
  String? _kind;
  bool _noPage = false;

  @override
  void dispose() {
    _more.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider), item = content.items[widget.id];
    if (item == null) return const NotFound(area: Area.dictionary);
    final t = context.t, phone = ref.watch(phoneProvider), kind = _kind;
    (String, String) report() => reportText(item, content.version, kind!, _more.text);
    return AppPage(
      area: Area.dictionary,
      plain: true,
      title: t.reportProblem,
      foot: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          if (_noPage) Note(tint: true, child: Semantics(liveRegion: true, child: Text(t.reportNoPage))),
          FilledButton(
            onPressed: kind == null
                ? null
                : () async {
                    final (title, body) = report();
                    final opened = await phone.openLink(reportPage(title, body));
                    if (mounted) setState(() => _noPage = !opened);
                  },
            child: Text(t.reportOpen),
          ),
          Builder(builder: (context) => TextButton(onPressed: kind == null ? null : () => phone.shareText(report().$2, placeOf(context)), child: Text(t.reportOther))),
        ],
      ),
      children: [
        Note(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Harari(item, size: 20, beside: true), Meaning(item)])),
        Heading(t.reportWhat),
        for (final k in ['meaning', 'spelling', 'sound', 'tone', 'other']) Option(chosen: kind == k, onTap: () => setState(() => _kind = k), child: Text(t.reportKind(k))),
        const SizedBox(height: 8),
        // The field says it too.
        ExcludeSemantics(child: Text(t.reportMore)),
        const SizedBox(height: 8),
        FieldName(t.reportMore, child: TextField(controller: _more, minLines: 2, maxLines: 5, maxLength: 500)),
        Text(t.reportPublic, style: context.type.bodySmall),
      ],
    );
  }
}
