import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' hide Transaction;

import '../models.dart';
import 'repository.dart';

/// تخزين محلي كامل على SQLite — التطبيق شغال أوفلاين بدون أي سيرفر.
class SqliteRepository implements NitroRepository {
  SqliteRepository._(this._db, this._now);

  final Database _db;
  final DateTime _now;

  static Future<SqliteRepository> open({String? path, DateTime? now}) async {
    final clock = now ?? DateTime.now();
    final dbPath = path ?? p.join(await getDatabasesPath(), 'nitrofone.db');
    final db = await openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seed(db, clock);
      },
    );
    return SqliteRepository._(db, clock);
  }

  static Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE subscriber (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT NOT NULL,
        msisdn TEXT NOT NULL,
        balance REAL NOT NULL,
        valid_until INTEGER NOT NULL,
        points INTEGER NOT NULL,
        plan TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE bundles (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        category TEXT NOT NULL,
        price REAL NOT NULL,
        days INTEGER NOT NULL,
        data_mb INTEGER NOT NULL,
        minutes INTEGER NOT NULL,
        sms INTEGER NOT NULL,
        badge TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE active_bundles (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        expires_at INTEGER NOT NULL,
        quotas TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE usage_days (
        day INTEGER PRIMARY KEY,
        data_mb REAL NOT NULL,
        minutes INTEGER NOT NULL,
        sms INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE app_usage (
        name TEXT PRIMARY KEY,
        mb REAL NOT NULL,
        tint INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        amount REAL NOT NULL,
        date INTEGER NOT NULL,
        type TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE bills (
        id TEXT PRIMARY KEY,
        period TEXT NOT NULL,
        amount REAL NOT NULL,
        due_date INTEGER NOT NULL,
        paid INTEGER NOT NULL,
        paid_at INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE offers (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        badge TEXT NOT NULL,
        points INTEGER NOT NULL,
        redeemed INTEGER NOT NULL
      )
    ''');
  }

  static Future<void> _seed(Database db, DateTime now) async {
    final demo = DemoRepository(now: now);
    await db.insert('subscriber', {
      'id': 1,
      ...(await demo.subscriber()).toMap(),
    });
    for (final b in await demo.bundles()) {
      await db.insert('bundles', b.toMap());
    }
    for (final a in await demo.activeBundles()) {
      await db.insert('active_bundles', a.toMap());
    }
    for (final d in await demo.usageDays()) {
      await db.insert('usage_days', d.toMap());
    }
    for (final a in await demo.appUsage()) {
      await db.insert('app_usage', a.toMap());
    }
    for (final t in await demo.transactions()) {
      await db.insert('transactions', t.toMap());
    }
    for (final b in await demo.bills()) {
      await db.insert('bills', b.toMap());
    }
    for (final o in await demo.offers()) {
      await db.insert('offers', o.toMap());
    }
  }

  Future<void> close() => _db.close();

  Future<Subscriber> _readSubscriber() async {
    final rows = await _db.query('subscriber', where: 'id = 1', limit: 1);
    return Subscriber.fromMap(rows.first);
  }

  Future<Subscriber> _updateSubscriber({double? balance, int? points}) async {
    final values = <String, Object?>{};
    if (balance != null) values['balance'] = balance;
    if (points != null) values['points'] = points;
    if (values.isNotEmpty) {
      await _db.update('subscriber', values, where: 'id = 1');
    }
    return _readSubscriber();
  }

  Future<void> _logTransaction(Transaction tx) => _db.insert(
    'transactions',
    tx.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  @override
  Future<Subscriber> subscriber() => _readSubscriber();

  @override
  Future<List<Bundle>> bundles() async {
    final rows = await _db.query('bundles', orderBy: 'price ASC');
    return rows.map(Bundle.fromMap).toList();
  }

  @override
  Future<List<ActiveBundle>> activeBundles() async {
    final rows = await _db.query('active_bundles', orderBy: 'expires_at ASC');
    return rows.map(ActiveBundle.fromMap).toList();
  }

  @override
  Future<List<UsageDay>> usageDays() async {
    final rows = await _db.query('usage_days', orderBy: 'day ASC', limit: 7);
    return rows.map(UsageDay.fromMap).toList();
  }

  @override
  Future<List<AppUsage>> appUsage() async {
    final rows = await _db.query('app_usage', orderBy: 'mb DESC');
    return rows.map(AppUsage.fromMap).toList();
  }

  @override
  Future<List<Transaction>> transactions() async {
    final rows = await _db.query(
      'transactions',
      orderBy: 'date DESC',
      limit: 40,
    );
    return rows.map(Transaction.fromMap).toList();
  }

  @override
  Future<List<Bill>> bills() async {
    final rows = await _db.query('bills', orderBy: 'due_date DESC');
    return rows.map(Bill.fromMap).toList();
  }

  @override
  Future<List<Offer>> offers() async {
    final rows = await _db.query('offers');
    return rows.map(Offer.fromMap).toList();
  }

  @override
  Future<Subscriber> subscribeBundle(Bundle bundle) async {
    final current = await _readSubscriber();
    if (current.balance < bundle.price) {
      throw StateError('الرصيد لا يكفي لشراء الباقة');
    }
    await _updateSubscriber(balance: current.balance - bundle.price);
    final quotas = <String>[];
    if (bundle.dataMb > 0) {
      quotas.add('data|إنترنت|ميجا|${bundle.dataMb}.0|${bundle.dataMb}.0');
    }
    if (bundle.minutes > 0) {
      quotas.add('minutes|دقايق|دقيقة|${bundle.minutes}.0|${bundle.minutes}.0');
    }
    if (bundle.sms > 0) {
      quotas.add('sms|رسايل|رسالة|${bundle.sms}.0|${bundle.sms}.0');
    }
    await _db.insert('active_bundles', {
      'id': _newId('ab'),
      'name': bundle.name,
      'expires_at': _now
          .add(Duration(days: bundle.days))
          .millisecondsSinceEpoch,
      'quotas': quotas.join(';'),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await _logTransaction(
      Transaction(
        id: _newId('t'),
        title: 'اشتراك ${bundle.name}',
        subtitle: 'باقة',
        amount: -bundle.price,
        date: _now,
        type: TxType.bundle,
      ),
    );
    return _readSubscriber();
  }

  @override
  Future<Subscriber> topUp(double amount, String method) async {
    final current = await _readSubscriber();
    await _updateSubscriber(balance: current.balance + amount);
    await _logTransaction(
      Transaction(
        id: _newId('t'),
        title: 'شحن رصيد',
        subtitle: method,
        amount: amount,
        date: _now,
        type: TxType.topup,
      ),
    );
    return _readSubscriber();
  }

  @override
  Future<Subscriber> transfer(String msisdn, double amount) async {
    final current = await _readSubscriber();
    if (current.balance < amount) {
      throw StateError('الرصيد لا يكفي للتحويل');
    }
    await _updateSubscriber(balance: current.balance - amount);
    await _logTransaction(
      Transaction(
        id: _newId('t'),
        title: 'تحويل إلى $msisdn',
        subtitle: 'تحويل رصيد',
        amount: -amount,
        date: _now,
        type: TxType.transferOut,
      ),
    );
    return _readSubscriber();
  }

  @override
  Future<Bill> payBill(String billId) async {
    final rows = await _db.query('bills', where: 'id = ?', whereArgs: [billId]);
    if (rows.isEmpty) throw StateError('الفاتورة غير موجودة');
    final bill = Bill.fromMap(rows.first);
    final paid = bill.copyWith(paid: true, paidAt: _now);
    await _db.update(
      'bills',
      paid.toMap(),
      where: 'id = ?',
      whereArgs: [billId],
    );
    final current = await _readSubscriber();
    await _updateSubscriber(balance: current.balance - bill.amount);
    await _logTransaction(
      Transaction(
        id: _newId('t'),
        title: 'سداد فاتورة ${bill.period}',
        subtitle: 'فاتورة',
        amount: -bill.amount,
        date: _now,
        type: TxType.bill,
      ),
    );
    return paid;
  }

  @override
  Future<Offer> redeemOffer(String offerId) async {
    final rows = await _db.query(
      'offers',
      where: 'id = ?',
      whereArgs: [offerId],
    );
    if (rows.isEmpty) throw StateError('العرض غير موجود');
    final offer = Offer.fromMap(rows.first);
    final current = await _readSubscriber();
    if (offer.points > 0 && current.points < offer.points) {
      throw StateError('نقاط نيترو لا تكفي');
    }
    final redeemed = offer.copyWith(redeemed: true);
    await _db.update(
      'offers',
      redeemed.toMap(),
      where: 'id = ?',
      whereArgs: [offerId],
    );
    if (offer.points > 0) {
      await _updateSubscriber(points: current.points - offer.points);
      await _logTransaction(
        Transaction(
          id: _newId('t'),
          title: 'استبدال نقاط: ${offer.title}',
          subtitle: 'نقاط نيترو',
          amount: 0,
          date: _now,
          type: TxType.offer,
        ),
      );
    }
    return redeemed;
  }

  @override
  Future<Subscriber> consumeQuota(String key, double amount) async {
    final rows = await _db.query('active_bundles');
    for (final row in rows) {
      final bundle = ActiveBundle.fromMap(row);
      if (!bundle.quotas.any((q) => q.key == key)) continue;
      final quotas = bundle.quotas.map((q) {
        if (q.key != key) return q;
        return Quota(
          key: q.key,
          label: q.label,
          unit: q.unit,
          total: q.total,
          remaining: (q.remaining - amount).clamp(0, q.total).toDouble(),
        );
      }).toList();
      final updated = ActiveBundle(
        id: bundle.id,
        name: bundle.name,
        expiresAt: bundle.expiresAt,
        quotas: quotas,
      );
      await _db.update(
        'active_bundles',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [bundle.id],
      );
      break;
    }
    return _readSubscriber();
  }
}
