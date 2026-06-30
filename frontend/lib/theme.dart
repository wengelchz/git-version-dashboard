import 'package:flutter/material.dart';

/// 暖色极简设计系统
class AppTheme {
  // ── 颜色 ──
  static const Color bg = Color(0xFFFAF7F2); // 暖奶油
  static const Color card = Color(0xFFFFFFFF); // 纯白
  static const Color textPrimary = Color(0xFF2D2420); // 深棕
  static const Color textSecondary = Color(0xFF8B7355); // 暖灰棕
  static const Color accent = Color(0xFFC8873A); // 琥珀金
  static const Color success = Color(0xFF7B9B6A); // 鼠尾草绿
  static const Color divider = Color(0xFFEDE8E0); // 暖灰分割线
  static const Color selected = Color(0xFFE8D9C5); // 暖驼色 — 明显深于侧栏背景
  static const Color warning = Color(0xFFD4953A); // 琥珀警告
  static const Color sidebarBg = Color(0xFFF3EFE8); // 侧栏背景稍深

  // ── 文字样式 ──
  static const String fontFamily = 'Noto Sans SC';

  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.3,
  );

  static const TextStyle projectName = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.5,
  );

  static const TextStyle commitHash = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: accent,
    letterSpacing: 0.5,
  );

  static const TextStyle badgeText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );

  // ── 装饰 ──
  static BoxShadow cardShadow = BoxShadow(
    color: const Color(0xFF2D2420).withAlpha(6),
    blurRadius: 12,
    offset: const Offset(0, 2),
  );

  // ── 主题 ──
  static ThemeData get materialTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      fontFamily: fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        primary: accent,
        surface: card,
        onPrimary: Colors.white,
        onSurface: textPrimary,
        brightness: Brightness.light,
      ),
      dividerColor: divider,
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
