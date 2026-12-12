<div align="center">

# نيتروفون · NitroFone

**تطبيق مشتركي نيتروفون** — الرصيد والباقات والاستهلاك والفواتير في تطبيق واحد.
Flutter · Android · واجهة عربية RTL · قاعدة بيانات محلية SQLite · شغال أوفلاين.

</div>

## الشاشات

| الرئيسية | الباقات | الاستهلاك |
| --- | --- | --- |
| <img src="docs/screenshots/03_home.png" width="240"> | <img src="docs/screenshots/04_bundles.png" width="240"> | <img src="docs/screenshots/05_usage.png" width="240"> |

| العروض | حسابي | شحن الرصيد |
| --- | --- | --- |
| <img src="docs/screenshots/06_offers.png" width="240"> | <img src="docs/screenshots/07_profile.png" width="240"> | <img src="docs/screenshots/08_topup.png" width="240"> |

| تحويل رصيد | الفواتير | خدمة العملاء |
| --- | --- | --- |
| <img src="docs/screenshots/09_transfer.png" width="240"> | <img src="docs/screenshots/10_bills.png" width="240"> | <img src="docs/screenshots/11_support.png" width="240"> |

| الشاشة الافتتاحية | تسجيل الدخول | الشل والتبويبات |
| --- | --- | --- |
| <img src="docs/screenshots/01_splash.png" width="240"> | <img src="docs/screenshots/02_login.png" width="240"> | <img src="docs/screenshots/03b_shell.png" width="240"> |

## إيه اللي جوه التطبيق

- **الرئيسية:** الرصيد وصلاحيته ونقاط نيترو، اختصارات شحن/تحويل/فاتورة/باقات، باقاتك النشطة بحلقات استهلاك، عروض، آخر العمليات.
- **الباقات:** 10 باقات في 4 تصنيفات (إنترنت، دقايق، ميكس، سوشيال) بفلترة فورية، وشيت تأكيد قبل الاشتراك، والاشتراك بيخصم من الرصيد ويسجّل العملية.
- **الاستهلاك:** تبديل بين الإنترنت والدقايق والرسايل، المتبقي من كل باقة، رسم بياني لآخر 7 أيام (مرسوم بـ CustomPainter بدون مكتبات)، والاستهلاك حسب التطبيق.
- **شحن الرصيد:** مبالغ سريعة أو مبلغ مخصص، 4 طرق دفع، وشاشة نجاح.
- **تحويل رصيد:** رقم المستلم + المبلغ، تأكيد، ثم نجاح — مع رفض التحويل لو الرصيد مش كافي.
- **الفواتير:** الفاتورة المستحقة وباقي أيامها، سداد فوري، سجل الفواتير، وآخر العمليات.
- **العروض:** نقاط نيترو واستبدال العروض (بترفض لو النقاط مش كافية).
- **حسابي:** بيانات الخط والخطوط الإضافية، إعدادات، خدمة عملاء وأسئلة متكررة وشكوى، تسجيل خروج.

كل العمليات بتتحفظ في SQLite على الجهاز (`nitrofone.db`) وبتفضل موجودة بعد ما تقفل التطبيق.

## التشغيل

```bash
flutter pub get
flutter run            # على موبايل أندرويد متوصل
flutter test           # 30 اختبار (وحدة + واجهة + صور مرجعية)
flutter build apk --release --split-per-abi
```

الـ APK بيطلع في `build/app/outputs/flutter-apk/`.

## البنية

```
lib/
  main.dart                    نقطة البداية + MaterialApp عربي RTL
  theme.dart                   هوية نيتروفون (ألوان، خط El Messiri، تنسيق أرقام وتواريخ)
  models.dart                  المشترك، الباقة، الكوتة، الاستهلاك، العملية، الفاتورة، العرض
  data/repository.dart         العقد + بيانات تجريبية (DemoRepository)
  data/sqlite_repository.dart  تنفيذ SQLite كامل (schema + seed + كل العمليات)
  state/app_state.dart         ChangeNotifier بيوصل البيانات لكل الشاشات
  screens/                     splash, login, shell, home, bundles, usage, offers,
                               profile, topup, transfer, bills, support
  widgets/common.dart          كروت، حلقات، رسم بياني، أزرار، شرائح
test/
  repository_test.dart         7 اختبارات على طبقة البيانات
  widget_test.dart             11 اختبار واجهة (اشتراك، شحن، تحويل، سداد، فلترة…)
  goldens_test.dart            12 صورة مرجعية للشاشات (مولّدة من نفس الـ widgets)
```

## ملاحظات

- التطبيق واجهة كاملة ببيانات محلية؛ مفيش سيرفر ولا اتصال بشبكة حقيقية. لو ربطته بـ API حقيقي، البديل الوحيد المطلوب هو تنفيذ `NitroRepository` جديد (زي `SqliteRepository`) وتمريره لـ `AppState`.
- الخط El Messiri مضمّن في `assets/fonts` (SIL OFL).
- الهوية بصرية خاصة بنيتروفون (أخضر نيترو + كحلي غامق) ومش مقلدة لأي مشغّل تاني.
