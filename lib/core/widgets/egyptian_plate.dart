import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// Egyptian private license plate: Arabic letters on the right, digits on the left.
class EgyptianPlate extends StatelessWidget {
  const EgyptianPlate({super.key, required this.letters, required this.numbers, this.scale = 1});

  final String letters;
  final String numbers;
  final double scale;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF1E5AA8);
    final ink = const Color(0xFF0B1F3A);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF8A94A3)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112 * scale,
              color: blue,
              padding: EdgeInsets.symmetric(vertical: 1.5 * scale),
              alignment: Alignment.center,
              child: Text('مصر | EGYPT',
                  style: AppTypography.captionSm(Colors.white).copyWith(fontSize: 9 * scale, height: 1.2)),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 2 * scale),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    letters.split('').where((e) => e.trim().isNotEmpty).join(' '),
                    style: AppTypography.labelMd(ink).copyWith(fontSize: 15 * scale, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 10 * scale),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(numbers,
                        style: AppTypography.numeric(ink, size: 15 * scale, w: FontWeight.w800)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
