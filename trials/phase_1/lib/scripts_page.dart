import 'package:material_ui/material_ui.dart';

const fallback = ['Noto Sans', 'Noto Sans Ethiopic', 'Noto Naskh Arabic'];

/// All Ethiopic and Arabic here is the alphabet in order. It is not Harari.
class ScriptsPage extends StatelessWidget {
  const ScriptsPage({super.key, this.footer = ''});
  final String footer;

  @override
  Widget build(BuildContext context) {
    const eth = TextStyle(fontFamily: 'Noto Sans Ethiopic', fontFamilyFallback: fallback, height: 1.65, color: Color(0xFFFFFFFF));
    const body = TextStyle(fontFamily: 'Onest', fontFamilyFallback: fallback, fontSize: 16, height: 1.5, color: Color(0xFF1B1A17));
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: const Color(0xFFB3206A),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sample letters, not Harari', style: body.copyWith(fontSize: 12, color: const Color(0xFFFFFFFF))),
                  Text('ሀሁሂ', style: eth.copyWith(fontSize: 56, fontWeight: FontWeight.w700)),
                  Text('ለ፟ሉ መ፞ሙ ሰ፝ሱ ሀ̇ሁ̇', style: eth.copyWith(fontSize: 28)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text('ṭ ḥ ṣ ḍ ẓ ʾ ʿ ʼ ʔ ǝ ʃ ā ē ī ō ū', style: body.copyWith(fontSize: 22)),
                  Text('One line: ሀሁሂ and ا ب ت and hahuhi.', style: body),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('ا ب ت ث ج ح خ', textDirection: TextDirection.rtl, style: body.copyWith(fontFamily: 'Noto Naskh Arabic', fontSize: 26, height: 1.8)),
                  ),
                  Text(footer, style: body.copyWith(fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
