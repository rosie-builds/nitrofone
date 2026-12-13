import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitrofone/screens/bills.dart';
import 'package:nitrofone/screens/bundles.dart';
import 'package:nitrofone/screens/home.dart';
import 'package:nitrofone/screens/login.dart';
import 'package:nitrofone/screens/offers.dart';
import 'package:nitrofone/screens/profile.dart';
import 'package:nitrofone/screens/shell.dart';
import 'package:nitrofone/screens/topup.dart';
import 'package:nitrofone/screens/transfer.dart';
import 'package:nitrofone/screens/usage.dart';
import 'package:nitrofone/state/app_state.dart';

import 'helpers.dart';

void main() {
  late AppState state;

  setUpAll(loadAppFonts);

  setUp(() async {
    state = await makeState();
  });

  testWidgets('الرئيسية بتعرض الرصيد والباقات النشطة', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(HomeScreen(state: state, onOpenTab: (_) {})));
    await tester.pumpAndSettle();

    expect(find.text('نيتروفون'), findsWidgets);
    expect(find.text('اشحن رصيدك دلوقتي'), findsOneWidget);
    expect(find.textContaining('245.50'), findsWidgets);
    expect(find.text('باقة نيترو ميكس 40'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('آخر العمليات'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('آخر العمليات'), findsOneWidget);
  });

  testWidgets('تبويب الباقات بيفلتر حسب النوع', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(BundlesScreen(state: state)));
    await tester.pumpAndSettle();

    expect(find.text('نيترو ميكس 40'), findsOneWidget);

    await tester.tap(find.text('سوشيال').first);
    await tester.pumpAndSettle();

    expect(find.text('سوشيال بلس'), findsOneWidget);
    expect(find.text('نيترو ميكس 40'), findsNothing);
  });

  testWidgets('الاشتراك في باقة بيحدّث الرصيد', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(BundlesScreen(state: state)));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('اشترك').first, 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('اشترك').first);
    await tester.pumpAndSettle();
    expect(find.text('تأكيد الاشتراك'), findsOneWidget);

    await tester.tap(find.text('تأكيد'));
    await tester.pumpAndSettle();

    expect(state.subscriber!.balance, lessThan(245.50));
  });

  testWidgets('شاشة الاستهلاك بتتبدل بين الداتا والدقايق', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(UsageScreen(state: state)));
    await tester.pumpAndSettle();

    expect(find.text('المتبقي من ميجا'), findsOneWidget);
    await tester.tap(find.text('دقايق'));
    await tester.pumpAndSettle();
    expect(find.text('المتبقي من دقيقة'), findsOneWidget);
  });

  testWidgets('الاستبدال بالنقاط بيتم من شاشة العروض', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(OffersScreen(state: state)));
    await tester.pumpAndSettle();

    expect(find.text('نقاط نيترو'), findsOneWidget);
    await tester.tap(find.text('استبدال').first);
    await tester.pumpAndSettle();
    expect(find.text('مُفعّل'), findsWidgets);
  });

  testWidgets('شحن الرصيد بيعدّي من التأكيد للنجاح', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(TopUpScreen(state: state)));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.textContaining('شحن 100'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.textContaining('شحن 100').first);
    await tester.pumpAndSettle();

    expect(find.text('تم الشحن بنجاح'), findsOneWidget);
    expect(state.subscriber!.balance, closeTo(345.50, 0.001));
  });

  testWidgets('التحويل بيطلب تأكيد قبل التنفيذ', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(TransferScreen(state: state)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '01098871122');
    await tester.tap(find.text('تحويل'));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد التحويل'), findsOneWidget);
    await tester.tap(find.text('تأكيد التحويل'));
    await tester.pumpAndSettle();

    expect(find.text('تم التحويل'), findsOneWidget);
    expect(state.subscriber!.balance, closeTo(220.50, 0.001));
  });

  testWidgets('سداد الفاتورة من شاشة الفواتير', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(BillsScreen(state: state)));
    await tester.pumpAndSettle();

    expect(find.text('ادفع الفاتورة'), findsOneWidget);
    await tester.tap(find.text('ادفع الفاتورة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ادفع'));
    await tester.pumpAndSettle();

    expect(state.currentBill, isNull);
  });

  testWidgets('البروفايل فيه الخطوط والإعدادات وتسجيل الخروج', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(ProfileScreen(state: state)));
    await tester.pumpAndSettle();

    expect(find.text('خطوطي'), findsOneWidget);
    expect(find.text('إشعارات الاستهلاك'), findsOneWidget);
    expect(find.text('تسجيل خروج'), findsOneWidget);
  });

  testWidgets('شاشة الدخول بتطلب الرقم بعدين الكود', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(LoginScreen(state: state)));
    await tester.pumpAndSettle();

    expect(find.text('أهلاً بيك في نيتروفون'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('كود التحقق'), findsWidgets);
  });


  testWidgets('آخر صف في شبكة الرئيسية بيظهر كامل فوق الشريط السفلي', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(ShellScreen(state: state)));
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('عروض حصرية'), 300,
        scrollable: scrollable);
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('عروض حصرية'), findsOneWidget);
    expect(find.text('المحفظة'), findsOneWidget);

    // الزر البارز في النص مش فوق آخر صف: الكارت لازم يكون فوق الشريط السفلي.
    final promo = tester.getRect(find.text('عروض حصرية'));
    final nav = tester.getRect(find.text('الرئيسية'));
    expect(promo.bottom, lessThan(nav.top + 10));
  });

  testWidgets('العروض بتفتح من مربع البرومو في الرئيسية بضغطة واحدة', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(ShellScreen(state: state)));
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('عروض حصرية'), 300,
        scrollable: scrollable);
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عروض حصرية'));
    await tester.pumpAndSettle();

    expect(find.text('نقاط نيترو'), findsOneWidget);
    expect(find.text('عروض متاحة'), findsOneWidget);
  });

  testWidgets('الشل بيتنقل بين التبويبات', (tester) async {
    usePhone(tester);
    await tester.pumpWidget(harness(ShellScreen(state: state)));
    await tester.pumpAndSettle();

    expect(find.text('اشحن رصيدك دلوقتي'), findsOneWidget);
    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.text('خطوطي'), findsOneWidget);
  });
}
