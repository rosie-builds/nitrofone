import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'login.dart';
import 'support.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;
  bool _biometrics = false;
  bool _dataSaver = true;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final sub = widget.state.subscriber;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
            children: [
              const Text(
                'حسابي',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Nf.text,
                ),
              ),
              const SizedBox(height: 16),
              NfCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    NfAvatar(name: sub?.name ?? 'ن', size: 56),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sub?.name ?? '—',
                          style: const TextStyle(
                            fontFamily: Nf.font,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Nf.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          sub?.msisdn ?? '—',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontFamily: Nf.font,
                            fontSize: 13,
                            letterSpacing: 1,
                            color: Nf.muted,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    TagPill(sub?.plan ?? '—', color: Nf.primary, dense: true),
                  ],
                ),
              ),
              const SectionTitle('خطوطي'),
              NfCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _LineTile(
                      number: sub?.msisdn ?? '—',
                      label: 'الخط الأساسي',
                      active: true,
                    ),
                    const _LineTile(
                      number: '0109 887 1122',
                      label: 'خط إضافي',
                      active: false,
                    ),
                  ],
                ),
              ),
              const SectionTitle('الإعدادات'),
              NfCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    _SwitchTile(
                      icon: Icons.notifications_active_outlined,
                      label: 'إشعارات الاستهلاك',
                      value: _notifications,
                      onChanged: (v) => setState(() => _notifications = v),
                    ),
                    const Divider(indent: 56),
                    _SwitchTile(
                      icon: Icons.fingerprint_rounded,
                      label: 'الدخول بالبصمة',
                      value: _biometrics,
                      onChanged: (v) => setState(() => _biometrics = v),
                    ),
                    const Divider(indent: 56),
                    _SwitchTile(
                      icon: Icons.data_saver_on_rounded,
                      label: 'توفير البيانات في الخلفية',
                      value: _dataSaver,
                      onChanged: (v) => setState(() => _dataSaver = v),
                    ),
                  ],
                ),
              ),
              const SectionTitle('المساعدة'),
              NfCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    _LinkTile(
                      icon: Icons.support_agent_rounded,
                      label: 'خدمة العملاء',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SupportScreen(state: widget.state),
                        ),
                      ),
                    ),
                    const Divider(indent: 56),
                    _LinkTile(
                      icon: Icons.info_outline_rounded,
                      label: 'عن نيتروفون',
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'نيتروفون',
                        applicationVersion: '1.0.0',
                        applicationIcon: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(Icons.bolt_rounded, color: Nf.primary),
                        ),
                        children: const [
                          Text(
                            'تطبيق مشتركي نيتروفون: الرصيد، الباقات، الاستهلاك، والفواتير في مكان واحد.',
                            style: TextStyle(fontFamily: Nf.font, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              GhostButton(
                label: 'تسجيل خروج',
                icon: Icons.logout_rounded,
                onTap: () {
                  widget.state.signOut();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => LoginScreen(state: widget.state),
                    ),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'نيتروفون — الإصدار 1.0.0',
                  style: TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 11,
                    color: Nf.muted,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.number,
    required this.label,
    required this.active,
  });

  final String number;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: (active ? Nf.primary : Nf.muted).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.sim_card_rounded,
              size: 18,
              color: active ? Nf.primary : Nf.muted,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  color: Nf.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 11,
                  color: Nf.muted,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (active) const TagPill('نشط', color: Nf.primary, dense: true),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Nf.muted),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: Nf.font,
                fontSize: 13.5,
                color: Nf.text,
              ),
            ),
          ),
          NfSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Nf.muted),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 13.5,
                    color: Nf.text,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 13,
                color: Nf.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
