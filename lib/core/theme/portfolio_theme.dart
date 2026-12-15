import 'package:material_ui/material_ui.dart';
import 'portfolio_colors.dart';
import 'portfolio_tokens.dart';
import 'portfolio_typography.dart';

/// App-level `ThemeData` builders mirroring `app/globals.css` (dark default,
/// full light parity, single `PortfolioTokens.radius` knob).
abstract final class PortfolioTheme {
  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    colors: PortfolioColors.dark,
  );

  static ThemeData light() => _build(
    brightness: Brightness.light,
    colors: PortfolioColors.light,
  );

  static ThemeData _build({
    required Brightness brightness,
    required PortfolioColors colors,
  }) {
    final shape = const RoundedRectangleBorder(
      borderRadius: PortfolioTokens.borderRadius,
    );
    final outlineSide = BorderSide(color: colors.border);
    final textTheme = PortfolioTypography.buildTextTheme(colors);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.primaryForeground,
      secondary: colors.secondary,
      onSecondary: colors.secondaryForeground,
      error: colors.destructive,
      onError: colors.foreground,
      surface: colors.background,
      onSurface: colors.foreground,
      surfaceContainerHighest: colors.muted,
      onSurfaceVariant: colors.mutedForeground,
      outline: colors.border,
      outlineVariant: colors.input,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      fontFamily: PortfolioTypography.sansFamily,
      fontFamilyFallback: PortfolioTypography.sansFallback,
      textTheme: textTheme,
      extensions: [colors],
      dividerColor: colors.border,
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: PortfolioTokens.borderWidth,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: PortfolioTokens.borderRadius,
          side: outlineSide,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: PortfolioTokens.borderRadius,
          side: outlineSide,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.primaryForeground,
          shape: shape,
          elevation: 0,
          textStyle: textTheme.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.primaryForeground,
          shape: shape,
          elevation: 0,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.foreground,
          side: outlineSide,
          shape: shape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.foreground,
          shape: shape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.foreground,
          shape: shape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: brightness == Brightness.dark,
        fillColor: brightness == Brightness.dark
            ? colors.input.withValues(alpha: 0.30)
            : Colors.transparent,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.mutedForeground),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PortfolioTokens.space3,
          vertical: PortfolioTokens.space2,
        ),
        border: OutlineInputBorder(
          borderRadius: PortfolioTokens.borderRadius,
          borderSide: BorderSide(color: colors.input),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: PortfolioTokens.borderRadius,
          borderSide: BorderSide(color: colors.input),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: PortfolioTokens.borderRadius,
          borderSide: BorderSide(color: colors.ring, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: PortfolioTokens.borderRadius,
          borderSide: BorderSide(color: colors.destructive),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: PortfolioTokens.borderRadius,
          borderSide: BorderSide(color: colors.destructive, width: 1.5),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.popover,
          borderRadius: PortfolioTokens.borderRadius,
          border: Border.all(color: colors.border),
        ),
        textStyle: PortfolioTypography.mono(
          color: colors.popoverForeground,
          fontSize: 12,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.popover,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.popoverForeground,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: PortfolioTokens.borderRadius,
          side: outlineSide,
        ),
      ),
    );
  }
}
