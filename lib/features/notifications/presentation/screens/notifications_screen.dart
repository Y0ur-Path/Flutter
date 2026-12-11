import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/notifications_cubit.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  (IconData, Color) _style(BuildContext context, NotificationType type) {
    final c = context.colors;
    return switch (type) {
      NotificationType.offer => (Icons.local_offer, c.electricBlue),
      NotificationType.update => (Icons.local_shipping, c.teal),
      NotificationType.promo => (Icons.percent, c.accentPurple),
      NotificationType.system => (Icons.shield_outlined, c.sosRed),
      NotificationType.rating => (Icons.star_rounded, c.warningAmber),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<NotificationsCubit>().state;
    final cubit = context.read<NotificationsCubit>();

    final tabs = [
      (NotificationFilter.all, context.tr('الكل', 'All')),
      (NotificationFilter.offers, context.tr('العروض', 'Offers')),
      (NotificationFilter.updates, context.tr('التحديثات', 'Updates')),
      (NotificationFilter.promos, context.tr('الخصومات', 'Promos')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('مركز الإشعارات', 'Notifications Center')),
        actions: [
          TextButton.icon(
            onPressed: cubit.markAllRead,
            icon: const Icon(Icons.done_all, size: 18),
            label: Text(context.tr('تحديد كمقروء', 'Read All')),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
              child: Row(
                children: tabs.map((t) {
                  final active = state.filter == t.$1;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(t.$2, style: AppTypography.captionSm(active ? Colors.white : c.textPrimary)),
                      selected: active,
                      selectedColor: c.electricBlue,
                      backgroundColor: c.cardBg,
                      side: BorderSide(color: active ? c.electricBlue : c.border),
                      onSelected: (_) => cubit.setFilter(t.$1),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: state.filtered.isEmpty
                  ? Center(
                      child: Text(context.tr('لا توجد إشعارات حالياً', 'No notifications'), style: AppTypography.bodyMd(c.textSecondary)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                      itemCount: state.filtered.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        if (i == state.filtered.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: TariqakSecondaryButton(
                              label: context.tr('مسح كافة الإشعارات القديمة', 'Clear Read Notifications'),
                              icon: Icons.delete_sweep_outlined,
                              color: c.textSecondary,
                              onPressed: cubit.clearRead,
                            ),
                          );
                        }
                        final n = state.filtered[i];
                        final (icon, color) = _style(context, n.type);
                        return Material(
                          color: n.unread ? c.surfaceElevated : c.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              cubit.markRead(n.id);
                              if (n.actionRoute != null) context.push(n.actionRoute!);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: n.unread ? color.withValues(alpha: 0.4) : c.border),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(icon, color: color, size: 22),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: Text(n.titleAr, style: AppTypography.labelMd(c.textPrimary))),
                                            if (n.unread)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(color: c.electricBlue, shape: BoxShape.circle),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(n.bodyAr, style: AppTypography.bodyMd(c.textSecondary)),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Text(n.timeLabelAr, style: AppTypography.captionSm(c.textSecondary)),
                                            const Spacer(),
                                            if (n.promoCode != null)
                                              ActionChip(
                                                avatar: const Icon(Icons.copy, size: 14),
                                                label: Text(n.promoCode!, style: AppTypography.numeric(c.accentPurple, size: 12)),
                                                onPressed: () => Launchers.copy(
                                                  context,
                                                  n.promoCode!,
                                                  message: context.tr('تم نسخ الكود ${n.promoCode}', 'Copied ${n.promoCode}'),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
