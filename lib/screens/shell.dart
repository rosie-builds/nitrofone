import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'bundles.dart';
import 'home.dart';
import 'profile.dart';
import 'topup.dart';
import 'usage.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key, required this.state, this.initialIndex = 0});

  final AppState state;
  final int initialIndex;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        state: widget.state,
        onOpenTab: (i) => setState(() => _index = i),
      ),
      BundlesScreen(state: widget.state),
      UsageScreen(state: widget.state),
      ProfileScreen(state: widget.state),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _NfNavBar(
        index: _index,
        onChanged: (i) => setState(() => _index = i),
        onCentre: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => TopUpScreen(state: widget.state)),
        ),
      ),
    );
  }
}

class _NfNavBar extends StatelessWidget {
  const _NfNavBar({
    required this.index,
    required this.onChanged,
    required this.onCentre,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final VoidCallback onCentre;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Nf.surface,
        border: Border(top: BorderSide(color: Nf.stroke)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 74,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  _item(0, Icons.home_rounded, 'الرئيسية'),
                  _item(1, Icons.grid_view_rounded, 'الباقات'),
                  const Spacer(),
                  _item(2, Icons.insights_rounded, 'الاستهلاك'),
                  _item(3, Icons.person_rounded, 'حسابي'),
                ],
              ),
              Positioned(
                top: -22,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: onCentre,
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: Nf.hero,
                        shape: BoxShape.circle,
                        border: Border.all(color: Nf.surface, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Nf.primary.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int i, IconData icon, String label) {
    final active = i == index;
    final color = active ? Nf.primary : Nf.muted;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onChanged(i),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
