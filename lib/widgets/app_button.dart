import 'package:flutter/material.dart';
import '../core/theme.dart';

enum AppButtonVariant { accent, primary, outline }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final double? width;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.width,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Durasi diperlambat menjadi 1.4 detik agar gerakan bernapasnya lebih tenang/subtle
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Skala dibuat sangat tipis (hanya 1% fluktuasi) agar tidak terlihat "alay"
    _scaleAnimation = Tween<double>(begin: 0.99, end: 1.01).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInSine, // Efek gelombang sinus yang jauh lebih smooth
      ),
    );

    _evaluateAnimation();
  }

  @override
  void didUpdateWidget(covariant AppButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _evaluateAnimation();
  }

  void _evaluateAnimation() {
    final bool isInteractive = !widget.isLoading && widget.onPressed != null;
    if (widget.variant == AppButtonVariant.accent && isInteractive) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(widget.label),
            ],
          );

    Widget button;

    switch (widget.variant) {
      case AppButtonVariant.accent:
        final bool isInteractive = !widget.isLoading && widget.onPressed != null;

        button = isInteractive
            ? ScaleTransition(
                scale: _scaleAnimation,
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, childWidget) {
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            // Pendaran shadow yang tipis dan lembut (soft glow)
                            color: AppColors.primaryLight.withValues(
                              alpha: 0.15 + (_pulseController.value * 0.05),
                            ),
                            blurRadius: 10 + (_pulseController.value * 4),
                            offset: Offset(0, 3 + (_pulseController.value * 2)),
                          ),
                        ],
                      ),
                      child: childWidget,
                    );
                  },
                  child: ElevatedButton(
                    onPressed: widget.onPressed,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: AppColors.background,
                      elevation: 0, // Tetap menggunakan soft shadow di atas
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                    child: child,
                  ),
                ),
              )
            : ElevatedButton(
                onPressed: null,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.primaryLight.withValues(alpha: 0.5),
                  foregroundColor: AppColors.background,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: child,
              );
        break;

      case AppButtonVariant.primary:
        button = TextButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: TextButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: child,
        );
        break;

      case AppButtonVariant.outline:
        button = OutlinedButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: child,
        );
        break;
    }

    if (widget.width != null) {
      return SizedBox(width: widget.width, child: button);
    }

    return SizedBox(width: double.infinity, child: button);
  }
}