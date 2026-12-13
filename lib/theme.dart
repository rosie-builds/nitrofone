import 'package:flutter/material.dart';

/// هوية نيتروفون البصرية: كانفس فاتح، أكسنت أخضر واحد، كروت بيضاء بظل ناعم.
class Nf {
  static const Color bg = Color(0xFFF5F6F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF0F3F6);
  static const Color stroke = Color(0xFFE7EBF0);
  static const Color primary = Color(0xFF00A874);
  static const Color primaryDeep = Color(0xFF00734F);
  static const Color tint = Color(0xFFE6F6F0);
  static const Color blue = Color(0xFF2E7CF6);
  static const Color violet = Color(0xFF7A5AF8);
  static const Color amber = Color(0xFFB26B00);
  static const Color danger = Color(0xFFD92D20);
  static const Color text = Color(0xFF14161A);
  static const Color muted = Color(0xFF6B7280);

  static const String font = 'ElMessiri';

  /// تدرّج البراند — بيستخدم في البانر والأزرار والكارت المميز.
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00B981), Color(0xFF00875E)],
  );

  static const LinearGradient green = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF00B981), Color(0xFF00A874)],
  );

  static const LinearGradient blueGrad = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF2E7CF6), Color(0xFF5B8DEF)],
  );

  /// ظل الكروت — ناعم ومنخفض، زي كروت التطبيقات البنكية.
  static const List<BoxShadow> shadow = [
    BoxShadow(color: Color(0x0D101828), blurRadius: 18, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> shadowStrong = [
    BoxShadow(color: Color(0x14101828), blurRadius: 24, offset: Offset(0, 10)),
  ];
}

ThemeData buildTheme() {
  final base = ThemeData.light(useMaterial3: true);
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
    colorScheme: const ColorScheme.light(
      primary: Nf.primary,
      onPrimary: Colors.white,
      secondary: Nf.primaryDeep,
      onSecondary: Colors.white,
      surface: Nf.surface,
      onSurface: Nf.text,
      error: Nf.danger,
      onError: Colors.white,
    ),
    textTheme: textTheme,
    dividerTheme: const DividerThemeData(
      color: Nf.stroke,
      thickness: 1,
      space: 1,
    ),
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
      backgroundColor: Nf.text,
      contentTextStyle: TextStyle(fontFamily: Nf.font, color: Colors.white),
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
      fillColor: Nf.surface,
      hintStyle: const TextStyle(fontFamily: Nf.font, color: Nf.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Nf.stroke),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Nf.stroke),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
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
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Nf.primary
            : const Color(0xFFD3D8E0),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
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

String fmtDate(DateTime d) =>
    '${d.day} ${kArabicMonths[d.month - 1]} ${d.year}';

String fmtShortDate(DateTime d) => '${d.day} ${kArabicMonths[d.month - 1]}';

String fmtTime(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

/// ١٢٣٤٥.٦ -> "12,345.60" (أرقام غربية زي ما طلب).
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
  final out = parts.length > 1
      ? '${buf.toString()}.${parts[1]}'
      : buf.toString();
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
