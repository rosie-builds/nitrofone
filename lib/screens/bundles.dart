import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BundlesScreen extends StatefulWidget {
  const BundlesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<BundlesScreen> createState() => _BundlesScreenState();
}

class _BundlesScreenState extends State<BundlesScreen> {
  BundleCategory? _filter;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final all = widget.state.bundles;
        final list = _filter == null
            ? all
            : all.where((b) => b.category == _filter).toList();
        return SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(
                  'الباقات',
                  style: TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Nf.text,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  'اختار اللي يناسب استهلاكك، والاشتراك بخصم فوري من الرصيد.',
                  style: TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 12.5,
                    color: Nf.muted,
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.only(start: 20, end: 20),
                  children: [
                    _FilterChip(
                      label: 'الكل',
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    for (final c in BundleCategory.values)
                      _FilterChip(
                        label: c.label,
                        selected: _filter == c,
                        onTap: () => setState(() => _filter = c),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _BundleCard(
                    bundle: list[i],
                    onSubscribe: () => _confirm(list[i]),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirm(Bundle bundle) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SubscribeSheet(bundle: bundle),
    );
    if (ok != true || !mounted) return;
    try {
      await widget.state.subscribeBundle(bundle);
      if (!mounted) return;
      showNfSnack(context, 'تم تفعيل ${bundle.name} ✅');
    } catch (error) {
      if (!mounted) return;
      showNfSnack(context, 'مقدرناش نكمل: الرصيد مش كافي', error: true);
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? Nf.primary : Nf.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? Nf.primary : Nf.stroke),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: Nf.font,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? const Color(0xFF04231A) : Nf.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BundleCard extends StatelessWidget {
  const _BundleCard({required this.bundle, required this.onSubscribe});

  final Bundle bundle;
  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    return NfCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            bundle.name,
                            style: const TextStyle(
                              fontFamily: Nf.font,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Nf.text,
                            ),
                          ),
                        ),
                        if (bundle.badge != null) ...[
                          const SizedBox(width: 8),
                          TagPill(bundle.badge!, color: Nf.amber, dense: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bundle.subtitle,
                      style: const TextStyle(
                        fontFamily: Nf.font,
                        fontSize: 12.5,
                        height: 1.5,
                        color: Nf.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    money(bundle.price, decimals: 0),
                    style: const TextStyle(
                      fontFamily: Nf.font,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Nf.primary,
                    ),
                  ),
                  const Text(
                    'ج.م',
                    style: TextStyle(
                      fontFamily: Nf.font,
                      fontSize: 11,
                      color: Nf.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (bundle.dataMb > 0)
                TagPill(
                  dataLabel(bundle.dataMb.toDouble()),
                  color: Nf.blue,
                  icon: Icons.wifi_rounded,
                ),
              if (bundle.minutes > 0)
                TagPill(
                  '${bundle.minutes} دقيقة',
                  color: Nf.primary,
                  icon: Icons.call_rounded,
                ),
              if (bundle.sms > 0)
                TagPill(
                  '${bundle.sms} رسالة',
                  color: Nf.violet,
                  icon: Icons.sms_rounded,
                ),
              TagPill(
                '${bundle.days} يوم',
                color: Nf.muted,
                icon: Icons.schedule_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: NfButton(label: 'اشترك', height: 44, onTap: onSubscribe),
          ),
        ],
      ),
    );
  }
}

class _SubscribeSheet extends StatelessWidget {
  const _SubscribeSheet({required this.bundle});

  final Bundle bundle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Nf.stroke,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'تأكيد الاشتراك',
            style: TextStyle(
              fontFamily: Nf.font,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Nf.text,
            ),
          ),
          const SizedBox(height: 16),
          NfCard(
            color: Nf.surfaceAlt,
            child: Column(
              children: [
                _row('الباقة', bundle.name),
                const SizedBox(height: 10),
                _row('السعر', '${money(bundle.price)} ج.م'),
                const SizedBox(height: 10),
                _row('المدة', '${bundle.days} يوم'),
                const SizedBox(height: 10),
                _row('الدفع', 'خصم من الرصيد'),
              ],
            ),
          ),
          const SizedBox(height: 18),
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
                  label: 'تأكيد',
                  onTap: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Row(
    children: [
      Text(
        label,
        style: const TextStyle(
          fontFamily: Nf.font,
          fontSize: 12.5,
          color: Nf.muted,
        ),
      ),
      const Spacer(),
      Text(
        value,
        style: const TextStyle(
          fontFamily: Nf.font,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Nf.text,
        ),
      ),
    ],
  );
}
