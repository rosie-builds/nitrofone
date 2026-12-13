import '../models.dart';

/// العقد اللي بيستخدمه التطبيق مع أي مصدر بيانات.
abstract class NitroRepository {
  Future<Subscriber> subscriber();
  Future<List<Bundle>> bundles();
  Future<List<ActiveBundle>> activeBundles();
  Future<List<UsageDay>> usageDays();
  Future<List<AppUsage>> appUsage();
  Future<List<Transaction>> transactions();
  Future<List<Bill>> bills();
  Future<List<Offer>> offers();

  Future<Subscriber> subscribeBundle(Bundle bundle);
  Future<Subscriber> topUp(double amount, String method);
  Future<Subscriber> transfer(String msisdn, double amount);
  Future<Bill> payBill(String billId);
  Future<Offer> redeemOffer(String offerId);
  Future<Subscriber> consumeQuota(String key, double amount);
}

/// بيانات تجريبية ثابتة — تستخدم في الاختبارات وفي حالة تعذر SQLite.
class DemoRepository implements NitroRepository {
  DemoRepository({DateTime? now}) : _now = now ?? DateTime.now();

  final DateTime _now;

  late Subscriber _subscriber = Subscriber(
    name: 'محمد شعبان',
    msisdn: '0101 234 5678',
    balance: 245.50,
    validUntil: _now.add(const Duration(days: 18)),
    points: 1240,
    plan: 'نيترو 40',
  );

  late List<ActiveBundle> _active = [
    ActiveBundle(
      id: 'ab-1',
      name: 'باقة نيترو ميكس 40',
      expiresAt: _now.add(const Duration(days: 12)),
      quotas: const [
        Quota(
          key: 'data',
          label: 'إنترنت',
          unit: 'ميجا',
          total: 40960,
          remaining: 26880,
        ),
        Quota(
          key: 'minutes',
          label: 'دقايق',
          unit: 'دقيقة',
          total: 2400,
          remaining: 960,
        ),
        Quota(
          key: 'sms',
          label: 'رسايل',
          unit: 'رسالة',
          total: 600,
          remaining: 465,
        ),
      ],
    ),
    ActiveBundle(
      id: 'ab-2',
      name: 'باقة سوشيال بلس',
      expiresAt: _now.add(const Duration(days: 5)),
      quotas: const [
        Quota(
          key: 'social',
          label: 'سوشيال',
          unit: 'ميجا',
          total: 15360,
          remaining: 9984,
        ),
      ],
    ),
  ];

  final List<Transaction> _transactions = [];

  late List<Bill> _bills = [
    Bill(
      id: 'bill-1',
      period: 'ديسمبر 2026',
      amount: 320.00,
      dueDate: _now.add(const Duration(days: 9)),
      paid: false,
    ),
    Bill(
      id: 'bill-2',
      period: 'نوفمبر 2026',
      amount: 298.75,
      dueDate: _now.subtract(const Duration(days: 21)),
      paid: true,
      paidAt: _now.subtract(const Duration(days: 25)),
    ),
    Bill(
      id: 'bill-3',
      period: 'أكتوبر 2026',
      amount: 285.00,
      dueDate: _now.subtract(const Duration(days: 51)),
      paid: true,
      paidAt: _now.subtract(const Duration(days: 54)),
    ),
  ];

  late List<Offer> _offers = const [
    Offer(
      id: 'of-1',
      title: '5 جيجا هدية',
      subtitle: 'مع شحن 100 جنيه قبل نهاية الشهر',
      badge: 'هدية',
      points: 0,
      redeemed: false,
    ),
    Offer(
      id: 'of-2',
      title: 'دبل الميجا',
      subtitle: 'ضاعف باقة الإنترنت لمدة 7 أيام',
      badge: '×2',
      points: 500,
      redeemed: false,
    ),
    Offer(
      id: 'of-3',
      title: 'دقايق دولي',
      subtitle: '100 دقيقة لأوروبا وأمريكا',
      badge: 'دولي',
      points: 800,
      redeemed: false,
    ),
    Offer(
      id: 'of-4',
      title: 'كوبون سينما',
      subtitle: 'تذكرتين بأسعار نيتروفون',
      badge: 'شركاء',
      points: 350,
      redeemed: false,
    ),
  ];

  @override
  Future<Subscriber> subscriber() async => _subscriber;

  @override
  Future<List<Bundle>> bundles() async => kSeedBundles;

  @override
  Future<List<ActiveBundle>> activeBundles() async => _active;

  @override
  Future<List<UsageDay>> usageDays() async {
    final base = [820.0, 1450.0, 640.0, 2180.0, 1720.0, 990.0, 1310.0];
    return List.generate(7, (i) {
      final day = DateTime(
        _now.year,
        _now.month,
        _now.day,
      ).subtract(Duration(days: 6 - i));
      return UsageDay(
        day: day,
        dataMb: base[i],
        minutes: 25 + (i * 7) % 40,
        sms: 2 + i % 6,
      );
    });
  }

  @override
  Future<List<AppUsage>> appUsage() async => const [
    AppUsage(name: 'يوتيوب', mb: 6120, tint: 0xFFFF5C7A),
    AppUsage(name: 'تيك توك', mb: 4380, tint: 0xFF4C8DFF),
    AppUsage(name: 'واتساب', mb: 2260, tint: 0xFF00E39B),
    AppUsage(name: 'إنستجرام', mb: 1810, tint: 0xFF9B7BFF),
    AppUsage(name: 'فيسبوك', mb: 940, tint: 0xFFFFC24B),
  ];

  @override
  Future<List<Transaction>> transactions() async {
    if (_transactions.isEmpty) {
      _transactions.addAll([
        Transaction(
          id: 't-1',
          title: 'اشتراك باقة نيترو ميكس 40',
          subtitle: 'باقة',
          amount: -40,
          date: _now.subtract(const Duration(days: 1, hours: 3)),
          type: TxType.bundle,
        ),
        Transaction(
          id: 't-2',
          title: 'شحن رصيد',
          subtitle: 'فودافون كاش',
          amount: 100,
          date: _now.subtract(const Duration(days: 3)),
          type: TxType.topup,
        ),
        Transaction(
          id: 't-3',
          title: 'تحويل إلى 0109 887 1122',
          subtitle: 'تحويل رصيد',
          amount: -25,
          date: _now.subtract(const Duration(days: 4, hours: 6)),
          type: TxType.transferOut,
        ),
        Transaction(
          id: 't-4',
          title: 'سداد فاتورة نوفمبر',
          subtitle: 'فاتورة',
          amount: -298.75,
          date: _now.subtract(const Duration(days: 25)),
          type: TxType.bill,
        ),
      ]);
    }
    return List.unmodifiable(_transactions);
  }

  @override
  Future<List<Bill>> bills() async => List.unmodifiable(_bills);

  @override
  Future<List<Offer>> offers() async => List.unmodifiable(_offers);

  @override
  Future<Subscriber> subscribeBundle(Bundle bundle) async {
    _subscriber = _subscriber.copyWith(
      balance: _subscriber.balance - bundle.price,
    );
    _transactions.insert(
      0,
      Transaction(
        id: 't-${DateTime.now().microsecondsSinceEpoch}',
        title: 'اشتراك ${bundle.name}',
        subtitle: 'باقة',
        amount: -bundle.price,
        date: _now,
        type: TxType.bundle,
      ),
    );
    return _subscriber;
  }

  @override
  Future<Subscriber> topUp(double amount, String method) async {
    _subscriber = _subscriber.copyWith(balance: _subscriber.balance + amount);
    _transactions.insert(
      0,
      Transaction(
        id: 't-${DateTime.now().microsecondsSinceEpoch}',
        title: 'شحن رصيد',
        subtitle: method,
        amount: amount,
        date: _now,
        type: TxType.topup,
      ),
    );
    return _subscriber;
  }

  @override
  Future<Subscriber> transfer(String msisdn, double amount) async {
    _subscriber = _subscriber.copyWith(balance: _subscriber.balance - amount);
    _transactions.insert(
      0,
      Transaction(
        id: 't-${DateTime.now().microsecondsSinceEpoch}',
        title: 'تحويل إلى $msisdn',
        subtitle: 'تحويل رصيد',
        amount: -amount,
        date: _now,
        type: TxType.transferOut,
      ),
    );
    return _subscriber;
  }

  @override
  Future<Bill> payBill(String billId) async {
    final idx = _bills.indexWhere((b) => b.id == billId);
    final bill = _bills[idx].copyWith(paid: true, paidAt: _now);
    _bills = [..._bills]..[idx] = bill;
    _subscriber = _subscriber.copyWith(
      balance: _subscriber.balance - bill.amount,
    );
    _transactions.insert(
      0,
      Transaction(
        id: 't-${DateTime.now().microsecondsSinceEpoch}',
        title: 'سداد فاتورة ${bill.period}',
        subtitle: 'فاتورة',
        amount: -bill.amount,
        date: _now,
        type: TxType.bill,
      ),
    );
    return bill;
  }

  @override
  Future<Offer> redeemOffer(String offerId) async {
    final idx = _offers.indexWhere((o) => o.id == offerId);
    final offer = _offers[idx].copyWith(redeemed: true);
    _offers = [..._offers]..[idx] = offer;
    _subscriber = _subscriber.copyWith(
      points: _subscriber.points - offer.points,
    );
    return offer;
  }

  @override
  Future<Subscriber> consumeQuota(String key, double amount) async {
    _active = _active.map((b) {
      final quotas = b.quotas.map((q) {
        if (q.key != key) return q;
        return Quota(
          key: q.key,
          label: q.label,
          unit: q.unit,
          total: q.total,
          remaining: (q.remaining - amount).clamp(0, q.total).toDouble(),
        );
      }).toList();
      return ActiveBundle(
        id: b.id,
        name: b.name,
        expiresAt: b.expiresAt,
        quotas: quotas,
      );
    }).toList();
    return _subscriber;
  }
}

const List<Bundle> kSeedBundles = [
  Bundle(
    id: 'b-1',
    name: 'نيترو ميكس 40',
    subtitle: '40 جيجا + 2400 دقيقة + 600 رسالة',
    category: BundleCategory.mix,
    price: 40,
    days: 30,
    dataMb: 40960,
    minutes: 2400,
    sms: 600,
    badge: 'الأكثر طلبًا',
  ),
  Bundle(
    id: 'b-2',
    name: 'نيترو ميكس 75',
    subtitle: '75 جيجا + 4000 دقيقة + 1000 رسالة',
    category: BundleCategory.mix,
    price: 75,
    days: 30,
    dataMb: 76800,
    minutes: 4000,
    sms: 1000,
  ),
  Bundle(
    id: 'b-3',
    name: 'نيترو إنترنت 20',
    subtitle: '20 جيجا صالحة 30 يوم',
    category: BundleCategory.data,
    price: 20,
    days: 30,
    dataMb: 20480,
    badge: 'أفضل قيمة',
  ),
  Bundle(
    id: 'b-4',
    name: 'نيترو إنترنت 60',
    subtitle: '60 جيجا صالحة 30 يوم',
    category: BundleCategory.data,
    price: 60,
    days: 30,
    dataMb: 61440,
  ),
  Bundle(
    id: 'b-5',
    name: 'إنترنت أسبوعي',
    subtitle: '5 جيجا صالحة 7 أيام',
    category: BundleCategory.data,
    price: 12,
    days: 7,
    dataMb: 5120,
  ),
  Bundle(
    id: 'b-6',
    name: 'دقايق 1000',
    subtitle: '1000 دقيقة لأي شبكة داخل مصر',
    category: BundleCategory.minutes,
    price: 25,
    days: 30,
    minutes: 1000,
  ),
  Bundle(
    id: 'b-7',
    name: 'دقايق فاميلي',
    subtitle: '3000 دقيقة لعيلة نيتروفون',
    category: BundleCategory.minutes,
    price: 55,
    days: 30,
    minutes: 3000,
    badge: 'للعيلة',
  ),
  Bundle(
    id: 'b-8',
    name: 'سوشيال بلس',
    subtitle: '15 جيجا لواتساب وفيسبوك وتيك توك',
    category: BundleCategory.social,
    price: 18,
    days: 30,
    dataMb: 15360,
  ),
  Bundle(
    id: 'b-9',
    name: 'سوشيال ويك إند',
    subtitle: '3 جيجا سوشيال لمدة 3 أيام',
    category: BundleCategory.social,
    price: 7,
    days: 3,
    dataMb: 3072,
  ),
  Bundle(
    id: 'b-10',
    name: 'ميكس لايت',
    subtitle: '10 جيجا + 600 دقيقة',
    category: BundleCategory.mix,
    price: 22,
    days: 30,
    dataMb: 10240,
    minutes: 600,
  ),
];
