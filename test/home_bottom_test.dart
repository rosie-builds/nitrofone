import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitrofone/screens/shell.dart';
import 'package:nitrofone/state/app_state.dart';

import 'helpers.dart';

/// يصدّر الرئيسية وهي مسحوبة لآخرها، للتأكد إن آخر صف في الشبكة ظاهر
/// ومش متغطي بالزر البارز في الشريط السفلي.
void main() {
  late AppState state;

  setUpAll(loadAppFonts);
  setUp(() async => state = await makeState());

  testWidgets('home bottom', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(ShellScreen(state: state)));
    await tester.pumpAndSettle();
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -900));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03c_home_bottom.png'),
    );
  });
}
