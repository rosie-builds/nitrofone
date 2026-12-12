import 'package:flutter_test/flutter_test.dart';
import 'package:nitrofone/data/repository.dart';
import 'package:nitrofone/models.dart';

void main() {
  final now = DateTime(2026, 12, 12, 20, 30);

  group('DemoRepository', () {
    late DemoRepository repo;

    setUp(() => repo = DemoRepository(now: now));

    test('بيبدأ برصيد وباقات نشطة', () async {
      final sub = await repo.subscriber();
      expect(sub.balance, 245.50);
      expect(sub.msisdn, isNotEmpty);
      final active = await repo.activeBundles();
      expect(active, hasLength(2));
      expect(active.first.quotas.first.progress, lessThanOrEqualTo(1));
    });

    test('الاشتراك في باقة بيخصم من الرصيد ويسجل العملية', () async {
      final bundle = (await repo.bundles()).firstWhere((b) => b.id == 'b-1');
      final sub = await repo.subscribeBundle(bundle);
      expect(sub.balance, closeTo(245.50 - bundle.price, 0.001));
      final txs = await repo.transactions();
      expect(txs.first.type, TxType.bundle);
      expect(txs.first.amount, -bundle.price);
    });

    test('الشحن بيزود الرصيد', () async {
      final sub = await repo.topUp(100, 'محفظة نيترو');
      expect(sub.balance, closeTo(345.50, 0.001));
      final txs = await repo.transactions();
      expect(txs.first.type, TxType.topup);
      expect(txs.first.amount, 100);
    });

    test('التحويل بيخصم ويظهر كعملية صادرة', () async {
      final sub = await repo.transfer('0109 887 1122', 25);
      expect(sub.balance, closeTo(220.50, 0.001));
      final txs = await repo.transactions();
      expect(txs.first.type, TxType.transferOut);
      expect(txs.first.title, contains('0109'));
    });

    test('سداد الفاتورة بيقفل الفاتورة ويخصم المبلغ', () async {
      final bill = (await repo.bills()).firstWhere((b) => !b.paid);
      final paid = await repo.payBill(bill.id);
      expect(paid.paid, isTrue);
      final sub = await repo.subscriber();
      expect(sub.balance, closeTo(245.50 - bill.amount, 0.001));
      final bills = await repo.bills();
      expect(bills.where((b) => !b.paid), isEmpty);
    });

    test('استبدال عرض بالنقاط بيخصم النقاط ويعلّم العرض', () async {
      final offer = (await repo.offers()).firstWhere((o) => o.id == 'of-2');
      final redeemed = await repo.redeemOffer(offer.id);
      expect(redeemed.redeemed, isTrue);
      final sub = await repo.subscriber();
      expect(sub.points, 1240 - offer.points);
    });

    test('استهلاك الباقة بينقص المتاح', () async {
      await repo.consumeQuota('data', 1024);
      final active = await repo.activeBundles();
      final data = active
          .expand((b) => b.quotas)
          .firstWhere((q) => q.key == 'data');
      expect(data.remaining, 26880 - 1024);
    });
  });
}
