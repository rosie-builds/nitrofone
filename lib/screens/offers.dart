import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final points = state.subscriber?.points ?? 0;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
            children: [
              const Text(
                'العروض',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Nf.text,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'نقاط نيترو بتتحول لميجا ودقايق وهدايا من شركائنا.',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 12.5,
                  color: Nf.muted,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: Nf.hero,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.stars_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'نقاط نيترو',
                          style: TextStyle(
                            fontFamily: Nf.font,
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          money(points, decimals: 0),
                          style: const TextStyle(
                            fontFamily: Nf.font,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'اكسب 5 نقاط لكل 10 ج.م',
                        style: TextStyle(
                          fontFamily: Nf.font,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SectionTitle('عروض متاحة'),
              for (final offer in state.offers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _OfferTile(
                    offer: offer,
                    points: points,
                    onRedeem: () => _redeem(context, offer),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _redeem(BuildContext context, Offer offer) async {
    if (offer.redeemed) return;
    try {
      await state.redeemOffer(offer.id);
      if (!context.mounted) return;
      showNfSnack(context, 'تم تفعيل "${offer.title}" على خطك');
    } catch (error) {
      if (!context.mounted) return;
      showNfSnack(context, 'نقاطك مش كافية للعرض ده', error: true);
    }
  }
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({
    required this.offer,
    required this.points,
    required this.onRedeem,
  });

  final Offer offer;
  final int points;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final canRedeem =
        !offer.redeemed && (offer.points == 0 || points >= offer.points);
    return NfCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Nf.amber.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.local_offer_rounded,
              color: Nf.amber,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        offer.title,
                        style: const TextStyle(
                          fontFamily: Nf.font,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Nf.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TagPill(offer.badge, color: Nf.amber, dense: true),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  offer.subtitle,
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 12,
                    height: 1.5,
                    color: Nf.muted,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      offer.points == 0 ? 'مجاني' : '${offer.points} نقطة',
                      style: const TextStyle(
                        fontFamily: Nf.font,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Nf.primary,
                      ),
                    ),
                    const Spacer(),
                    if (offer.redeemed)
                      const TagPill('مُفعّل', color: Nf.primary, dense: true)
                    else
                      SizedBox(
                        width: 110,
                        child: NfButton(
                          label: canRedeem ? 'استبدال' : 'نقاط غير كافية',
                          height: 36,
                          enabled: canRedeem,
                          onTap: canRedeem ? onRedeem : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
