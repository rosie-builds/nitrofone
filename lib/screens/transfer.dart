import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key, required this.state});

  final AppState state;

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final TextEditingController _number = TextEditingController();
  final TextEditingController _amount = TextEditingController(text: '25');
  bool _busy = false;

  @override
  void dispose() {
    _number.dispose();
    _amount.dispose();
    super.dispose();
  }

  String get _formattedNumber {
    final raw = _number.text.trim();
    if (raw.length == 11) {
      return '0${raw.substring(0, 3)} ${raw.substring(3, 6)} ${raw.substring(6)}';
    }
    return raw;
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amount.text) ?? 0;
    if (_number.text.trim().length != 11) {
      showNfSnack(context, 'اكتب رقم الموبايل 11 رقم', error: true);
      return;
    }
    if (amount < 5) {
      showNfSnack(context, 'أقل مبلغ للتحويل 5 ج.م', error: true);
      return;
    }
    final ok = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) =>
          _ConfirmTransfer(number: _formattedNumber, amount: amount),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.state.transfer(_formattedNumber, amount);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        builder: (context) =>
            _TransferSuccess(number: _formattedNumber, amount: amount),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      showNfSnack(context, 'التحويل متمّش: الرصيد مش كافي', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.state.subscriber?.balance ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('تحويل رصيد'),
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
                  color: Nf.blue,
                  size: 20,
                ),
                const SizedBox(width: 10),
                const Text(
                  'المتاح للتحويل',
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
          const SectionTitle('رقم المستلم'),
          TextField(
            controller: _number,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 16,
              letterSpacing: 1.2,
              color: Nf.text,
            ),
            decoration: const InputDecoration(
              hintText: '01xxxxxxxxx',
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: Nf.muted,
                size: 20,
              ),
            ),
          ),
          const SectionTitle('المبلغ'),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Nf.text,
            ),
            decoration: const InputDecoration(
              suffixText: 'ج.م',
              suffixStyle: TextStyle(
                fontFamily: Nf.font,
                fontSize: 13,
                color: Nf.muted,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final v in [10, 25, 50, 100])
                ActionChip(
                  onPressed: () => setState(() => _amount.text = '$v'),
                  backgroundColor: Nf.surface,
                  side: const BorderSide(color: Nf.stroke),
                  label: Text(
                    '$v ج.م',
                    style: const TextStyle(
                      fontFamily: Nf.font,
                      fontSize: 12,
                      color: Nf.text,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 26),
          NfButton(
            label: _busy ? 'جاري التحويل…' : 'تحويل',
            icon: Icons.swap_horiz_rounded,
            onTap: _busy ? null : _submit,
          ),
          const SizedBox(height: 12),
          const Text(
            'التحويل متاح داخل شبكة نيتروفون فقط، والحد الأقصى 500 ج.م في اليوم.',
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

class _ConfirmTransfer extends StatelessWidget {
  const _ConfirmTransfer({required this.number, required this.amount});

  final String number;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: Nf.blue.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.swap_horiz_rounded,
              color: Nf.blue,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'تحويل ${money(amount)} ج.م',
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Nf.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'إلى $number',
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 13,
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
                  label: 'تأكيد التحويل',
                  onTap: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TransferSuccess extends StatelessWidget {
  const _TransferSuccess({required this.number, required this.amount});

  final String number;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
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
          const Text(
            'تم التحويل',
            style: TextStyle(
              fontFamily: Nf.font,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Nf.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${money(amount)} ج.م وصلت لـ $number',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 13,
              height: 1.6,
              color: Nf.muted,
            ),
          ),
          const SizedBox(height: 24),
          NfButton(label: 'تمام', onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}
