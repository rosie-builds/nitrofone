import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

enum _UsageTab { data, minutes, sms }

class UsageScreen extends StatefulWidget {
  const UsageScreen({super.key, required this.state});

  final AppState state;

  @override
  State<UsageScreen> createState() => _UsageScreenState();
}

class _UsageScreenState extends State<UsageScreen> {
  _UsageTab _tab = _UsageTab.data;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final days = widget.state.usageDays;
        final quotas = widget.state.activeBundles
            .expand((b) => b.quotas)
            .toList(growable: false);

        final (total, remaining, unit, color) = switch (_tab) {
          _UsageTab.data => (
            _sum(quotas, 'data', 'ميجا'),
            _left(quotas, 'data'),
            'ميجا',
            Nf.primary,
          ),
          _UsageTab.minutes => (
            _sum(quotas, 'minutes', 'دقيقة'),
            _left(quotas, 'minutes'),
            'دقيقة',
            Nf.blue,
          ),
          _UsageTab.sms => (
            _sum(quotas, 'sms', 'رسالة'),
            _left(quotas, 'sms'),
            'رسالة',
            Nf.violet,
          ),
        };

        final values = days
            .map(
              (d) => switch (_tab) {
                _UsageTab.data => d.dataMb,
                _UsageTab.minutes => d.minutes.toDouble(),
                _UsageTab.sms => d.sms.toDouble(),
              },
            )
            .toList(growable: false);
        const shortDays = ['اثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت', 'أحد'];
        final labels = days
            .map((d) => shortDays[d.day.weekday - 1])
            .toList(growable: false);
        final total7 = values.fold(0.0, (a, b) => a + b);

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
            children: [
              const Text(
                'الاستهلاك',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Nf.text,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'تابع اللي فاضل في باقاتك يوم بيوم.',
                style: TextStyle(
                  fontFamily: Nf.font,
                  fontSize: 12.5,
                  color: Nf.muted,
                ),
              ),
              const SizedBox(height: 18),
              _Segmented(
                index: _tab.index,
                onChanged: (i) => setState(() => _tab = _UsageTab.values[i]),
              ),
              const SizedBox(height: 18),
              NfCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المتبقي من $unit',
                      style: const TextStyle(
                        fontFamily: Nf.font,
                        fontSize: 13,
                        color: Nf.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          unit == 'ميجا'
                              ? dataLabel(remaining)
                              : '${remaining.toStringAsFixed(0)} $unit',
                          style: TextStyle(
                            fontFamily: Nf.font,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: color,
                            height: 1.1,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'من إجمالي ${unit == 'ميجا' ? dataLabel(total) : '${total.toStringAsFixed(0)} $unit'}',
                          style: const TextStyle(
                            fontFamily: Nf.font,
                            fontSize: 11.5,
                            color: Nf.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 9,
                        value: total <= 0 ? 0 : (remaining / total).clamp(0, 1),
                        backgroundColor: Nf.stroke,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'استهلكت ${unit == 'ميجا' ? dataLabel(total - remaining) : '${(total - remaining).toStringAsFixed(0)} $unit'} من بداية الشهر',
                      style: const TextStyle(
                        fontFamily: Nf.font,
                        fontSize: 11.5,
                        color: Nf.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SectionTitle('آخر 7 أيام'),
              NfCard(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
                child: Column(
                  children: [
                    NfBarChart(values: values, labels: labels, color: color),
                    const SizedBox(height: 14),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _MiniStat(
                          label: 'إجمالي الأسبوع',
                          value: unit == 'ميجا'
                              ? dataLabel(total7)
                              : '${total7.toStringAsFixed(0)} $unit',
                        ),
                        _MiniStat(
                          label: 'المتوسط اليومي',
                          value: unit == 'ميجا'
                              ? dataLabel(total7 / 7)
                              : '${(total7 / 7).toStringAsFixed(0)} $unit',
                        ),
                        _MiniStat(
                          label: 'أعلى يوم',
                          value: unit == 'ميجا'
                              ? dataLabel(
                                  values.isEmpty
                                      ? 0
                                      : values.reduce((a, b) => a > b ? a : b),
                                )
                              : '${values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b).toStringAsFixed(0)} $unit',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_tab == _UsageTab.data) ...[
                const SectionTitle('الاستهلاك حسب التطبيق'),
                NfCard(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      for (final app in widget.state.appUsage)
                        _AppUsageRow(app: app),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  double _sum(List<Quota> quotas, String key, String unit) =>
      quotas.where((q) => q.key == key).fold(0.0, (sum, q) => sum + q.total);

  double _left(List<Quota> quotas, String key) => quotas
      .where((q) => q.key == key)
      .fold(0.0, (sum, q) => sum + q.remaining);
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _labels = ['إنترنت', 'دقايق', 'رسايل'];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Nf.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Nf.stroke),
        boxShadow: Nf.shadow,
      ),
      child: Row(
        children: List.generate(_labels.length, (i) {
          final selected = i == index;
          return Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(11),
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: selected ? Nf.tint : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: selected
                          ? Nf.primary.withValues(alpha: 0.4)
                          : Colors.transparent,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _labels[i],
                    style: TextStyle(
                      fontFamily: Nf.font,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? Nf.primary : Nf.muted,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Nf.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: Nf.font,
              fontSize: 10.5,
              color: Nf.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppUsageRow extends StatelessWidget {
  const _AppUsageRow({required this.app});

  final AppUsage app;

  @override
  Widget build(BuildContext context) {
    final color = Color(app.tint);
    final max = 6120.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(Icons.apps_rounded, size: 17, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      app.name,
                      style: const TextStyle(
                        fontFamily: Nf.font,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Nf.text,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      dataLabel(app.mb),
                      style: const TextStyle(
                        fontFamily: Nf.font,
                        fontSize: 11.5,
                        color: Nf.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: (app.mb / max).clamp(0.02, 1),
                    backgroundColor: Nf.stroke,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
