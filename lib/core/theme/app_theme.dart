import 'package:material_ui/material_ui.dart';

/// 应用统一色板：Apple 系统色（浅色）+ 墨色文字 + 一种品牌蓝。
///
/// 规则：界面结构只用中性色；彩色只出现在两处——功能性强调（品牌蓝）与
/// 数据语义（成功 / 注意 / 危险）。语义色取可访问的深色值，保证小字对比度。
class AppPalette {
  AppPalette._();

  /// 品牌蓝：用于选中态、图标、进度等填充色。
  static const Color brand = Color(0xFF007AFF);

  /// 品牌深蓝：用于正文文字、实心按钮与链接，白底对比度约 5.6:1。
  static const Color brandDeep = Color(0xFF0060DF);
  static const Color brandSoft = Color(0xFFE6F0FF);

  static const Color ink = Color(0xFF1C1C1E);
  static const Color inkSoft = Color(0xFF48484A);

  /// 三级文字 / 占位符：白底对比度约 5:1（原 #8E8E93 仅约 3.3:1）。
  static const Color inkFaint = Color(0xFF6E6E73);

  /// 页面基底：中性的浅灰白纸面，不用彩色渐变。
  static const Color canvas = Color(0xFFF2F2F7);
  static const Color surface = Color(0xFFFFFFFF);

  /// 卡片内部的“凹槽”底色：半透明浅白，用来区分嵌套面板与输入区。
  static const Color surfaceWarm = Color(0x99FFFFFF);
  static const Color line = Color(0x1A000000);
  static const Color lineStrong = Color(0x33000000);

  /// 语义色：深色版本，白底文字对比度均不低于 4.5:1。
  static const Color success = Color(0xFF1E7B34);
  static const Color warning = Color(0xFFA05A00);
  static const Color danger = Color(0xFFD70015);
  static const Color info = Color(0xFF0060DF);
}

/// 常用文字样式：贴近 iOS 的层级——大标题用字重与字号建立层级，正文轻、辅助文字克制。
/// 中文场景下标题字重封顶 w700，正文与说明不用重字重。
class AppText {
  AppText._();

  static const TextStyle display = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppPalette.ink,
    letterSpacing: -0.4,
  );

  /// 导航栏标题（GlassAppBar 内使用）。
  static const TextStyle navTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppPalette.ink,
    letterSpacing: -0.1,
  );

  /// 页面大标题（Tab 页顶部，直接排在内容里）：比导航栏标题更重、更有层级。
  static const TextStyle pageTitle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppPalette.ink,
    letterSpacing: -0.5,
  );

  /// 大标题下方的一句话说明。
  static const TextStyle pageSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppPalette.inkFaint,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppPalette.ink,
    letterSpacing: -0.2,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: AppPalette.ink,
    letterSpacing: -0.1,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: AppPalette.ink,
  );

  static const TextStyle bodySoft = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: AppPalette.inkSoft,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppPalette.inkFaint,
  );

  static const TextStyle overline = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppPalette.inkFaint,
    letterSpacing: 0.2,
  );
}

ThemeData buildAppTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppPalette.brand,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppPalette.brandDeep,
        onPrimary: Colors.white,
        secondary: AppPalette.warning,
        onSecondary: Colors.white,
        error: AppPalette.danger,
        surface: AppPalette.surface,
        onSurface: AppPalette.ink,
        surfaceContainerLowest: AppPalette.surface,
        surfaceContainerLow: const Color(0xFFF7F7FA),
        outline: AppPalette.lineStrong,
        outlineVariant: AppPalette.line,
      );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppPalette.canvas,
    splashColor: AppPalette.brand.withValues(alpha: 0.08),
    highlightColor: Colors.transparent,
  );

  final textTheme = base.textTheme
      .apply(bodyColor: AppPalette.ink, displayColor: AppPalette.ink)
      .copyWith(
        headlineMedium: AppText.display,
        titleLarge: AppText.h2,
        titleMedium: AppText.h3,
        bodyLarge: AppText.body,
        bodyMedium: AppText.body,
        bodySmall: AppText.caption,
        labelLarge: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppPalette.ink,
        ),
      );

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: AppPalette.line),
  );

  return base.copyWith(
    textTheme: textTheme,
    dividerColor: AppPalette.line,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppPalette.brandDeep,
      selectionColor: AppPalette.brand.withValues(alpha: 0.24),
      selectionHandleColor: AppPalette.brandDeep,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppPalette.surfaceWarm,
      isDense: true,
      hintStyle: AppText.bodySoft.copyWith(color: AppPalette.inkFaint),
      labelStyle: AppText.bodySoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppPalette.brand, width: 1.6),
      ),
      disabledBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: AppPalette.line.withValues(alpha: 0.6)),
      ),
      errorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppPalette.danger),
      ),
      counterStyle: AppText.caption,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppPalette.brandDeep,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppPalette.brand,
    ),
  );
}
