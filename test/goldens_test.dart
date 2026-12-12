import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitrofone/screens/bills.dart';
import 'package:nitrofone/screens/bundles.dart';
import 'package:nitrofone/screens/home.dart';
import 'package:nitrofone/screens/login.dart';
import 'package:nitrofone/screens/offers.dart';
import 'package:nitrofone/screens/profile.dart';
import 'package:nitrofone/screens/shell.dart';
import 'package:nitrofone/screens/splash.dart';
import 'package:nitrofone/screens/support.dart';
import 'package:nitrofone/screens/topup.dart';
import 'package:nitrofone/screens/transfer.dart';
import 'package:nitrofone/screens/usage.dart';
import 'package:nitrofone/state/app_state.dart';

import 'helpers.dart';

/// يولّد صور الشاشات الحقيقية من نفس الـ widgets اللي بتشتغل على الموبايل.
void main() {
  late AppState state;

  setUpAll(loadAppFonts);

  setUp(() async {
    state = await makeState();
  });

  Future<void> shot(
    WidgetTester tester,
    Widget screen,
    String name, {
    bool settle = true,
  }) async {
    usePhone(tester);
    await tester.pumpWidget(harness(screen));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 1200));
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('splash', (tester) async {
    await shot(tester, SplashScreen(state: state, autoAdvance: false), '01_splash',
        settle: false);
  });

  testWidgets('login', (tester) async {
    await shot(tester, LoginScreen(state: state), '02_login');
  });

  testWidgets('home', (tester) async {
    await shot(tester, HomeScreen(state: state, onOpenTab: (_) {}), '03_home');
  });

  testWidgets('shell', (tester) async {
    await shot(tester, ShellScreen(state: state), '03b_shell');
  });

  testWidgets('bundles', (tester) async {
    await shot(tester, BundlesScreen(state: state), '04_bundles');
  });

  testWidgets('usage', (tester) async {
    await shot(tester, UsageScreen(state: state), '05_usage');
  });

  testWidgets('offers', (tester) async {
    await shot(tester, OffersScreen(state: state), '06_offers');
  });

  testWidgets('profile', (tester) async {
    await shot(tester, ProfileScreen(state: state), '07_profile');
  });

  testWidgets('topup', (tester) async {
    await shot(tester, TopUpScreen(state: state), '08_topup');
  });

  testWidgets('transfer', (tester) async {
    await shot(tester, TransferScreen(state: state), '09_transfer');
  });

  testWidgets('bills', (tester) async {
    await shot(tester, BillsScreen(state: state), '10_bills');
  });

  testWidgets('support', (tester) async {
    await shot(tester, SupportScreen(state: state), '11_support');
  });
}
