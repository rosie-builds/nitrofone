/// نماذج بيانات تطبيق نيتروفون.
library;

enum BundleCategory { data, minutes, mix, social }

extension BundleCategoryLabel on BundleCategory {
  String get label {
    switch (this) {
      case BundleCategory.data:
        return 'إنترنت';
      case BundleCategory.minutes:
        return 'دقايق';
      case BundleCategory.mix:
        return 'ميكس';
      case BundleCategory.social:
        return 'سوشيال';
    }
  }
}

class Subscriber {
  const Subscriber({
    required this.name,
    required this.msisdn,
    required this.balance,
    required this.validUntil,
    required this.points,
    required this.plan,
  });

  final String name;
  final String msisdn;
  final double balance;
  final DateTime validUntil;
  final int points;
  final String plan;

  Subscriber copyWith({double? balance, int? points}) => Subscriber(
        name: name,
        msisdn: msisdn,
        balance: balance ?? this.balance,
        validUntil: validUntil,
        points: points ?? this.points,
        plan: plan,
      );

  Map<String, Object?> toMap() => {
        'name': name,
        'msisdn': msisdn,
        'balance': balance,
        'valid_until': validUntil.millisecondsSinceEpoch,
        'points': points,
        'plan': plan,
      };

  static Subscriber fromMap(Map<String, Object?> m) => Subscriber(
        name: m['name'] as String,
        msisdn: m['msisdn'] as String,
        balance: (m['balance'] as num).toDouble(),
        validUntil:
            DateTime.fromMillisecondsSinceEpoch(m['valid_until'] as int),
        points: m['points'] as int,
        plan: m['plan'] as String,
      );
}

class Bundle {
  const Bundle({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    required this.price,
    required this.days,
    this.dataMb = 0,
    this.minutes = 0,
    this.sms = 0,
    this.badge,
  });

  final String id;
  final String name;
  final String subtitle;
  final BundleCategory category;
  final double price;
  final int days;
  final int dataMb;
  final int minutes;
  final int sms;
  final String? badge;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'category': category.name,
        'price': price,
        'days': days,
        'data_mb': dataMb,
        'minutes': minutes,
        'sms': sms,
        'badge': badge,
      };

  static Bundle fromMap(Map<String, Object?> m) => Bundle(
        id: m['id'] as String,
        name: m['name'] as String,
        subtitle: m['subtitle'] as String,
        category: BundleCategory.values.firstWhere(
          (c) => c.name == m['category'],
          orElse: () => BundleCategory.mix,
        ),
        price: (m['price'] as num).toDouble(),
        days: m['days'] as int,
        dataMb: m['data_mb'] as int,
        minutes: m['minutes'] as int,
        sms: m['sms'] as int,
        badge: m['badge'] as String?,
      );
}

/// وحدة مستهلكة داخل باقة نشطة (ميجا / دقيقة / رسالة).
class Quota {
  const Quota({
    required this.key,
    required this.label,
    required this.unit,
    required this.total,
    required this.remaining,
  });

  final String key;
  final String label;
  final String unit;
  final double total;
  final double remaining;

  double get used => (total - remaining).clamp(0, total);
  double get progress => total <= 0 ? 0 : (remaining / total).clamp(0.0, 1.0);

  Map<String, Object?> toMap() => {
        'key': key,
        'label': label,
        'unit': unit,
        'total': total,
        'remaining': remaining,
      };

  static Quota fromMap(Map<String, Object?> m) => Quota(
        key: m['key'] as String,
        label: m['label'] as String,
        unit: m['unit'] as String,
        total: (m['total'] as num).toDouble(),
        remaining: (m['remaining'] as num).toDouble(),
      );
}

class ActiveBundle {
  const ActiveBundle({
    required this.id,
    required this.name,
    required this.expiresAt,
    required this.quotas,
  });

  final String id;
  final String name;
  final DateTime expiresAt;
  final List<Quota> quotas;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'expires_at': expiresAt.millisecondsSinceEpoch,
        'quotas': quotasJson,
      };

  String get quotasJson => quotas
      .map((q) =>
          '${q.key}|${q.label}|${q.unit}|${q.total}|${q.remaining}')
      .join(';');

  static ActiveBundle fromMap(Map<String, Object?> m) => ActiveBundle(
        id: m['id'] as String,
        name: m['name'] as String,
        expiresAt:
            DateTime.fromMillisecondsSinceEpoch(m['expires_at'] as int),
        quotas: parseQuotas(m['quotas'] as String),
      );

  static List<Quota> parseQuotas(String raw) {
    if (raw.isEmpty) return const [];
    return raw.split(';').map((row) {
      final parts = row.split('|');
      return Quota(
        key: parts[0],
        label: parts[1],
        unit: parts[2],
        total: double.parse(parts[3]),
        remaining: double.parse(parts[4]),
      );
    }).toList();
  }
}

class UsageDay {
  const UsageDay({
    required this.day,
    required this.dataMb,
    required this.minutes,
    required this.sms,
  });

  final DateTime day;
  final double dataMb;
  final int minutes;
  final int sms;

  Map<String, Object?> toMap() => {
        'day': day.millisecondsSinceEpoch,
        'data_mb': dataMb,
        'minutes': minutes,
        'sms': sms,
      };

  static UsageDay fromMap(Map<String, Object?> m) => UsageDay(
        day: DateTime.fromMillisecondsSinceEpoch(m['day'] as int),
        dataMb: (m['data_mb'] as num).toDouble(),
        minutes: m['minutes'] as int,
        sms: m['sms'] as int,
      );
}

class AppUsage {
  const AppUsage({required this.name, required this.mb, required this.tint});

  final String name;
  final double mb;
  final int tint;

  Map<String, Object?> toMap() =>
      {'name': name, 'mb': mb, 'tint': tint};

  static AppUsage fromMap(Map<String, Object?> m) => AppUsage(
        name: m['name'] as String,
        mb: (m['mb'] as num).toDouble(),
        tint: m['tint'] as int,
      );
}

enum TxType { topup, transferOut, transferIn, bundle, bill, offer, refund }

extension TxTypeLabel on TxType {
  String get label {
    switch (this) {
      case TxType.topup:
        return 'شحن رصيد';
      case TxType.transferOut:
        return 'تحويل صادر';
      case TxType.transferIn:
        return 'تحويل وارد';
      case TxType.bundle:
        return 'اشتراك باقة';
      case TxType.bill:
        return 'سداد فاتورة';
      case TxType.offer:
        return 'استبدال نقاط';
      case TxType.refund:
        return 'استرداد';
    }
  }

  bool get isCredit =>
      this == TxType.topup ||
      this == TxType.transferIn ||
      this == TxType.refund;
}

class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.type,
  });

  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final DateTime date;
  final TxType type;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'amount': amount,
        'date': date.millisecondsSinceEpoch,
        'type': type.name,
      };

  static Transaction fromMap(Map<String, Object?> m) => Transaction(
        id: m['id'] as String,
        title: m['title'] as String,
        subtitle: m['subtitle'] as String,
        amount: (m['amount'] as num).toDouble(),
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
        type: TxType.values.firstWhere(
          (t) => t.name == m['type'],
          orElse: () => TxType.bundle,
        ),
      );
}

class Bill {
  const Bill({
    required this.id,
    required this.period,
    required this.amount,
    required this.dueDate,
    required this.paid,
    this.paidAt,
  });

  final String id;
  final String period;
  final double amount;
  final DateTime dueDate;
  final bool paid;
  final DateTime? paidAt;

  Bill copyWith({bool? paid, DateTime? paidAt}) => Bill(
        id: id,
        period: period,
        amount: amount,
        dueDate: dueDate,
        paid: paid ?? this.paid,
        paidAt: paidAt ?? this.paidAt,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'period': period,
        'amount': amount,
        'due_date': dueDate.millisecondsSinceEpoch,
        'paid': paid ? 1 : 0,
        'paid_at': paidAt?.millisecondsSinceEpoch,
      };

  static Bill fromMap(Map<String, Object?> m) => Bill(
        id: m['id'] as String,
        period: m['period'] as String,
        amount: (m['amount'] as num).toDouble(),
        dueDate: DateTime.fromMillisecondsSinceEpoch(m['due_date'] as int),
        paid: (m['paid'] as int) == 1,
        paidAt: m['paid_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['paid_at'] as int),
      );
}

class Offer {
  const Offer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.points,
    required this.redeemed,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final int points;
  final bool redeemed;

  Offer copyWith({bool? redeemed}) => Offer(
        id: id,
        title: title,
        subtitle: subtitle,
        badge: badge,
        points: points,
        redeemed: redeemed ?? this.redeemed,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'badge': badge,
        'points': points,
        'redeemed': redeemed ? 1 : 0,
      };

  static Offer fromMap(Map<String, Object?> m) => Offer(
        id: m['id'] as String,
        title: m['title'] as String,
        subtitle: m['subtitle'] as String,
        badge: m['badge'] as String,
        points: m['points'] as int,
        redeemed: (m['redeemed'] as int) == 1,
      );
}
