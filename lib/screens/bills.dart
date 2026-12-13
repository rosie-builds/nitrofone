import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الفواتير'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final bill = state.currentBill;
          final history = state.bills.where((b) => b.paid).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              if (bill != null)
                _CurrentBillCard(bill: bill, onPay: () => _pay(context, bill))
              else
                const NfCard(
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: Nf.primary),
                      SizedBox(width: 10),
                      Text(
                        'مفيش فواتير مستحقة عليك دلوقتي.',
                        style: TextStyle(fontFamily: Nf.font, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              const SectionTitle('سجل الفواتير'),
              for (final b in history)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _HistoryTile(bill: b),
                ),
              const SectionTitle('آخر العمليات'),
              NfCard(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    for (final tx in state.transactions.take(6))
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        child: Row(
                          children: [
                            Text(
                              tx.title,
                              style: const TextStyle(
                                fontFamily: Nf.font,
                                fontSize: 12.5,
                                color: Nf.text,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              signedMoney(tx.amount),
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: Nf.font,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: tx.amount > 0 ? Nf.primary : Nf.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pay(BuildContext context, Bill bill) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'سداد الفاتورة',
              style: TextStyle(
                fontFamily: Nf.font,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: Nf.text,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'هنسدد ${money(bill.amount)} ج.م لفاتورة ${bill.period} من الرصيد.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: Nf.font,
                fontSize: 13,
                height: 1.6,
                color: Nf.muted,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: GhostButton(
                    label: 'إلغاء',
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NfButton(
                    label: 'ادفع',
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await state.payBill(bill.id);
      if (!context.mounted) return;
      showNfSnack(context, 'تم سداد فاتورة ${bill.period}');
    } catch (error) {
      if (!context.mounted) return;
      showNfSnack(context, 'السداد متمّش، جرّب تاني', error: true);
    }
  }
}

class _CurrentBillCard extends StatelessWidget {
  const _CurrentBillCard({required this.bill, required this.onPay});

  final Bill bill;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final daysLeft = bill.dueDate.difference(DateTime.now()).inDays;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: Nf.hero,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'فاتورة غير مسددة',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 12.5,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              TagPill(
                daysLeft > 0 ? 'باقي $daysLeft يوم' : 'متأخرة',
                color: daysLeft > 0 ? Nf.amber : Nf.danger,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            bill.period,
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                money(bill.amount),
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 6, right: 6),
                child: Text(
                  'ج.م',
                  style: TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          NfButton(
            label: 'ادفع الفاتورة',
            icon: Icons.lock_outline_rounded,
            onTap: onPay,
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    return NfCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Nf.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              size: 17,
              color: Nf.primary,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bill.period,
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Nf.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                bill.paidAt == null
                    ? 'مسددة'
                    : 'مسددة في ${fmtShortDate(bill.paidAt!)}',
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 11,
                  color: Nf.muted,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            '${money(bill.amount)} ج.م',
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Nf.text,
            ),
          ),
        ],
      ),
    );
  }
}
