import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import '../theme/tariqak_colors.dart';

class _PressScale extends StatefulWidget {
  const _PressScale({required this.child, required this.enabled});
  final Widget child;
  final bool enabled;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => widget.enabled ? setState(() => _down = true) : null,
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? 0.98 : 1,
        duration: const Duration(milliseconds: 90),
        child: widget.child,
      ),
    );
  }
}

class TariqakPrimaryButton extends StatelessWidget {
  const TariqakPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.background,
    this.foreground,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = foreground ?? c.ctaFg;
    return _PressScale(
      enabled: onPressed != null && !loading,
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: background ?? c.ctaBg,
            foregroundColor: fg,
            disabledBackgroundColor: (background ?? c.ctaBg).withValues(alpha: 0.5),
            disabledForegroundColor: fg.withValues(alpha: 0.8),
          ),
          child: loading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                    Flexible(
                      child: Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd(fg)
                              .copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// SOS emergency CTA with optional pulsing beacon (Level-4 elevation).
class TariqakSosButton extends StatefulWidget {
  const TariqakSosButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.pulse = false,
    this.icon = Icons.emergency,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool pulse;
  final IconData icon;

  @override
  State<TariqakSosButton> createState() => _TariqakSosButtonState();
}

class _TariqakSosButtonState extends State<TariqakSosButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant TariqakSosButton old) {
    super.didUpdateWidget(old);
    if (widget.pulse && !_ctrl.isAnimating) _ctrl.repeat(reverse: true);
    if (!widget.pulse && _ctrl.isAnimating) _ctrl.stop();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final glow = widget.pulse ? 4 + 6 * _ctrl.value : 0.0;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            boxShadow: [
              if (widget.pulse)
                BoxShadow(
                  color: c.sosRed.withValues(alpha: 0.22),
                  blurRadius: 12,
                  spreadRadius: glow,
                ),
            ],
          ),
          child: child,
        );
      },
      child: TariqakPrimaryButton(
        label: widget.label,
        icon: widget.icon,
        onPressed: widget.onPressed,
        background: c.sosRed,
        foreground: Colors.white,
      ),
    );
  }
}

class TariqakSecondaryButton extends StatelessWidget {
  const TariqakSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 48,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = color ?? c.electricBlue;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          backgroundColor: c.scaffoldBg,
          side: BorderSide(color: c.border),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 6)],
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMd(fg)),
            ),
          ],
        ),
      ),
    );
  }
}

class TariqakGhostButton extends StatelessWidget {
  const TariqakGhostButton({super.key, required this.label, required this.onPressed, this.color});
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: color ?? c.electricBlue,
      ),
      child: Text(label, style: AppTypography.labelMd(color ?? c.electricBlue)),
    );
  }
}
