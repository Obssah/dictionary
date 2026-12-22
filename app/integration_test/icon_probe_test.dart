import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:harari_dictionary/core/phone.dart';
import 'package:harari_dictionary/main.dart' as app;
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('icon', (tester) async {
    app.main();
    await tester.pump(const Duration(seconds: 3));
    final phone = Phone();
    Future<String?> now() => phone.icon().timeout(const Duration(seconds: 3), onTimeout: () => 'no answer');
    print('ICON before ${await now()}');
    unawaited(phone.setIcon('night').then((v) => print('ICON answered $v')));
    for (var i = 0; i < 15; i++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      print('ICON $i ${await now()} ${tester.binding.lifecycleState}');
    }
    print('ICON body done');
  });
}
