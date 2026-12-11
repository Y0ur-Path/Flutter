import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../cubit/provider_cubit.dart';

class ProviderJobsScreen extends StatelessWidget {
  const ProviderJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final jobs = context.watch<ProviderCubit>().state.jobs;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('سجل العمليات والأرباح', 'Operations & Jobs'))),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          itemCount: jobs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final j = jobs[i];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
              child: Row(
                children: [
                  Icon(j.completed ? Icons.task_alt : Icons.local_shipping, color: j.completed ? c.successGreen : c.electricBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(j.titleAr, style: AppTypography.labelMd(c.textPrimary)),
                        Text('${j.customerName} • ${j.districtAr}', style: AppTypography.captionSm(c.textSecondary)),
                        Text(j.statusAr, style: AppTypography.captionSm(j.completed ? c.successGreen : c.electricBlue)),
                      ],
                    ),
                  ),
                  Text('${j.amount} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.textPrimary, size: 16, w: FontWeight.w700)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
