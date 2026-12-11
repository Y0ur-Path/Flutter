import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

Future<void> showSavedAddressesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _SavedAddressesBody(),
  );
}

class _SavedAddressesBody extends StatefulWidget {
  const _SavedAddressesBody();

  @override
  State<_SavedAddressesBody> createState() => _SavedAddressesBodyState();
}

class _SavedAddressesBodyState extends State<_SavedAddressesBody> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final addresses = context.watch<AuthCubit>().state.user?.savedAddresses ?? const [];
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 6, 20, bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.tr('العناوين المفضلة بالشروق', 'Saved Sherouk Addresses'), style: AppTypography.headlineMd(c.textPrimary)),
          const SizedBox(height: 12),
          ...addresses.map((a) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
                child: Row(
                  children: [
                    Icon(Icons.bookmark, color: c.electricBlue, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(a, style: AppTypography.bodyMd(c.textPrimary))),
                  ],
                ),
              )),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            decoration: InputDecoration(hintText: context.tr('أضف عنواناً جديداً في الشروق...', 'Add new address in Sherouk...')),
          ),
          const SizedBox(height: 12),
          TariqakPrimaryButton(
            label: context.tr('إضافة العنوان', 'Add Address'),
            icon: Icons.add,
            onPressed: () {
              context.read<AuthCubit>().addSavedAddress(_ctrl.text);
              _ctrl.clear();
            },
          ),
        ],
      ),
    );
  }
}
