import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'bills.dart';
import 'topup.dart';
import 'transfer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state, required this.onOpenTab});

  final AppState state;
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final sub = state.subscriber;
        if (sub == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 120),
            children: [
              _Header(name: sub.name),
              const SizedBox(height: 18),
              _BalanceCard(
                subscriber: sub,
                onTopUp: () => _push(context, TopUpScreen(state: state)),
                onTransfer: () => _push(context, TransferScreen(state: state)),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  QuickAction(
                    icon: Icons.add_card_rounded,
                    label: 'شحن',
                    onTap: () => _push(context, TopUpScreen(state: state)),
                  ),
                  const SizedBox(width: 10),
                  QuickAction(
                    icon: Icons.swap_horiz_rounded,
                    label: 'تحويل',
                    color: Nf.blue,
                    onTap: () => _push(context, TransferScreen(state: state)),
                  ),
                  const SizedBox(width: 10),
                  QuickAction(
                    icon: Icons.receipt_long_rounded,
                    label: 'الفاتورة',
                    color: Nf.amber,
                    onTap: () => _push(context, BillsScreen(state: state)),
                  ),
                  const SizedBox(width: 10),
                  QuickAction(
                    icon: Icons.sim_card_rounded,
                    label: 'باقات',
                    color: Nf.violet,
                    onTap: () => onOpenTab(1),
                  ),
                ],
              ),
              const SectionTitle('باقاتك النشطة'),
              if (state.activeBundles.isEmpty)
                const NfCard(
                  child: Text(
                    'مفيش باقات نشطة دلوقتي. اختار باقة من تبويب الباقات.',
                    style: TextStyle(
                      fontFamily: Nf.font,
                      color: Nf.muted,
                      fontSize: 13,
                    ),
                  ),
                )
              else
                ...state.activeBundles.map((b) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ActiveBundleCard(bundle: b),
                    )),
              SectionTitle(
                'عروض ليك',
                action: 'كل العروض',
                onAction: () => onOpenTab(3),
              ),
              SizedBox(
                height: 148,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.offers.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) =>
                      _OfferCard(offer: state.offers[i], onTap: () => onOpenTab(3)),
                ),
              ),
              SectionTitle(
                'آخر العمليات',
                action: 'الكل',
                onAction: () => _push(context, BillsScreen(state: state)),
              ),
              NfCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (final tx in state.transactions.take(4))
                      _TxRow(tx: tx),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        NfAvatar(name: name),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'أهلاً بيك',
              style: TextStyle(
                fontFamily: Nf.font,
                fontSize: 12,
                color: Nf.muted,
              ),
            ),
            Text(
              name,
              style: const TextStyle(
                fontFamily: Nf.font,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Nf.text,
              ),
            ),
          ],
        ),
        const Spacer(),
        Stack(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Nf.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Nf.stroke),
              ),
              child: const Icon(Icons.notifications_none_rounded,
                  color: Nf.text, size: 22),
            ),
            Positioned(
              top: 11,
              left: 12,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Nf.danger,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.subscriber,
    required this.onTopUp,
    required this.onTransfer,
  });

  final Subscriber subscriber;
  final VoidCallback onTopUp;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: Nf.hero,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Nf.primary.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'رصيدك الحالي',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              TagPill(subscriber.plan, color: Nf.primary, dense: true),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                money(subscriber.balance),
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 40,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'ج.م',
                  style: TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 14,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.event_available_rounded,
                  size: 15, color: Colors.white60),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  'صالح حتى ${fmtDate(subscriber.validUntil)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 11.5,
                    color: Colors.white70,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.stars_rounded, size: 15, color: Nf.amber),
              const SizedBox(width: 5),
              Text(
                '${money(subscriber.points, decimals: 0)} نقطة',
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 11.5,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _MiniButton(
                label: 'شحن الرصيد',
                icon: Icons.add_rounded,
                onTap: onTopUp,
              ),
              const SizedBox(width: 10),
              _MiniButton(
                label: 'تحويل رصيد',
                icon: Icons.swap_horiz_rounded,
                onTap: onTransfer,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: Colors.white),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: Nf.font,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveBundleCard extends StatelessWidget {
  const _ActiveBundleCard({required this.bundle});

  final ActiveBundle bundle;

  @override
  Widget build(BuildContext context) {
    final colors = [Nf.primary, Nf.blue, Nf.amber, Nf.violet];
    return NfCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Nf.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.sim_card_rounded,
                    size: 18, color: Nf.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  bundle.name,
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Nf.text,
                  ),
                ),
              ),
              Text(
                'تنتهي ${fmtShortDate(bundle.expiresAt)}',
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 11.5,
                  color: Nf.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < bundle.quotas.length; i++)
                QuotaRing(
                  progress: bundle.quotas[i].progress,
                  label: bundle.quotas[i].label,
                  value: bundle.quotas[i].unit == 'ميجا'
                      ? dataLabel(bundle.quotas[i].remaining)
                      : '${bundle.quotas[i].remaining.toStringAsFixed(0)} ${bundle.quotas[i].unit}',
                  color: colors[i % colors.length],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer, required this.onTap});

  final Offer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: NfCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Nf.surfaceAlt,
            Nf.surfaceAlt.withValues(alpha: 0.65),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TagPill(offer.badge, color: Nf.amber, dense: true),
            const SizedBox(height: 12),
            Text(
              offer.title,
              style: const TextStyle(
                fontFamily: Nf.font,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Nf.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              offer.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: Nf.font,
                fontSize: 12,
                height: 1.5,
                color: Nf.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow({required this.tx});

  final Transaction tx;

  IconData get _icon {
    switch (tx.type) {
      case TxType.topup:
        return Icons.add_card_rounded;
      case TxType.transferOut:
      case TxType.transferIn:
        return Icons.swap_horiz_rounded;
      case TxType.bundle:
        return Icons.sim_card_rounded;
      case TxType.bill:
        return Icons.receipt_long_rounded;
      case TxType.offer:
        return Icons.stars_rounded;
      case TxType.refund:
        return Icons.undo_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final credit = tx.type.isCredit;
    final color = credit ? Nf.primary : Nf.muted;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Nf.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${tx.subtitle} • ${fmtShortDate(tx.date)}',
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 11,
                    color: Nf.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            signedMoney(tx.amount),
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: Nf.font,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: credit ? Nf.primary : Nf.text,
            ),
          ),
        ],
      ),
    );
  }
}
