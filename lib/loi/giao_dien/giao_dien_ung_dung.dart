import 'package:flutter/material.dart';

/// Bảng màu sáng Sky Blue hiện đại (Light Mode Sky Blue Theme) - DriveVN.
class MauSacUngDung {
  MauSacUngDung._();

  // Canvas nền sáng sạch, tách biệt nhẹ với thẻ trắng
  static const Color background = Color(0xFFF4F7FA);

  // Bề mặt thẻ / Card / Bottom Sheet
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF8FAFC);
  static const Color border = Color(0xFFE5EDF5);
  static const Color borderStrong = Color(0xFFCBD8E6);

  // Nền nhấn Sky Blue dịu mắt (Hero Card / Banner / Active pill)
  static const Color heroStart = Color(0xFFE0F2FE);
  static const Color heroEnd = Color(0xFFF0F9FF);
  static const Color heroBorder = Color(0xFFBAE6FD);
  static const Color reminderBg = Color(0xFFF0F9FF);
  static const Color reminderBorder = Color(0xFFBAE6FD);

  // Chữ tương phản cao dễ đọc ngoài trời
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);

  // Màu nhấn chính (Sky Blue)
  static const Color primary = Color(0xFF0284C7);
  static const Color primaryBright = Color(0xFF0EA5E9);
  static const Color primaryLight = Color(0xFFE0F2FE);
  static const Color primaryDark = Color(0xFF0369A1);

  // Trạng thái ngữ nghĩa
  static const Color success = Color(0xFF059669);
  static const Color successBg = Color(0xFFECFDF5);
  static const Color successBorder = Color(0xFFA7F3D0);

  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color warningBorder = Color(0xFFFDE68A);

  static const Color error = Color(0xFFE11D48);
  static const Color errorBg = Color(0xFFFFF1F2);
  static const Color errorBorder = Color(0xFFFECDD3);

  static const Color starAmber = Color(0xFFF59E0B);

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 12,
      offset: Offset(0, 3),
    ),
  ];

  static const LinearGradient skyButtonGradient = LinearGradient(
    colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class GiaoDienUngDung {
  GiaoDienUngDung._();

  /// Style chữ số thẳng hàng (`tabularFigures`) cho giá tiền, ngày, ODO, đếm số.
  static const TextStyle tabularNumber = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: MauSacUngDung.primary,
      onPrimary: Colors.white,
      primaryContainer: MauSacUngDung.primaryLight,
      onPrimaryContainer: MauSacUngDung.primaryDark,
      secondary: MauSacUngDung.primaryBright,
      onSecondary: Colors.white,
      surface: MauSacUngDung.surface,
      onSurface: MauSacUngDung.textPrimary,
      error: MauSacUngDung.error,
      onError: Colors.white,
      outline: MauSacUngDung.borderStrong,
      outlineVariant: MauSacUngDung.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: MauSacUngDung.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: MauSacUngDung.surface,
        foregroundColor: MauSacUngDung.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: MauSacUngDung.textPrimary,
          fontSize: 17.5,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
        shape: Border(
          bottom: BorderSide(color: MauSacUngDung.border, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: MauSacUngDung.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: MauSacUngDung.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: MauSacUngDung.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MauSacUngDung.surfaceSoft,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        labelStyle: const TextStyle(color: MauSacUngDung.textSecondary, fontSize: 13.5),
        hintStyle: const TextStyle(color: MauSacUngDung.textMuted, fontSize: 13.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MauSacUngDung.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MauSacUngDung.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MauSacUngDung.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MauSacUngDung.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: MauSacUngDung.error, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MauSacUngDung.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: MauSacUngDung.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: MauSacUngDung.surface,
          foregroundColor: MauSacUngDung.textPrimary,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: const BorderSide(color: MauSacUngDung.borderStrong, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: MauSacUngDung.primary,
          minimumSize: const Size(44, 44),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: MauSacUngDung.surface,
        selectedColor: MauSacUngDung.primaryLight,
        side: const BorderSide(color: MauSacUngDung.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: MauSacUngDung.textPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? MauSacUngDung.primary
              : MauSacUngDung.borderStrong,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: MauSacUngDung.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: MauSacUngDung.primaryLight,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: MauSacUngDung.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            );
          }
          return const TextStyle(
            color: MauSacUngDung.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: MauSacUngDung.primary, size: 23);
          }
          return const IconThemeData(color: MauSacUngDung.textMuted, size: 23);
        }),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: MauSacUngDung.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MauSacUngDung.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: MauSacUngDung.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
