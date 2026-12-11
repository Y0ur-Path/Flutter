import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../cubit/provider_cubit.dart';

class ProviderReviewsScreen extends StatelessWidget {
  const ProviderReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reviews = context.watch<ProviderCubit>().state.reviews;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('تقييمات العملاء', 'Customer Reviews'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(18), border: Border.all(color: c.border)),
              child: Row(
                children: [
                  Text('4.9', style: AppTypography.numeric(c.electricBlue, size: 36, w: FontWeight.w800)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: List.generate(5, (_) => Icon(Icons.star_rounded, color: c.warningAmber, size: 20))),
                        const SizedBox(height: 4),
                        Text(context.tr('تقييم ممتاز • 214 عميل في الشروق', 'Top Rated • 214 Sherouk Reviews'), style: AppTypography.labelMd(c.textPrimary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...reviews.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(r.customerName, style: AppTypography.labelMd(c.textPrimary)),
                          const Spacer(),
                          Text('${'★' * r.stars} • ${r.dateAr}', style: AppTypography.captionSm(c.warningAmber)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(r.commentAr, style: AppTypography.bodyMd(c.textSecondary)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
