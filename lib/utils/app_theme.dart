// ثيم التطبيق - تصميم عصري وجميل
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/constants.dart';

class AppTheme {
  // الألوان الأساسية
  static const Color primaryColor = Color(AppConstants.primaryColorValue);
  static const Color secondaryColor = Color(AppConstants.secondaryColorValue);
  static const Color accentColor = Color(AppConstants.accentColorValue);
  static const Color warningColor = Color(AppConstants.warningColorValue);
  static const Color errorColor = Color(AppConstants.errorColorValue);
  static const Color backgroundColor = Color(AppConstants.backgroundColorValue);
  static const Color surfaceColor = Color(AppConstants.surfaceColorValue);
  static const Color textPrimary = Color(AppConstants.textPrimaryValue);
  static const Color textSecondary = Color(AppConstants.textSecondaryValue);
  static const Color textOnPrimary = Colors.white;
  static const Color dividerColor = Color(0xFFE2E8F0);
  static const Color cardShadowColor = Color(0x1A000000);
  
  // تدرجات لونية جميلة
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient errorGradient = LinearGradient(
    colors: [Color(0xFFDC2626), Color(0xFFEF4444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFFAFBFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // الثيم الفاتح
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: accentColor,
        error: errorColor,
        surface: surfaceColor,
        background: backgroundColor,
        onPrimary: textOnPrimary,
        onSecondary: textOnPrimary,
        onSurface: textPrimary,
        onBackground: textPrimary,
        onError: textOnPrimary,
      ),
      scaffoldBackgroundColor: backgroundColor,
      fontFamily: 'Tajawal',
      textTheme: _buildTextTheme(Brightness.light),
      appBarTheme: _buildAppBarTheme(Brightness.light),
      cardTheme: _buildCardTheme(Brightness.light),
      elevatedButtonTheme: _buildElevatedButtonTheme(),
      filledButtonTheme: _buildFilledButtonTheme(),
      outlinedButtonTheme: _buildOutlinedButtonTheme(),
      textButtonTheme: _buildTextButtonTheme(),
      inputDecorationTheme: _buildInputDecorationTheme(Brightness.light),
      bottomNavigationBarTheme: _buildBottomNavigationBarTheme(Brightness.light),
      navigationBarTheme: _buildNavigationBarTheme(Brightness.light),
      floatingActionButtonTheme: _buildFloatingActionButtonTheme(),
      chipTheme: _buildChipTheme(Brightness.light),
      dialogTheme: _buildDialogTheme(Brightness.light),
      bottomSheetTheme: _buildBottomSheetTheme(Brightness.light),
      dividerTheme: _buildDividerTheme(),
      listTileTheme: _buildListTileTheme(Brightness.light),
      iconTheme: _buildIconTheme(Brightness.light),
      progressIndicatorTheme: _buildProgressIndicatorTheme(),
      sliderTheme: _buildSliderTheme(Brightness.light),
      tabBarTheme: _buildTabBarTheme(Brightness.light),
      tooltipTheme: _buildTooltipTheme(Brightness.light),
      snackBarTheme: _buildSnackBarTheme(Brightness.light),
      pageTransitionsTheme: _buildPageTransitionsTheme(),
    );
  }

  // الثيم الداكن
  static ThemeData get darkTheme {
    const Color darkBackground = Color(0xFF0F172A);
    const Color darkSurface = Color(0xFF1E293B);
    const Color darkCardBackground = Color(0xFF1E293B);
    const Color darkTextPrimary = Color(0xFFF1F5F9);
    const Color darkTextSecondary = Color(0xFF94A3B8);
    const Color darkDivider = Color(0xFF334155);
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        primary: secondaryColor,
        secondary: Color(0xFF60A5FA),
        tertiary: Color(0xFF34D399),
        error: Color(0xFFF87171),
        surface: darkSurface,
        background: darkBackground,
        onPrimary: darkBackground,
        onSecondary: darkBackground,
        onSurface: darkTextPrimary,
        onBackground: darkTextPrimary,
        onError: darkBackground,
      ),
      scaffoldBackgroundColor: darkBackground,
      fontFamily: 'Tajawal',
      textTheme: _buildTextTheme(Brightness.dark),
      appBarTheme: _buildAppBarTheme(Brightness.dark),
      cardTheme: _buildCardTheme(Brightness.dark),
      elevatedButtonTheme: _buildElevatedButtonTheme(),
      filledButtonTheme: _buildFilledButtonTheme(),
      outlinedButtonTheme: _buildOutlinedButtonTheme(),
      textButtonTheme: _buildTextButtonTheme(),
      inputDecorationTheme: _buildInputDecorationTheme(Brightness.dark),
      bottomNavigationBarTheme: _buildBottomNavigationBarTheme(Brightness.dark),
      navigationBarTheme: _buildNavigationBarTheme(Brightness.dark),
      floatingActionButtonTheme: _buildFloatingActionButtonTheme(),
      chipTheme: _buildChipTheme(Brightness.dark),
      dialogTheme: _buildDialogTheme(Brightness.dark),
      bottomSheetTheme: _buildBottomSheetTheme(Brightness.dark),
      dividerTheme: _buildDividerTheme(),
      listTileTheme: _buildListTileTheme(Brightness.dark),
      iconTheme: _buildIconTheme(Brightness.dark),
      progressIndicatorTheme: _buildProgressIndicatorTheme(),
      sliderTheme: _buildSliderTheme(Brightness.dark),
      tabBarTheme: _buildTabBarTheme(Brightness.dark),
      tooltipTheme: _buildTooltipTheme(Brightness.dark),
      snackBarTheme: _buildSnackBarTheme(Brightness.dark),
      pageTransitionsTheme: _buildPageTransitionsTheme(),
    );
  }

  // بناء نص الثيم
  static TextTheme _buildTextTheme(Brightness brightness) {
    final Color primaryText = brightness == Brightness.light ? textPrimary : const Color(0xFFF1F5F9);
    final Color secondaryText = brightness == Brightness.light ? textSecondary : const Color(0xFF94A3B8);
    
    return TextTheme(
      displayLarge: GoogleFonts.cairo(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: primaryText,
        height: 1.2,
        letterSpacing: -0.5,
      ),
      displayMedium: GoogleFonts.cairo(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: primaryText,
        height: 1.3,
      ),
      displaySmall: GoogleFonts.cairo(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: primaryText,
        height: 1.3,
      ),
      headlineLarge: GoogleFonts.cairo(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: primaryText,
        height: 1.3,
      ),
      headlineMedium: GoogleFonts.cairo(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: primaryText,
        height: 1.4,
      ),
      headlineSmall: GoogleFonts.cairo(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: primaryText,
        height: 1.4,
      ),
      titleLarge: GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryText,
        height: 1.5,
      ),
      titleMedium: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryText,
        height: 1.5,
      ),
      titleSmall: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: secondaryText,
        height: 1.5,
      ),
      bodyLarge: GoogleFonts.tajawal(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: primaryText,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.tajawal(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: primaryText,
        height: 1.6,
      ),
      bodySmall: GoogleFonts.tajawal(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: secondaryText,
        height: 1.5,
      ),
      labelLarge: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryText,
        height: 1.5,
      ),
      labelMedium: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryText,
        height: 1.5,
      ),
      labelSmall: GoogleFonts.cairo(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: secondaryText,
        height: 1.5,
      ),
    );
  }

  // ثيم شريط التطبيق
  static AppBarTheme _buildAppBarTheme(Brightness brightness) {
    final Color surfaceColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    final Color textColor = brightness == Brightness.light ? textPrimary : const Color(0xFFF1F5F9);
    
    return AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 1,
      surfaceTintColor: Colors.transparent,
      backgroundColor: surfaceColor,
      foregroundColor: textColor,
      centerTitle: true,
      titleTextStyle: GoogleFonts.cairo(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      toolbarHeight: 64,
      shape: const Border(
        bottom: BorderSide(color: dividerColor, width: 0.5),
      ),
      iconTheme: IconThemeData(color: textColor, size: 24),
      actionsIconTheme: IconThemeData(color: textColor, size: 24),
    );
  }

  // ثيم البطاقات
  static CardTheme _buildCardTheme(Brightness brightness) {
    final Color cardColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    final Color shadowColor = brightness == Brightness.light ? cardShadowColor : const Color(0x33000000);
    
    return CardThemeData(
      elevation: 2,
      shadowColor: shadowColor,
      surfaceTintColor: Colors.transparent,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        side: BorderSide(
          color: brightness == Brightness.light ? dividerColor : const Color(0xFF334155),
          width: 0.5,
        ),
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingMedium,
        vertical: AppConstants.paddingSmall,
      ),
    );
  }

  // ثيم الأزرار المرتفعة
  static ElevatedButtonThemeData _buildElevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        shadowColor: Colors.transparent,
        backgroundColor: primaryColor,
        foregroundColor: textOnPrimary,
        disabledBackgroundColor: primaryColor.withOpacity(0.5),
        disabledForegroundColor: textOnPrimary.withOpacity(0.7),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (states) {
            if (states.contains(WidgetState.pressed)) {
              return Colors.white.withOpacity(0.2);
            }
            if (states.contains(WidgetState.hovered)) {
              return Colors.white.withOpacity(0.1);
            }
            return null;
          },
        ),
      ),
    );
  }

  // ثيم الأزرار الممتلئة
  static FilledButtonThemeData _buildFilledButtonTheme() {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: textOnPrimary,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ثيم الأزرار المحددة
  static OutlinedButtonThemeData _buildOutlinedButtonTheme() {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        side: const BorderSide(color: primaryColor, width: 1.5),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ثيم الأزرار النصية
  static TextButtonThemeData _buildTextButtonTheme() {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingMedium,
          vertical: AppConstants.paddingSmall,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        textStyle: GoogleFonts.cairo(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ثيم حقول الإدخال
  static InputDecorationTheme _buildInputDecorationTheme(Brightness brightness) {
    final Color fillColor = brightness == Brightness.light 
        ? const Color(0xFFF8FAFC) 
        : const Color(0xFF0F172A);
    final Color borderColor = brightness == Brightness.light 
        ? dividerColor 
        : const Color(0xFF334155);
    final Color textColor = brightness == Brightness.light ? textPrimary : const Color(0xFFF1F5F9);
    final Color hintColor = brightness == Brightness.light ? textSecondary : const Color(0xFF94A3B8);
    
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingMedium,
        vertical: AppConstants.paddingMedium,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        borderSide: BorderSide(color: borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        borderSide: const BorderSide(color: errorColor, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        borderSide: const BorderSide(color: errorColor, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        borderSide: BorderSide(color: borderColor.withOpacity(0.5), width: 1),
      ),
      labelStyle: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: hintColor,
      ),
      hintStyle: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: hintColor.withOpacity(0.7),
      ),
      floatingLabelStyle: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      errorStyle: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: errorColor,
      ),
      helperStyle: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: hintColor,
      ),
      prefixIconColor: hintColor,
      suffixIconColor: hintColor,
      iconColor: hintColor,
    );
  }

  // ثيم شريط التنقل السفلي
  static BottomNavigationBarThemeData _buildBottomNavigationBarTheme(Brightness brightness) {
    final Color backgroundColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    final Color selectedColor = primaryColor;
    final Color unselectedColor = brightness == Brightness.light ? textSecondary : const Color(0xFF94A3B8);
    
    return BottomNavigationBarThemeData(
      backgroundColor: backgroundColor,
      selectedItemColor: selectedColor,
      unselectedItemColor: unselectedColor,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: GoogleFonts.cairo(
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: GoogleFonts.cairo(
        fontSize: 11,
        fontWeight: FontWeight.w400,
      ),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      landscapeLayout: BottomNavigationBarLandscapeLayout.spread,
    );
  }

  // ثيم شريط التنقل الجديد (NavigationBar)
  static NavigationBarThemeData _buildNavigationBarTheme(Brightness brightness) {
    final Color backgroundColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    final Color indicatorColor = primaryColor.withOpacity(0.15);
    final Color labelColor = brightness == Brightness.light ? textPrimary : const Color(0xFFF1F5F9);
    
    return NavigationBarThemeData(
      backgroundColor: backgroundColor,
      indicatorColor: indicatorColor,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            );
          }
          return GoogleFonts.cairo(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: labelColor.withOpacity(0.7),
          );
        },
      ),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: primaryColor, size: 24);
          }
          return IconThemeData(
            color: brightness == Brightness.light ? textSecondary : const Color(0xFF94A3B8),
            size: 24,
          );
        },
      ),
      height: 70,
      surfaceTintColor: Colors.transparent,
      shadowColor: brightness == Brightness.light ? cardShadowColor : const Color(0x33000000),
      elevation: 8,
    );
  }

  // ثيم زر الإجراء العائم
  static FloatingActionButtonThemeData _buildFloatingActionButtonTheme() {
    return FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: textOnPrimary,
      elevation: 4,
      focusElevation: 6,
      hoverElevation: 6,
      highlightElevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      extendedTextStyle: GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // ثيم الشرائح
  static ChipThemeData _buildChipTheme(Brightness brightness) {
    final Color backgroundColor = brightness == Brightness.light 
        ? const Color(0xFFF1F5F9) 
        : const Color(0xFF334155);
    final Color labelColor = brightness == Brightness.light ? textPrimary : const Color(0xFFF1F5F9);
    final Color selectedColor = primaryColor;
    final Color selectedLabelColor = textOnPrimary;
    
    return ChipThemeData(
      backgroundColor: backgroundColor,
      selectedColor: selectedColor,
      disabledColor: backgroundColor.withOpacity(0.5),
      labelStyle: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: labelColor,
      ),
      secondaryLabelStyle: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: selectedLabelColor,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingSmall,
        vertical: 4,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
        side: BorderSide.none,
      ),
      selectedShadowColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      pressElevation: 0,
    );
  }

  // ثيم الحوارات
  static DialogTheme _buildDialogTheme(Brightness brightness) {
    final Color backgroundColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    final Color textColor = brightness == Brightness.light ? textPrimary : const Color(0xFFF1F5F9);
    
    return DialogThemeData(
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: brightness == Brightness.light ? cardShadowColor : const Color(0x33000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
      ),
      titleTextStyle: GoogleFonts.cairo(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      contentTextStyle: GoogleFonts.tajawal(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textColor,
        height: 1.6,
      ),
    );
  }

  // ثيم الأوراق السفلية
  static BottomSheetThemeData _buildBottomSheetTheme(Brightness brightness) {
    final Color backgroundColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    
    return BottomSheetThemeData(
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: brightness == Brightness.light ? cardShadowColor : const Color(0x33000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.borderRadiusXLarge),
        ),
      ),
      modalBackgroundColor: backgroundColor,
      dragHandleColor: brightness == Brightness.light ? dividerColor : const Color(0xFF334155),
      showDragHandle: true,
    );
  }

  // ثيم الفواصل
  static DividerThemeData _buildDividerTheme() {
    return const DividerThemeData(
      color: dividerColor,
      thickness: 0.5,
      space: 1,
      indent: 0,
      endIndent: 0,
    );
  }

  // ثيم عناصر القائمة
  static ListTileThemeData _buildListTileTheme(Brightness brightness) {
    final Color textColor = brightness == Brightness.light ? textPrimary : const Color(0xFFF1F5F9);
    final Color iconColor = brightness == Brightness.light ? textSecondary : const Color(0xFF94A3B8);
    
    return ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingMedium,
        vertical: AppConstants.paddingSmall,
      ),
      titleTextStyle: GoogleFonts.cairo(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      subtitleTextStyle: GoogleFonts.tajawal(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: iconColor,
      ),
      leadingIconTheme: IconThemeData(color: iconColor, size: 24),
      trailingIconTheme: IconThemeData(color: iconColor, size: 24),
      iconColor: iconColor,
      textColor: textColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      tileColor: Colors.transparent,
      selectedTileColor: primaryColor.withOpacity(0.1),
      selectedColor: primaryColor,
      horizontalTitleGap: 12,
      minVerticalPadding: 12,
    );
  }

  // ثيم الأيقونات
  static IconThemeData _buildIconTheme(Brightness brightness) {
    final Color color = brightness == Brightness.light ? textSecondary : const Color(0xFF94A3B8);
    return IconThemeData(color: color, size: 24);
  }

  // ثيم مؤشر التقدم
  static ProgressIndicatorThemeData _buildProgressIndicatorTheme() {
    return ProgressIndicatorThemeData(
      color: primaryColor,
      linearTrackColor: primaryColor.withOpacity(0.2),
      circularTrackColor: primaryColor.withOpacity(0.2),
      refreshBackgroundColor: surfaceColor,
    );
  }

  // ثيم شريط التمرير
  static SliderThemeData _buildSliderTheme(Brightness brightness) {
    final Color activeColor = primaryColor;
    final Color inactiveColor = brightness == Brightness.light 
        ? primaryColor.withOpacity(0.3) 
        : primaryColor.withOpacity(0.5);
    final Color thumbColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    
    return SliderThemeData(
      activeTrackColor: activeColor,
      inactiveTrackColor: inactiveColor,
      thumbColor: thumbColor,
      overlayColor: activeColor.withOpacity(0.2),
      valueIndicatorColor: activeColor,
      valueIndicatorTextStyle: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textOnPrimary,
      ),
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
      tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 2),
      activeTickMarkColor: activeColor,
      inactiveTickMarkColor: inactiveColor,
    );
  }

  // ثيم شريط التبويب
  static TabBarTheme _buildTabBarTheme(Brightness brightness) {
    final Color indicatorColor = primaryColor;
    final Color labelColor = brightness == Brightness.light ? textPrimary : const Color(0xFFF1F5F9);
    final Color unselectedLabelColor = brightness == Brightness.light ? textSecondary : const Color(0xFF94A3B8);
    
    return TabBarTheme(
      indicatorSize: TabBarIndicatorSize.label,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: indicatorColor, width: 3),
        insets: const EdgeInsets.symmetric(horizontal: 16),
      ),
      labelStyle: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: labelColor,
      ),
      unselectedLabelStyle: GoogleFonts.cairo(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: unselectedLabelColor,
      ),
      labelColor: labelColor,
      unselectedLabelColor: unselectedLabelColor,
      dividerColor: Colors.transparent,
      overlayColor: WidgetStateProperty.resolveWith<Color?>(
        (states) {
          if (states.contains(WidgetState.pressed)) {
            return primaryColor.withOpacity(0.1);
          }
          return null;
        },
      ),
    );
  }

  // ثيم التلميحات
  static TooltipThemeData _buildTooltipTheme(Brightness brightness) {
    final Color backgroundColor = brightness == Brightness.light 
        ? const Color(0xFF1E293B) 
        : const Color(0xFFF1F5F9);
    final Color textColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    
    return TooltipThemeData(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      textStyle: GoogleFonts.cairo(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingMedium,
        vertical: AppConstants.paddingSmall,
      ),
      verticalOffset: 8,
      preferBelow: true,
      excludeFromSemantics: false,
    );
  }

  // ثيم رسائل التنبيه
  static SnackBarThemeData _buildSnackBarTheme(Brightness brightness) {
    final Color backgroundColor = brightness == Brightness.light 
        ? const Color(0xFF1E293B) 
        : const Color(0xFFF1F5F9);
    final Color textColor = brightness == Brightness.light ? Colors.white : const Color(0xFF1E293B);
    
    return SnackBarThemeData(
      backgroundColor: backgroundColor,
      contentTextStyle: GoogleFonts.tajawal(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      actionTextColor: accentColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      elevation: 4,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingLarge,
        vertical: AppConstants.paddingMedium,
      ),
      dismissDirection: DismissDirection.horizontal,
      showCloseIcon: true,
      closeIconColor: textColor.withOpacity(0.7),
    );
  }

  // ثيم انتقالات الصفحات
  static PageTransitionsTheme _buildPageTransitionsTheme() {
    return const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      },
    );
  }
}

// إضافة Billder للون مع شفافية
extension ColorExtension on Color {
  Color withOpacity(double opacity) {
    return withAlpha((opacity * 255).round());
  }
}