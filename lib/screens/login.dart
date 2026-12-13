import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';
import 'splash.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state});

  final AppState state;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phone = TextEditingController(
    text: '1012345678',
  );
  final TextEditingController _otp = TextEditingController();
  bool _otpStep = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (_phone.text.trim().length < 9) {
      setState(() => _error = 'اكتب رقم الموبايل بالكامل (11 رقم)');
      return;
    }
    setState(() {
      _error = null;
      _otpStep = true;
    });
  }

  Future<void> _verify() async {
    if (_otp.text.trim().length < 4) {
      setState(() => _error = 'كود التحقق 4 أرقام');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final digits = _phone.text.trim();
    final formatted =
        '0${digits.substring(0, 3)} ${digits.substring(3, 6)} ${digits.substring(6)}';
    await widget.state.signIn(formatted);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ShellScreen(state: widget.state)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerRight,
                child: BrandMark(size: 64),
              ),
              const SizedBox(height: 28),
              Text(
                _otpStep ? 'كود التحقق' : 'أهلاً بيك في نيتروفون',
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: Nf.text,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _otpStep
                    ? 'بعتنالك كود على 0${_phone.text} — اكتبه تحت عشان نكمل'
                    : 'ادخل رقمك واشحن، تابع استهلاكك، واشترك في باقاتك في ثواني.',
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 14,
                  color: Nf.muted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),
              if (!_otpStep) ...[
                const _FieldLabel('رقم الموبايل'),
                const SizedBox(height: 8),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Nf.text,
                    letterSpacing: 1.2,
                  ),
                  decoration: const InputDecoration(
                    hintText: '1012345678',
                    prefixIcon: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                      child: Text(
                        '+20',
                        style: TextStyle(
                          fontFamily: Nf.font,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Nf.primary,
                        ),
                      ),
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                NfButton(
                  label: 'التالي',
                  icon: Icons.arrow_forward_rounded,
                  onTap: _sendCode,
                ),
              ] else ...[
                const _FieldLabel('كود التحقق'),
                const SizedBox(height: 8),
                TextField(
                  controller: _otp,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Nf.text,
                    letterSpacing: 14,
                  ),
                  decoration: const InputDecoration(hintText: '••••'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => setState(() => _otpStep = false),
                      child: const Text('تغيير الرقم'),
                    ),
                    const Spacer(),
                    const Text(
                      'إعادة إرسال بعد 0:30',
                      style: TextStyle(
                        fontFamily: Nf.font,
                        fontSize: 12,
                        color: Nf.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                NfButton(
                  label: _busy ? 'جاري التحقق…' : 'دخول',
                  onTap: _busy ? null : _verify,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(
                  _error!,
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 13,
                    color: Nf.danger,
                  ),
                ),
              ],
              const SizedBox(height: 34),
              NfCard(
                color: Nf.surface.withValues(alpha: 0.6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      color: Nf.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'نيتروفون مش بيطلب منك كلمة سر ولا بيانات كارت في أي مكالمة. الكود بيتبعت من التطبيق بس.',
                        style: TextStyle(
                          fontFamily: Nf.font,
                          fontSize: 12,
                          height: 1.6,
                          color: Nf.muted.withValues(alpha: 0.95),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: Nf.font,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Nf.muted,
      ),
    );
  }
}
