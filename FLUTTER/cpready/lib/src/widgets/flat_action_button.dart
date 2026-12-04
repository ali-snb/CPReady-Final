/// Shared primary action button with gradient styling.

import 'package:flutter/material.dart';

import '../config/config.dart';

class FlatActionButton extends StatelessWidget {
  const FlatActionButton({
    super.key,
    required this.label,
    this.onPressed,
    this.textWeight = AppTypography.headingWeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final FontWeight textWeight;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: AppSizes.homeButtonHeight,
      ),
      decoration: BoxDecoration(
        gradient: enabled
            ? AppGradients.brandVertical
            : null,
        color: enabled
            ? null
            : AppColors.flowActionBackground,
        borderRadius: BorderRadius.circular(
          AppSizes.homeButtonRadius,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(
            AppSizes.homeButtonRadius,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.homeButtonLabelInsetH,
              vertical: AppSpacing.flowActionLabelInsetV,
            ),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.style(
                  size: AppTypography.homeCardTitleSize,
                  weight: textWeight,
                  color: enabled
                      ? AppColors.homeWelcomeText
                      : AppColors.flowActionDisabledText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}