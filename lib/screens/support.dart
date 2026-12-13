import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key, required this.state});

  final AppState state;

  static const _faq = [
    (
      'إزاي أحول رصيد لخط تاني؟',
      'من الرئيسية اختار "تحويل"، اكتب رقم المستلم والمبلغ، وأكد. التحويل بيتم فورًا داخل شبكة نيتروفون.',
    ),
    (
      'ليه الباقة مش بتتفعل بعد الاشتراك؟',
      'لو رصيدك كافي، الباقة بتتفعل فورًا وبتظهر في "باقاتك النشطة". لو الرصيد مش كافي هتلاقي رسالة توضح كده.',
    ),
    (
      'أقدر أشتري باقة وأنا بره مصر؟',
      'أيوه، التطبيق شغال على الواي فاي بره مصر. الاستهلاك بيتحسب على الباقة نفسها مش على التجوال.',
    ),
    (
      'إزاي أعرف استهلاكي اليومي؟',
      'تبويب "الاستهلاك" فيه رسم بياني لآخر 7 أيام وتفصيل حسب كل تطبيق.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('خدمة العملاء'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Row(
            children: [
              _ContactCard(
                icon: Icons.call_rounded,
                label: 'اتصل بـ 111',
                onTap: () => showNfSnack(context, 'بنحولك على 111…'),
              ),
              const SizedBox(width: 12),
              _ContactCard(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'محادثة فورية',
                onTap: () =>
                    showNfSnack(context, 'جاري توصيلك بأحد ممثلي الخدمة…'),
              ),
            ],
          ),
          const SectionTitle('أسئلة متكررة'),
          for (final item in _faq)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Nf.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Nf.stroke),
                ),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  color: Nf.surface,
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      iconColor: Nf.primary,
                      collapsedIconColor: Nf.muted,
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      title: Text(
                        item.$1,
                        style: const TextStyle(
                          fontFamily: Nf.font,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Nf.text,
                        ),
                      ),
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            item.$2,
                            style: const TextStyle(
                              fontFamily: Nf.font,
                              fontSize: 12.5,
                              height: 1.7,
                              color: Nf.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SectionTitle('ابعتلنا شكوى'),
          NfCard(
            child: Column(
              children: [
                const TextField(
                  maxLines: 4,
                  style: TextStyle(
                    fontFamily: Nf.font,
                    fontSize: 13,
                    color: Nf.text,
                  ),
                  decoration: InputDecoration(
                    hintText: 'اكتب المشكلة بالتفصيل…',
                  ),
                ),
                const SizedBox(height: 12),
                NfButton(
                  label: 'إرسال',
                  icon: Icons.send_rounded,
                  onTap: () => showNfSnack(
                    context,
                    'تم استلام شكوتك، رقم التذكرة #48120',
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

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: NfCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Nf.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Nf.primary, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                fontFamily: Nf.font,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Nf.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
