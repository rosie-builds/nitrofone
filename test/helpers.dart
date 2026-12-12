import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:nitrofone/data/repository.dart';
import 'package:nitrofone/state/app_state.dart';
import 'package:nitrofone/theme.dart';

/// تاريخ ثابت لكل الاختبارات والصور المرجعية.
final DateTime kTestNow = DateTime(2026, 12, 12, 20, 30);

Future<AppState> makeState() async {
  final state = AppState(repository: DemoRepository(now: kTestNow));
  await state.refresh();
  await state.signIn('0101 234 5678');
  return state;
}

/// يحمّل خط التطبيق في بيئة الاختبار (بدون كده النص بيتقاس بخط الاختبار العريض).
Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('ElMessiri');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/ElMessiri-$weight.ttf'));
  }
  await loader.load();

  // خط أيقونات Material موجود في SDK نفسه — بنحمّله عشان الصور تطلع بأيقوناتها.
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/sdk/flutter';
  final iconFile = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (iconFile.existsSync()) {
    final bytes = await iconFile.readAsBytes();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await icons.load();
  }
}

/// يحاكي شاشة موبايل 390x844.
void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

Widget harness(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    locale: const Locale('ar', 'EG'),
    supportedLocales: const [Locale('ar', 'EG')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    builder: (context, child) => Directionality(
      textDirection: TextDirection.rtl,
      child: child ?? const SizedBox.shrink(),
    ),
    home: Scaffold(body: child),
  );
}
