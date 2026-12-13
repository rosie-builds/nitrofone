import 'package:flutter/foundation.dart';

import '../data/repository.dart';
import '../data/sqlite_repository.dart';
import '../models.dart';

/// حالة التطبيق المشتركة بين الشاشات.
class AppState extends ChangeNotifier {
  AppState({NitroRepository? repository})
    : _repo = repository ?? DemoRepository();

  NitroRepository _repo;

  Subscriber? _subscriber;
  List<Bundle> _bundles = const [];
  List<ActiveBundle> _activeBundles = const [];
  List<UsageDay> _usageDays = const [];
  List<AppUsage> _appUsage = const [];
  List<Transaction> _transactions = const [];
  List<Bill> _bills = const [];
  List<Offer> _offers = const [];

  bool _ready = false;
  bool _signedIn = false;
  String? _msisdn;

  NitroRepository get repository => _repo;
  Subscriber? get subscriber => _subscriber;
  List<Bundle> get bundles => _bundles;
  List<ActiveBundle> get activeBundles => _activeBundles;
  List<UsageDay> get usageDays => _usageDays;
  List<AppUsage> get appUsage => _appUsage;
  List<Transaction> get transactions => _transactions;
  List<Bill> get bills => _bills;
  List<Offer> get offers => _offers;
  bool get ready => _ready;
  bool get signedIn => _signedIn;
  String? get msisdn => _msisdn;

  Bill? get currentBill {
    for (final b in _bills) {
      if (!b.paid) return b;
    }
    return null;
  }

  double get totalRemainingData => _activeBundles
      .expand((b) => b.quotas)
      .where((q) => q.unit == 'ميجا')
      .fold(0.0, (sum, q) => sum + q.remaining);

  /// يفتح قاعدة البيانات المحلية، ولو فشلت يرجع لبيانات تجريبية.
  Future<void> init() async {
    try {
      _repo = await SqliteRepository.open();
      await _loadAll();
    } catch (error, stack) {
      debugPrint(
        'SQLite unavailable, falling back to demo data: $error\n$stack',
      );
      _repo = DemoRepository();
      await _loadAll();
    }
    _ready = true;
    notifyListeners();
  }

  Future<void> _loadAll() async {
    _subscriber = await _repo.subscriber();
    _bundles = await _repo.bundles();
    _activeBundles = await _repo.activeBundles();
    _usageDays = await _repo.usageDays();
    _appUsage = await _repo.appUsage();
    _transactions = await _repo.transactions();
    _bills = await _repo.bills();
    _offers = await _repo.offers();
  }

  Future<void> signIn(String msisdn) async {
    _msisdn = msisdn;
    _signedIn = true;
    notifyListeners();
  }

  void signOut() {
    _signedIn = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    await _loadAll();
    notifyListeners();
  }

  Future<Transaction> subscribeBundle(Bundle bundle) async {
    _subscriber = await _repo.subscribeBundle(bundle);
    _activeBundles = await _repo.activeBundles();
    _transactions = await _repo.transactions();
    notifyListeners();
    return _transactions.first;
  }

  Future<Transaction> topUp(double amount, String method) async {
    _subscriber = await _repo.topUp(amount, method);
    _transactions = await _repo.transactions();
    notifyListeners();
    return _transactions.first;
  }

  Future<Transaction> transfer(String msisdn, double amount) async {
    _subscriber = await _repo.transfer(msisdn, amount);
    _transactions = await _repo.transactions();
    notifyListeners();
    return _transactions.first;
  }

  Future<Bill> payBill(String billId) async {
    final bill = await _repo.payBill(billId);
    _subscriber = await _repo.subscriber();
    _bills = await _repo.bills();
    _transactions = await _repo.transactions();
    notifyListeners();
    return bill;
  }

  Future<Offer> redeemOffer(String offerId) async {
    final offer = await _repo.redeemOffer(offerId);
    _subscriber = await _repo.subscriber();
    _offers = await _repo.offers();
    notifyListeners();
    return offer;
  }

  Future<void> consumeQuota(String key, double amount) async {
    _subscriber = await _repo.consumeQuota(key, amount);
    _activeBundles = await _repo.activeBundles();
    notifyListeners();
  }
}
