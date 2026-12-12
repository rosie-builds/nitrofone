import 'package:flutter/material.dart';

/// هوية نيتروفون البصرية.
class Nf {
  static const Color bg = Color(0xFF070B14);
  static const Color surface = Color(0xFF101728);
  static const Color surfaceAlt = Color(0xFF16203A);
  static const Color stroke = Color(0xFF1F2B47);
  static const Color primary = Color(0xFF00E39B);
  static const Color primaryDeep = Color(0xFF00A874);
  static const Color blue = Color(0xFF4C8DFF);
  static const Color violet = Color(0xFF9B7BFF);
  static const Color amber = Color(0xFFFFC24B);
  static const Color danger = Color(0xFFFF5C7A);
  static const Color text = Color(0xFFF2F6FF);
  static const Color muted = Color(0xFF8A97B4);

  static const String font = 'ElMessiri';

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B6B57), Color(0xFF10305F), Color(0xFF111A33)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient green = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF00E39B), Color(0xFF00B98A)],
  );

  static const LinearGradient blueGrad = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF4C8DFF), Color(0xFF7B6BFF)],
  );
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final textTheme = base.textTheme
      .apply(fontFamily: Nf.font, bodyColor: Nf.text, displayColor: Nf.text)
      .copyWith(
        titleLarge: const TextStyle(
          fontFamily: Nf.font,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Nf.text,
        ),
        titleMedium: const TextStyle(
          fontFamily: Nf.font,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Nf.text,
        ),
        bodyMedium: const TextStyle(
          fontFamily: Nf.font,
          fontSize: 14,
          height: 1.45,
          color: Nf.text,
        ),
        bodySmall: const TextStyle(
          fontFamily: Nf.font,
          fontSize: 12,
          color: Nf.muted,
        ),
      );

  return base.copyWith(
    scaffoldBackgroundColor: Nf.bg,
    canvasColor: Nf.bg,
    colorScheme: const ColorScheme.dark(
      primary: Nf.primary,
      onPrimary: Color(0xFF03251B),
      secondary: Nf.blue,
      onSecondary: Colors.white,
      surface: Nf.surface,
      onSurface: Nf.text,
      error: Nf.danger,
      onError: Colors.white,
    ),
    textTheme: textTheme,
    dividerTheme: const DividerThemeData(color: Nf.stroke, thickness: 1, space: 1),
    appBarTheme: const AppBarTheme(
      backgroundColor: Nf.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: Nf.font,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: Nf.text,
      ),
      iconTheme: IconThemeData(color: Nf.text),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Nf.surfaceAlt,
      contentTextStyle: TextStyle(fontFamily: Nf.font, color: Nf.text),
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Nf.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Nf.surfaceAlt,
      hintStyle: const TextStyle(fontFamily: Nf.font, color: Nf.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Nf.stroke),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Nf.primary, width: 1.4),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Nf.primary,
        textStyle: const TextStyle(
          fontFamily: Nf.font,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Nf.primary),
  );
}

const List<String> kArabicMonths = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const List<String> kArabicWeekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

String two(int v) => v < 10 ? '0$v' : '$v';

String fmtDate(DateTime d) => '${d.day} ${kArabicMonths[d.month - 1]} ${d.year}';

String fmtShortDate(DateTime d) => '${d.day} ${kArabicMonths[d.month - 1]}';

String fmtTime(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

/// 12345.6 -> "12,345.60" (أرقام غربية زي ما طلب).
String money(num value, {int decimals = 2}) {
  final negative = value < 0;
  final v = value.abs();
  final fixed = v.toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final buf = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    final fromEnd = intPart.length - i;
    buf.write(intPart[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buf.write(',');
  }
  final out = parts.length > 1 ? '${buf.toString()}.${parts[1]}' : buf.toString();
  return negative ? '-$out' : out;
}

/// مبلغ بإشارة واضحة، مع عزل اتجاهي للأرقام جوه نص عربي.
String signedMoney(double value) {
  final sign = value < 0 ? '−' : '+';
  return '\u2066$sign${money(value.abs())}\u2069 ج.م';
}

/// تحويل ميجا إلى نص مقروء.
String dataLabel(double mb) {
  if (mb >= 1024) {
    final gb = mb / 1024;
    return '${gb.toStringAsFixed(gb >= 10 ? 0 : 1)} جيجا';
  }
  return '${mb.toStringAsFixed(mb >= 100 ? 0 : 1)} ميجا';
}
