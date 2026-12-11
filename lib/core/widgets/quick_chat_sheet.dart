import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import '../theme/tariqak_colors.dart';

class _ChatMsg {
  const _ChatMsg({required this.text, required this.fromMe, required this.time});
  final String text;
  final bool fromMe;
  final String time;
}

Future<void> showQuickChatSheet(
  BuildContext context, {
  required String partnerName,
  required String partnerRole,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _QuickChatBody(partnerName: partnerName, partnerRole: partnerRole),
  );
}

class _QuickChatBody extends StatefulWidget {
  const _QuickChatBody({required this.partnerName, required this.partnerRole});
  final String partnerName;
  final String partnerRole;

  @override
  State<_QuickChatBody> createState() => _QuickChatBodyState();
}

class _QuickChatBodyState extends State<_QuickChatBody> {
  final _ctrl = TextEditingController();
  late final List<_ChatMsg> _messages = [
    const _ChatMsg(
      text: 'أهلاً بحضرتك، أنا في طريقي إليك الآن في مدينة الشروق.',
      fromMe: false,
      time: '10:25 م',
    ),
    const _ChatMsg(
      text: 'ممتاز، أنا منتظر أمام البوابة ومشغل إشارات الانتظار.',
      fromMe: true,
      time: '10:26 م',
    ),
  ];

  void _send(String txt) {
    final clean = txt.trim();
    if (clean.isEmpty) return;
    setState(() {
      _messages.add(_ChatMsg(text: clean, fromMe: true, time: context.tr('الآن', 'Now')));
      _ctrl.clear();
    });
    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMsg(
          text: context.tr('تم الاستلام، سأكون عندك خلال دقائق بإذن الله.', 'Got it, arriving in a few minutes!'),
          fromMe: false,
          time: context.tr('الآن', 'Now'),
        ));
      });
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final quickReplies = [
      context.tr('أنا أمام البوابة', 'At the gate'),
      context.tr('كم متبقي للوصول؟', 'ETA update?'),
      context.tr('اتصل بي عند الوصول', 'Call on arrival'),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SizedBox(
        height: 440,
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: c.electricBlue.withValues(alpha: 0.14),
                  child: Icon(Icons.engineering, color: c.electricBlue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.partnerName, style: AppTypography.titleSm(c.textPrimary)),
                      Text(widget.partnerRole, style: AppTypography.captionSm(c.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(999)),
                  child: Text(context.tr('متصل', 'Online'), style: AppTypography.captionSm(c.successGreen)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: _messages.length,
                itemBuilder: (_, i) {
                  final m = _messages[i];
                  return Align(
                    alignment: m.fromMe ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: const BoxConstraints(maxWidth: 270),
                      decoration: BoxDecoration(
                        color: m.fromMe ? c.electricBlue : c.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.text, style: AppTypography.bodyMd(m.fromMe ? Colors.white : c.textPrimary)),
                          const SizedBox(height: 2),
                          Text(
                            m.time,
                            style: AppTypography.captionSm(
                              m.fromMe ? Colors.white.withValues(alpha: 0.78) : c.textSecondary,
                            ).copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: quickReplies.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(quickReplies[i], style: AppTypography.captionSm(c.electricBlue)),
                  backgroundColor: c.surfaceElevated,
                  side: BorderSide(color: c.border),
                  onPressed: () => _send(quickReplies[i]),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: _send,
                    decoration: InputDecoration(
                      hintText: context.tr('اكتب رسالتك...', 'Type a message...'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _send(_ctrl.text),
                  style: IconButton.styleFrom(backgroundColor: c.electricBlue, foregroundColor: Colors.white),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
