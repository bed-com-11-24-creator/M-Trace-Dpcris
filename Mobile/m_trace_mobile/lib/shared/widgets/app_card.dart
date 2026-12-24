import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.borderColor,
    this.backgroundColor,
    this.borderWidth = 1,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppSpacing.radiusLg);
    final shape = RoundedRectangleBorder(
      borderRadius: borderRadius,
      side: BorderSide(
        color: borderColor ?? AppColors.border,
        width: borderWidth,
      ),
    );

    return Material(
      color: backgroundColor ?? AppColors.white,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(
              padding: padding,
              child: child,
            )
          : InkWell(
              onTap: onTap,
              splashColor: AppColors.primaryRed.withValues(alpha: 0.08),
              highlightColor: AppColors.primaryRed.withValues(alpha: 0.04),
              child: Padding(
                padding: padding,
                child: child,
              ),
            ),
    );
  }
}
