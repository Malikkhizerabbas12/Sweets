part of '../app/earth_sweets_app.dart';

int productColumns(double width) {
  if (width >= 1080) return 5;
  if (width >= 760) return 3;
  return 2;
}

final softShadow = [
  BoxShadow(
    color: AppColors.primaryDark.withValues(alpha: 0.08),
    blurRadius: 22,
    offset: const Offset(0, 10),
  ),
];

final strongShadow = [
  BoxShadow(
    color: AppColors.primaryDark.withValues(alpha: 0.16),
    blurRadius: 34,
    offset: const Offset(0, 18),
  ),
];
