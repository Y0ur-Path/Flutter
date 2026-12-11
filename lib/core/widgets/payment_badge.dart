import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import '../theme/tariqak_colors.dart';

enum PayMethod { cash, vodafoneCash, instaPay }

extension PayMethodX on PayMethod {
  String label(BuildContext c) => switch (this) {
        PayMethod.cash => c.tr('كاش', 'Cash'),
        PayMethod.vodafoneCash => c.tr('فودافون كاش', 'Vodafone Cash'),
        PayMethod.instaPay => c.tr('إنستاباي', 'InstaPay'),
      };
  bool get needsReference => this != PayMethod.cash;
}

class PayBadge extends StatelessWidget {
  const PayBadge(this.method, {super.key});
  final PayMethod method;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, icon) = switch (method) {
      PayMethod.cash => (c.cashBg, c.successGreen, Icons.payments_outlined),
      PayMethod.vodafoneCash => (c.vodafoneBg, c.vodafoneRed, Icons.phone_android),
      PayMethod.instaPay => (c.surfaceElevated, c.electricBlue, Icons.account_balance_wallet_outlined),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(method.label(context), style: AppTypography.captionSm(fg).copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
