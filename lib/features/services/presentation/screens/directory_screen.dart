import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/constants/sherouk.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../domain/service_models.dart';
import '../cubit/services_cubit.dart';

class DirectoryScreen extends StatelessWidget {
  const DirectoryScreen({super.key});

  String _catLabel(BuildContext context, DirectoryCategory cat) => switch (cat) {
        DirectoryCategory.all => context.tr('الكل', 'All'),
        DirectoryCategory.police => context.tr('طوارئ وشرطة', 'Police'),
        DirectoryCategory.hospital => context.tr('مستشفيات', 'Hospitals'),
        DirectoryCategory.fuel => context.tr('محطات وقود', 'Fuel & EV'),
        DirectoryCategory.cafe => context.tr('استراحات', 'Lounges'),
        DirectoryCategory.workshops => context.tr('مراكز صيانة', 'Workshops'),
        DirectoryCategory.carWash => context.tr('مغاسل', 'Car Wash'),
        DirectoryCategory.winches => context.tr('أوناش إنقاذ', 'Winches'),
      };

  IconData _catIcon(DirectoryCategory cat) => switch (cat) {
        DirectoryCategory.police => Icons.local_police,
        DirectoryCategory.hospital => Icons.local_hospital,
        DirectoryCategory.fuel => Icons.local_gas_station,
        DirectoryCategory.cafe => Icons.local_cafe,
        DirectoryCategory.workshops => Icons.car_repair,
        DirectoryCategory.carWash => Icons.local_car_wash,
        DirectoryCategory.winches => Icons.rv_hookup,
        DirectoryCategory.all => Icons.explore,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<DirectoryCubit>().state;
    final places = state.filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('دليل الشروق والمراكز', 'El Sherouk Directory')),
        actions: [
          IconButton(
            tooltip: context.tr('تبديل الخريطة', 'Toggle Map'),
            onPressed: () => context.read<DirectoryCubit>().toggleMap(),
            icon: Icon(state.showMap ? Icons.map : Icons.map_outlined, color: c.electricBlue),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.explore, color: c.electricBlue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('النطاق الجغرافي النشط', 'Active Coverage Zone'), style: AppTypography.captionSm(c.textSecondary)),
                        Text(context.tr('مدينة الشروق وضواحيها (طريق السويس والإسماعيلية)', 'El Sherouk City, Suez & Ismailia Rd'), style: AppTypography.labelMd(c.textPrimary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => context.read<DirectoryCubit>().updateSearch(v),
              decoration: InputDecoration(
                hintText: context.tr('ابحث عن مركز، مستشفى، بنزينة، مرور...', 'Search center, hospital, fuel...'),
                prefixIcon: Icon(Icons.search, color: c.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: DirectoryCategory.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = DirectoryCategory.values[i];
                  final active = cat == state.selectedCategory;
                  return ChoiceChip(
                    label: Text(_catLabel(context, cat), style: AppTypography.captionSm(active ? Colors.white : c.textPrimary)),
                    selected: active,
                    selectedColor: c.electricBlue,
                    backgroundColor: c.cardBg,
                    side: BorderSide(color: active ? c.electricBlue : c.border),
                    onSelected: (_) => context.read<DirectoryCubit>().selectCategory(cat),
                  );
                },
              ),
            ),
            if (state.showMap) ...[
              const SizedBox(height: 14),
              SheroukMap(
                center: places.isNotEmpty ? places.first.position : Sherouk.center,
                zoom: 13.4,
                height: 210,
                markers: [
                  for (final p in places)
                    Marker(
                      point: p.position,
                      width: 38,
                      height: 38,
                      child: Container(
                        decoration: BoxDecoration(
                          color: p.category == DirectoryCategory.police || p.category == DirectoryCategory.hospital
                              ? c.sosRed
                              : c.electricBlue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(_catIcon(p.category), color: Colors.white, size: 18),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              context.tr('المرافق القريبة (${places.length})', 'Nearby Facilities (${places.length})'),
              style: AppTypography.titleSm(c.textPrimary),
            ),
            const SizedBox(height: 10),
            ...places.map(
              (p) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: c.electricBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(_catIcon(p.category), color: c.electricBlue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.tr(p.nameAr, p.nameEn), style: AppTypography.labelMd(c.textPrimary)),
                              Text(p.addressAr, style: AppTypography.captionSm(c.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            p.isOpen24 ? context.tr('مفتوح 24 ساعة', 'Open 24/7') : context.tr('مفتوح الآن', 'Open Now'),
                            style: AppTypography.captionSm(c.successGreen),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(8)),
                          child: Text('${p.distanceKm} ${context.tr('كم', 'km')}', style: AppTypography.captionSm(c.electricBlue)),
                        ),
                        ...p.badgesAr.map((b) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: c.scaffoldBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.border)),
                              child: Text(b, style: AppTypography.captionSm(c.textSecondary)),
                            )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Launchers.call(context, p.phone),
                            icon: const Icon(Icons.call, size: 17),
                            label: Text(context.tr('اتصال (${p.phone})', 'Call')),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Launchers.directions(context, p.position.latitude, p.position.longitude),
                            icon: const Icon(Icons.directions, size: 17),
                            label: Text(context.tr('على الخريطة', 'Directions')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
