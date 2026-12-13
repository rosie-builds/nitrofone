import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'bills.dart';
import 'offers.dart';
import 'topup.dart';
import 'transfer.dart';

/// الرئيسية: بانر برومو، شريط إجراء، كارت الباقة النشطة، وشبكة اختصارات.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state, required this.onOpenTab});

  final AppState state;
  final ValueChanged<int> onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _banner = 0;
  final int _feature = 0;

  AppState get state => widget.state;

  TextStyle _t(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color color = Nf.text,
    double? height,
  }) => TextStyle(
    fontFamily: Nf.font,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final sub = state.subscriber;
        if (sub == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final banners = _banners();
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 36),
            children: [
              _topBar(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
                child: Row(
                  children: [
                    Text(
                      'رصيدك ${money(sub.balance)} ج.م',
                      style: _t(13, weight: FontWeight.w700),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: const BoxDecoration(
                        color: Nf.muted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'صالح حتى ${fmtDate(sub.validUntil)}',
                      style: _t(12, color: Nf.muted),
                    ),
                  ],
                ),
              ),
              _bannerCarousel(banners),
              _dots(banners.length, _banner),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _actionBar(),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _featureCard(),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _grid(sub),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _recentTransactions(),
              ),
            ],
          ),
        );
      },
    );
  }

  // --------------------------------------------------------------- top bar
  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: Nf.hero,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Nf.primary.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Text(
                'N',
                style: _t(20, weight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text('نيتروفون', style: _t(16, weight: FontWeight.w700)),
          const Spacer(),
          _circleIcon(Icons.search_rounded),
          const SizedBox(width: 10),
          _circleIcon(Icons.notifications_none_rounded, dot: true),
        ],
      ),
    );
  }

  Widget _circleIcon(IconData icon, {bool dot = false}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Nf.surface,
        shape: BoxShape.circle,
        border: Border.all(color: Nf.stroke),
        boxShadow: Nf.shadow,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, size: 20, color: Nf.text),
          if (dot)
            Positioned(
              top: 10,
              left: 11,
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Nf.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- banner
  List<_Slide> _banners() {
    final bundles = state.bundles;
    final offers = state.offers;
    final mix = bundles.firstWhere(
      (b) => b.id == 'b-1',
      orElse: () => bundles.first,
    );
    return [
      _Slide(
        title: mix.name,
        body:
            '${dataLabel(mix.dataMb.toDouble())} + ${mix.minutes} دقيقة بـ ${money(mix.price, decimals: 0)} ج.م',
        cta: 'اشترك دلوقتي',
        icon: Icons.wifi_tethering_rounded,
      ),
      _Slide(
        title: offers.isNotEmpty ? offers.first.title : 'عروض نيتروفون',
        body: offers.isNotEmpty ? offers.first.subtitle : '',
        cta: 'اعرف أكتر',
        icon: Icons.card_giftcard_rounded,
      ),
      const _Slide(
        title: 'دبل الميجا',
        body: 'ضاعف باقة الإنترنت 7 أيام ببلاش',
        cta: 'فعّل العرض',
        icon: Icons.bolt_rounded,
      ),
    ];
  }

  Widget _bannerCarousel(List<_Slide> slides) {
    return SizedBox(
      height: 170,
      child: PageView.builder(
        itemCount: slides.length,
        onPageChanged: (i) => setState(() => _banner = i),
        itemBuilder: (context, i) {
          final s = slides[i];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _push(OffersScreen(state: state)),
              child: Container(
                decoration: BoxDecoration(
                  gradient: Nf.hero,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F101828),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: -30,
                      bottom: -40,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 34,
                      top: -30,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'نيتروفون',
                              style: _t(
                                10,
                                weight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.title,
                            style: _t(
                              22,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 220,
                            child: Text(
                              s.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: _t(
                                12.5,
                                color: Colors.white.withValues(alpha: 0.92),
                                height: 1.5,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  s.cta,
                                  style: _t(
                                    11.5,
                                    weight: FontWeight.w700,
                                    color: Nf.primaryDeep,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                s.icon,
                                size: 44,
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dots(int count, int active) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final on = i == active;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: on ? 16 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: on ? Nf.primary : const Color(0xFFD3D8E0),
              borderRadius: BorderRadius.circular(999),
            ),
          );
        }),
      ),
    );
  }

  // ------------------------------------------------------------ action bar
  Widget _actionBar() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _push(TopUpScreen(state: state)),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          gradient: Nf.hero,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Nf.primary.withValues(alpha: 0.22),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(Icons.bolt_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              'اشحن رصيدك دلوقتي',
              style: _t(14, weight: FontWeight.w700, color: Colors.white),
            ),
            const Spacer(),
            Text(
              'من 10 ج.م',
              style: _t(11.5, color: Colors.white.withValues(alpha: 0.85)),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Colors.white.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------- feature card
  Widget _featureCard() {
    final bundles = state.activeBundles;
    if (bundles.isEmpty) {
      return NfCard(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Text(
            'مفيش باقات نشطة دلوقتي.',
            style: _t(13, color: Nf.muted),
          ),
        ),
      );
    }
    final bundle = bundles[math.min(_feature, bundles.length - 1)];
    return NfCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _dots(bundles.length, _feature),
              const Spacer(),
              const Icon(Icons.sim_card_rounded, size: 17, color: Nf.primary),
              const SizedBox(width: 7),
              Text(bundle.name, style: _t(13.5, weight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'تنتهي ${fmtShortDate(bundle.expiresAt)}',
              style: _t(11, color: Nf.muted),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < bundle.quotas.length; i++)
                _ring(bundle.quotas[i], i),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              GestureDetector(
                onTap: () => widget.onOpenTab(2),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Nf.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'تفاصيل الباقة',
                    style: _t(12, weight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              ),
              const Spacer(),
              Text('استهلاكك الشهري', style: _t(11.5, color: Nf.muted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ring(Quota q, int i) {
    final colors = [Nf.primary, Nf.blue, Nf.violet];
    final color = colors[i % colors.length];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 66,
          height: 66,
          child: CustomPaint(
            painter: _RingPainter(progress: q.progress, color: color),
            child: Center(
              child: Text(
                '${(q.progress * 100).round()}%',
                style: _t(15, weight: FontWeight.w700, color: color),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(q.label, style: _t(11, color: Nf.muted)),
        const SizedBox(height: 1),
        Text(
          q.unit == 'ميجا'
              ? dataLabel(q.remaining)
              : '${q.remaining.toStringAsFixed(0)} ${q.unit}',
          style: _t(11.5, weight: FontWeight.w600),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ grid
  Widget _grid(Subscriber sub) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: [
        _tile(Icons.grid_view_rounded, 'باقات', () => widget.onOpenTab(1)),
        _tile(
          Icons.receipt_long_rounded,
          'الفاتورة',
          () => _push(BillsScreen(state: state)),
        ),
        _tile(
          Icons.swap_horiz_rounded,
          'تحويل',
          () => _push(TransferScreen(state: state)),
        ),
        _tile(
          Icons.add_card_rounded,
          'شحن الرصيد',
          () => _push(TopUpScreen(state: state)),
          subtitle: '${money(sub.balance)} ج.م',
        ),
        _tile(
          Icons.account_balance_wallet_rounded,
          'المحفظة',
          () => _push(OffersScreen(state: state)),
          subtitle: '${money(sub.points, decimals: 0)} نقطة',
        ),
        _promoTile(),
      ],
    );
  }

  Widget _tile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    String? subtitle,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Nf.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Nf.stroke),
            boxShadow: Nf.shadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Nf.tint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 18, color: Nf.primary),
              ),
              const Spacer(),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(13.5, weight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: Nf.muted,
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 1),
                Text(subtitle, style: _t(11.5, color: Nf.muted)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _promoTile() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _push(OffersScreen(state: state)),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: Nf.hero,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Nf.primary.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: -18,
              bottom: -22,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Text(
                  'عروض حصرية',
                  style: _t(13.5, weight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  'نقاط نيترو × 2',
                  style: _t(11.5, color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ transactions
  Widget _recentTransactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
          child: Row(
            children: [
              Text('آخر العمليات', style: _t(16, weight: FontWeight.w700)),
              const Spacer(),
              GestureDetector(
                onTap: () => _push(BillsScreen(state: state)),
                child: Text(
                  'الكل',
                  style: _t(12, weight: FontWeight.w600, color: Nf.primary),
                ),
              ),
            ],
          ),
        ),
        NfCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [for (final tx in state.transactions.take(3)) _txRow(tx)],
          ),
        ),
      ],
    );
  }

  Widget _txRow(Transaction tx) {
    final credit = tx.type.isCredit;
    final color = credit ? Nf.primary : Nf.muted;
    final icon = switch (tx.type) {
      TxType.topup => Icons.add_card_rounded,
      TxType.transferOut || TxType.transferIn => Icons.swap_horiz_rounded,
      TxType.bundle => Icons.sim_card_rounded,
      TxType.bill => Icons.receipt_long_rounded,
      TxType.offer => Icons.stars_rounded,
      TxType.refund => Icons.undo_rounded,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 17, color: color),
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
                  style: _t(13, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '${tx.subtitle} • ${fmtShortDate(tx.date)}',
                  style: _t(11, color: Nf.muted),
                ),
              ],
            ),
          ),
          Text(
            '\u2066${credit ? '+' : '−'}${money(tx.amount.abs())}\u2069',
            style: _t(
              13,
              weight: FontWeight.w700,
              color: credit ? color : Nf.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _Slide {
  const _Slide({
    required this.title,
    required this.body,
    required this.cta,
    required this.icon,
  });

  final String title;
  final String body;
  final String cta;
  final IconData icon;
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.11;
    final rect = Offset.zero & size;
    final inner = rect.deflate(stroke / 2);
    canvas.drawArc(
      inner,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Nf.tint,
    );
    canvas.drawArc(
      inner,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}
