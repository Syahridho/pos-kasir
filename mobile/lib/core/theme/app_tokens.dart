import 'package:material_ui/material_ui.dart';

/// Skala spasi kelipatan 4 dp sesuai design system web.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Radius sudut sesuai token web (`8 / 12 / 16 / 20`).
class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;
}

/// Breakpoint responsif (HP, tablet portrait, tablet landscape/iPad).
class AppBreakpoints {
  const AppBreakpoints._();

  static const double compactMax = 600;
  static const double mediumMax = 900;

  static bool isCompact(double width) => width < compactMax;
  static bool isMedium(double width) =>
      width >= compactMax && width < mediumMax;
  static bool isExpanded(double width) => width >= mediumMax;
}

/// Token warna kustom yang menyalin `web/src/styles/tokens.css`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.foreground,
    required this.surface,
    required this.surfaceMuted,
    required this.primary,
    required this.primaryHover,
    required this.primaryActive,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.border,
    required this.inputBorder,
    required this.success,
    required this.successForeground,
    required this.successSoft,
    required this.successSoftForeground,
    required this.warning,
    required this.warningForeground,
    required this.warningSoft,
    required this.warningSoftForeground,
    required this.danger,
    required this.dangerForeground,
    required this.dangerSoft,
    required this.dangerSoftForeground,
    required this.info,
    required this.infoForeground,
    required this.infoSoft,
    required this.infoSoftForeground,
  });

  final Color background;
  final Color foreground;
  final Color surface;
  final Color surfaceMuted;
  final Color primary;
  final Color primaryHover;
  final Color primaryActive;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color border;
  final Color inputBorder;
  final Color success;
  final Color successForeground;
  final Color successSoft;
  final Color successSoftForeground;
  final Color warning;
  final Color warningForeground;
  final Color warningSoft;
  final Color warningSoftForeground;
  final Color danger;
  final Color dangerForeground;
  final Color dangerSoft;
  final Color dangerSoftForeground;
  final Color info;
  final Color infoForeground;
  final Color infoSoft;
  final Color infoSoftForeground;

  static const AppColors light = AppColors(
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF111318),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF5F6F8),
    primary: Color(0xFF15803D),
    primaryHover: Color(0xFF166534),
    primaryActive: Color(0xFF14532D),
    primaryForeground: Color(0xFFFFFFFF),
    secondary: Color(0xFFF3F4F6),
    secondaryForeground: Color(0xFF111318),
    mutedForeground: Color(0xFF5C6370),
    accent: Color(0xFFF0FDF4),
    accentForeground: Color(0xFF166534),
    border: Color(0xFFD8DCE3),
    inputBorder: Color(0xFFCFD5DF),
    success: Color(0xFF15803D),
    successForeground: Color(0xFFFFFFFF),
    successSoft: Color(0xFFDCFCE7),
    successSoftForeground: Color(0xFF166534),
    warning: Color(0xFFB45309),
    warningForeground: Color(0xFFFFFFFF),
    warningSoft: Color(0xFFFEF3C7),
    warningSoftForeground: Color(0xFF92400E),
    danger: Color(0xFFDC2626),
    dangerForeground: Color(0xFFFFFFFF),
    dangerSoft: Color(0xFFFEE2E2),
    dangerSoftForeground: Color(0xFF991B1B),
    info: Color(0xFF0369A1),
    infoForeground: Color(0xFFFFFFFF),
    infoSoft: Color(0xFFE0F2FE),
    infoSoftForeground: Color(0xFF075985),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF0B0B0C),
    foreground: Color(0xFFF4F5F7),
    surface: Color(0xFF141518),
    surfaceMuted: Color(0xFF1C1E22),
    primary: Color(0xFF22C55E),
    primaryHover: Color(0xFF4ADE80),
    primaryActive: Color(0xFF16A34A),
    primaryForeground: Color(0xFF052E16),
    secondary: Color(0xFF1E2025),
    secondaryForeground: Color(0xFFF4F5F7),
    mutedForeground: Color(0xFF9CA3AF),
    accent: Color(0xFF14261C),
    accentForeground: Color(0xFF86EFAC),
    border: Color(0xFF2C3038),
    inputBorder: Color(0xFF343944),
    success: Color(0xFF22C55E),
    successForeground: Color(0xFF052E16),
    successSoft: Color(0x2922C55E),
    successSoftForeground: Color(0xFF86EFAC),
    warning: Color(0xFFF59E0B),
    warningForeground: Color(0xFF1F1300),
    warningSoft: Color(0x29F59E0B),
    warningSoftForeground: Color(0xFFFCD34D),
    danger: Color(0xFFEF4444),
    dangerForeground: Color(0xFFFFFFFF),
    dangerSoft: Color(0x29EF4444),
    dangerSoftForeground: Color(0xFFFCA5A5),
    info: Color(0xFF38BDF8),
    infoForeground: Color(0xFF082F49),
    infoSoft: Color(0x2938BDF8),
    infoSoftForeground: Color(0xFF7DD3FC),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? foreground,
    Color? surface,
    Color? surfaceMuted,
    Color? primary,
    Color? primaryHover,
    Color? primaryActive,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? border,
    Color? inputBorder,
    Color? success,
    Color? successForeground,
    Color? successSoft,
    Color? successSoftForeground,
    Color? warning,
    Color? warningForeground,
    Color? warningSoft,
    Color? warningSoftForeground,
    Color? danger,
    Color? dangerForeground,
    Color? dangerSoft,
    Color? dangerSoftForeground,
    Color? info,
    Color? infoForeground,
    Color? infoSoft,
    Color? infoSoftForeground,
  }) {
    return AppColors(
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryActive: primaryActive ?? this.primaryActive,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      border: border ?? this.border,
      inputBorder: inputBorder ?? this.inputBorder,
      success: success ?? this.success,
      successForeground: successForeground ?? this.successForeground,
      successSoft: successSoft ?? this.successSoft,
      successSoftForeground:
          successSoftForeground ?? this.successSoftForeground,
      warning: warning ?? this.warning,
      warningForeground: warningForeground ?? this.warningForeground,
      warningSoft: warningSoft ?? this.warningSoft,
      warningSoftForeground:
          warningSoftForeground ?? this.warningSoftForeground,
      danger: danger ?? this.danger,
      dangerForeground: dangerForeground ?? this.dangerForeground,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      dangerSoftForeground: dangerSoftForeground ?? this.dangerSoftForeground,
      info: info ?? this.info,
      infoForeground: infoForeground ?? this.infoForeground,
      infoSoft: infoSoft ?? this.infoSoft,
      infoSoftForeground: infoSoftForeground ?? this.infoSoftForeground,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primaryActive: Color.lerp(primaryActive, other.primaryActive, t)!,
      primaryForeground:
          Color.lerp(primaryForeground, other.primaryForeground, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryForeground:
          Color.lerp(secondaryForeground, other.secondaryForeground, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground:
          Color.lerp(accentForeground, other.accentForeground, t)!,
      border: Color.lerp(border, other.border, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      success: Color.lerp(success, other.success, t)!,
      successForeground:
          Color.lerp(successForeground, other.successForeground, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      successSoftForeground:
          Color.lerp(successSoftForeground, other.successSoftForeground, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningForeground:
          Color.lerp(warningForeground, other.warningForeground, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      warningSoftForeground:
          Color.lerp(warningSoftForeground, other.warningSoftForeground, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerForeground:
          Color.lerp(dangerForeground, other.dangerForeground, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      dangerSoftForeground:
          Color.lerp(dangerSoftForeground, other.dangerSoftForeground, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoForeground: Color.lerp(infoForeground, other.infoForeground, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      infoSoftForeground:
          Color.lerp(infoSoftForeground, other.infoSoftForeground, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
