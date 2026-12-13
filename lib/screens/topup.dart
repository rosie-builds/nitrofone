import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key, required this.state});

  final AppState state;

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  static const _amounts = [25, 50, 100, 200, 500];
  static const _methods = [
    'محفظة نيترو',
    'فودافون كاش',
    'كارت بنكي',
    'كود شحن',
  ];

  double _amount = 100;
  String _method = _methods.first;
  final TextEditingController _custom = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (_amount < 5) {
      showNfSnack(context, 'أقل مبلغ للشحن 5 ج.م', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.state.topUp(_amount, _method);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        builder: (context) => _SuccessSheet(
          title: 'تم الشحن بنجاح',
          subtitle: 'اتضاف ${money(_amount)} ج.م لرصيدك عن طريق $_method',
          amount: money(_amount),
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      showNfSnack(context, 'الشحن متمّش، جرّب تاني', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.state.subscriber?.balance ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('شحن الرصيد'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          NfCard(
            color: Nf.surfaceAlt,
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Nf.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                const Text(
                  'رصيدك الحالي',
                  style: TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 13,
                    color: Nf.muted,
                  ),
                ),
                const Spacer(),
                Text(
                  '${money(balance)} ج.م',
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Nf.text,
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('المبلغ'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final a in _amounts)
                _AmountChip(
                  value: a,
                  selected: _amount == a.toDouble(),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _amount = a.toDouble();
                      _custom.clear();
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _custom,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 15,
              color: Nf.text,
            ),
            onChanged: (v) {
              final parsed = double.tryParse(v);
              if (parsed != null) setState(() => _amount = parsed);
            },
            decoration: const InputDecoration(
              hintText: 'مبلغ تاني (بالجنيه)',
              prefixIcon: Icon(Icons.edit_rounded, color: Nf.muted, size: 18),
            ),
          ),
          const SectionTitle('طريقة الدفع'),
          for (final m in _methods)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MethodTile(
                label: m,
                selected: _method == m,
                onTap: () => setState(() => _method = m),
              ),
            ),
          const SizedBox(height: 18),
          NfButton(
            label: _busy ? 'جاري الشحن…' : 'شحن ${money(_amount)} ج.م',
            icon: Icons.bolt_rounded,
            onTap: _busy ? null : _pay,
          ),
          const SizedBox(height: 12),
          const Text(
            'الشحن بيظهر في الرصيد فورًا. في حالة أي مشكلة كلّم خدمة العملاء على 111.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: Nf.font,
              fontSize: 11,
              height: 1.6,
              color: Nf.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  const _AmountChip({
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final int value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 96,
          height: 58,
          decoration: BoxDecoration(
            color: selected ? Nf.primary.withValues(alpha: 0.14) : Nf.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? Nf.primary : Nf.stroke,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$value',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: selected ? Nf.primary : Nf.text,
                ),
              ),
              Text(
                'جنيه',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 10.5,
                  color: selected ? Nf.primary : Nf.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NfCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: selected ? Nf.primary.withValues(alpha: 0.08) : Nf.surface,
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: selected ? Nf.primary : Nf.muted,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Nf.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessSheet extends StatelessWidget {
  const _SuccessSheet({
    required this.title,
    required this.subtitle,
    required this.amount,
  });

  final String title;
  final String subtitle;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: Nf.primary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, color: Nf.primary, size: 38),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Nf.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 13,
              height: 1.6,
              color: Nf.muted,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '$amount ج.م',
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: Nf.primary,
            ),
          ),
          const SizedBox(height: 24),
          NfButton(label: 'تمام', onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}
