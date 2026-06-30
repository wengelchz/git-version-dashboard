import 'package:flutter/material.dart';
import '../models/project.dart';
import '../theme.dart';
import 'status_badge.dart';

/// 项目列表卡片
class ProjectCard extends StatelessWidget {
  final Project project;
  final bool isSelected;
  final VoidCallback onTap;

  const ProjectCard({
    super.key,
    required this.project,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Row(
            children: [
              // 左侧色条 — 选中时显示
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: isSelected ? 3 : 0,
                height: 60,
                color: AppTheme.accent,
              ),
              // 主体
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  color: isSelected ? AppTheme.selected : Colors.transparent,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              project.name,
                              style: AppTheme.projectName.copyWith(
                                color: isSelected ? AppTheme.accent : AppTheme.textPrimary,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          StatusBadge(
                            ahead: project.syncStatus.ahead,
                            behind: project.syncStatus.behind,
                            synced: project.syncStatus.synced,
                            hasRemote: project.hasRemote,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (project.error != null)
                        Text(
                          '⚠ 读取失败',
                          style: AppTheme.body.copyWith(fontSize: 11, color: AppTheme.warning),
                        )
                      else
                        Text(
                          project.lastCommit != null
                              ? project.lastCommit!.message.length > 36
                                  ? '${project.lastCommit!.message.substring(0, 36)}…'
                                  : project.lastCommit!.message
                              : '无提交',
                          style: AppTheme.body.copyWith(fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (project.error == null) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Text(
                              project.branch,
                              style: AppTheme.body.copyWith(
                                fontSize: 10,
                                color: AppTheme.accent.withAlpha(180),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${project.totalCommits} 次提交',
                              style: AppTheme.body.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
