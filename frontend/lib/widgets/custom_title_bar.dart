import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import '../theme.dart';

/// 自定义标题栏 — 可拖拽 + 最小化/最大化/关闭按钮
class CustomTitleBar extends StatelessWidget {
  const CustomTitleBar({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: () async {
        if (await windowManager.isMaximized()) {
          await windowManager.unmaximize();
        } else {
          await windowManager.maximize();
        }
      },
      child: Container(
        height: 36,
        color: AppTheme.card,
        child: Row(
          children: [
            const Expanded(
              child: DragToMoveArea(
                child: Padding(
                  padding: EdgeInsets.only(left: 16),
                  child: Row(
                    children: [
                      Icon(Icons.code, size: 14, color: AppTheme.accent),
                      SizedBox(width: 8),
                      Text(
                        'Git 版本总览',
                        style: TextStyle(
                          fontFamily: 'Noto Sans SC',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _WinBtn(
              icon: Icons.minimize,
              onTap: () => windowManager.minimize(),
            ),
            _WinBtn(
              icon: Icons.crop_square,
              onTap: () async {
                if (await windowManager.isMaximized()) {
                  await windowManager.unmaximize();
                } else {
                  await windowManager.maximize();
                }
              },
            ),
            _WinBtn(
              icon: Icons.close,
              onTap: () => windowManager.close(),
              isClose: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _WinBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isClose;
  const _WinBtn({
    required this.icon,
    required this.onTap,
    this.isClose = false,
  });

  @override
  State<_WinBtn> createState() => _WinBtnState();
}

class _WinBtnState extends State<_WinBtn> {
  bool _hovered = false;
  bool _pressed = false;

  Color get _bgColor {
    if (_pressed) {
      return widget.isClose
          ? const Color(0xFFC42B1C)
          : AppTheme.divider;
    }
    if (_hovered) {
      return widget.isClose
          ? const Color(0xFFE81123)
          : const Color(0xFFE5DFD5);
    }
    return Colors.transparent;
  }

  Color get _iconColor {
    if (_hovered || _pressed) {
      return widget.isClose ? Colors.white : AppTheme.textPrimary;
    }
    return AppTheme.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 46,
          height: 36,
          alignment: Alignment.center,
          color: _bgColor,
          child: Icon(widget.icon, size: 16, color: _iconColor),
        ),
      ),
    );
  }
}
