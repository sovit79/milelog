import 'package:flutter/material.dart';

/// One dark, high-contrast look. The mileage number is the product, so the
/// type scale starts large — the app is used in a car mount at arm's length.
///
/// Color roles are split on purpose (design audit 2026-12-23): mint means
/// "the one action on this screen", amber means "attention", and money is
/// always white. Before this, one emerald covered action, money, status and
/// badges, so nothing stood out.
class AppColors {
  const AppColors._();

  // Three surface steps, far enough apart to read without a border.
  static const ink = Color(0xFF06090D);
  static const surface = Color(0xFF0F161C);
  static const surfaceHigh = Color(0xFF18222B);
  static const line = Color(0xFF233039);

  /// The action color. Use for one primary action per screen and for the live
  /// (recording) signaling dot — nowhere else.
  static const accent = Color(0xFF19C37D);
  static const accentDim = Color(0xFF0E3D2C);

  /// Subscription chrome stays neutral so Pro never competes with the action.
  static const proOutline = Color(0xFF5F7382);

  static const warn = Color(0xFFFFB02E);
  static const danger = Color(0xFFFF6B6B);

  /// Money and headline figures are white, not mint.
  static const money = Color(0xFFF4F8FA);

  static const textPrimary = Color(0xFFF4F8FA);
  /// Raised from #9BB0BF to clear WCAG AA on all three surfaces.
  static const textSecondary = Color(0xFFA9BAC6);
  static const textMuted = Color(0xFF8496A3);
}

/// Five-step type scale. Weight stays inside 600–800; hierarchy comes from
/// size, color and letter spacing instead of stacking w700 on w900.
class AppType {
  const AppType._();

  /// The single big figure on a screen (deduction amount).
  static const display = TextStyle(
    fontSize: 54,
    fontWeight: FontWeight.w800,
    letterSpacing: -2.0,
    height: 1.0,
    color: AppColors.money,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Section and card titles.
  static const title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  /// Default reading size.
  static const body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.45,
    color: AppColors.textPrimary,
  );

  /// Uppercase section label / chip.
  static const label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.3,
    height: 1.2,
    color: AppColors.textSecondary,
  );

  /// Dates, footnotes, helper text.
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: AppColors.textSecondary,
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppColors.accent,
    onPrimary: const Color(0xFF04150E),
    surface: AppColors.surface,
    secondary: AppColors.accent,
    error: AppColors.danger,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.ink,
  );

  // Scale is set per style below instead of via `apply(fontSizeFactor:)`:
  // some Material 3 styles carry a null fontSize and would trip the assert.
  final text = base.textTheme.apply(
    bodyColor: AppColors.textPrimary,
    displayColor: AppColors.textPrimary,
  );

  return base.copyWith(
    textTheme: text.copyWith(
      displaySmall: text.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        height: 1.05,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.1,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
      ),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: text.bodyLarge?.copyWith(height: 1.45),
      bodyMedium: text.bodyMedium?.copyWith(
        height: 1.45,
        color: AppColors.textSecondary,
      ),
      bodySmall: text.bodySmall?.copyWith(
        height: 1.35,
        color: AppColors.textSecondary,
      ),
      labelLarge: text.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(58),
        backgroundColor: AppColors.accent,
        foregroundColor: const Color(0xFF04150E),
        // Derived from labelLarge so the family resolves like every other
        // style (a bare const TextStyle drops the font family).
        textStyle: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          fontSize: 17,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.line),
        minimumSize: const Size.fromHeight(50),
        textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: AppColors.textPrimary,
    ),
    dividerColor: AppColors.line,
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: TextStyle(color: AppColors.textPrimary),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// Small uppercase role label ("2026 BUSINESS DEDUCTION", "RECENT DRIVES").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color = AppColors.textSecondary});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppType.label.copyWith(color: color));
}

/// Neutral chip used for secondary actions and informational badges.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.textSecondary,
    this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: filled ? 0.45 : 0.30),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return chip;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: chip,
    );
  }
}

/// Rounded panel used across onboarding, paywall and the trip list.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor ?? AppColors.line),
      ),
      child: child,
    );
    if (onTap == null) return content;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: content);
  }
}
