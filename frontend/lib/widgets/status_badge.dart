import 'package:flutter/material.dart';
import '../theme.dart';

/// 同步状态三色徽章
class StatusBadge extends StatelessWidget {
  final int ahead;
  final int behind;
  final bool synced;
  final bool hasRemote;

  const StatusBadge({
    super.key,
    required this.ahead,
    required this.behind,
    required this.synced,
    required this.hasRemote,
  });

  Color get _color {
    if (!hasRemote) return AppTheme.textSecondary;
    if (synced) return AppTheme.success;
    return AppTheme.warning;
  }

  String get _label {
    if (!hasRemote) return '本地';
    if (synced) return '已同步';
    if (ahead > 0 && behind > 0) return '有分歧';
    if (ahead > 0) return '+$ahead';
    if (behind > 0) return '-$behind';
    return '已同步';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withAlpha(60), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _color,
            ),
          ),
          const SizedBox(width: 5),
          Text(_label, style: AppTheme.badgeText.copyWith(color: _color)),
        ],
      ),
    );
  }
}
