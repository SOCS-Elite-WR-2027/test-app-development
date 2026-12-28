import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Reusable RemindMeThere emblem combining a location pin and notification bell.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 96,
    this.inverted = true,
  });

  final double size;

  /// When true, renders a crisp white card with gradient icon (ideal on dark/gradient backgrounds).
  /// When false, renders a blue→purple gradient card with white icon (ideal on light surfaces).
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final badgeSize = size * 0.36;

    return SizedBox(
      width: size + badgeSize * 0.25,
      height: size + badgeSize * 0.2,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: inverted ? Colors.white : null,
              gradient: inverted ? null : AppColors.brandGradient,
              borderRadius: BorderRadius.circular(size * 0.28),
              boxShadow: [
                BoxShadow(
                  color: (inverted
                          ? const Color(0xFF0F172A)
                          : AppColors.primaryBlue)
                      .withValues(alpha: inverted ? 0.22 : 0.3),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ShaderMask(
              shaderCallback: (bounds) => (inverted
                      ? AppColors.brandGradient
                      : const LinearGradient(
                          colors: [Colors.white, Colors.white],
                        ))
                  .createShader(bounds),
              child: Icon(
                Icons.location_on_rounded,
                size: size * 0.56,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: inverted ? AppColors.secondaryPurple : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: inverted ? Colors.white : AppColors.secondaryPurple,
                  width: 2.5,
                ),
                boxShadow: AppShadows.card(
                  inverted ? Brightness.dark : Brightness.light,
                ),
              ),
              child: Icon(
                Icons.notifications_active_rounded,
                size: badgeSize * 0.52,
                color: inverted ? Colors.white : AppColors.secondaryPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
