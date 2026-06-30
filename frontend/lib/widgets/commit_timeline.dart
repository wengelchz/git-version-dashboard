import 'package:flutter/material.dart';
import '../models/commit.dart';
import '../theme.dart';

/// 提交时间线
class CommitTimeline extends StatelessWidget {
  final List<Commit> commits;

  const CommitTimeline({super.key, required this.commits});

  @override
  Widget build(BuildContext context) {
    if (commits.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.source_outlined, size: 40, color: AppTheme.divider),
            const SizedBox(height: 12),
            Text('暂无提交记录', style: AppTheme.body),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      itemCount: commits.length,
      itemBuilder: (context, index) {
        final commit = commits[index];
        final isLast = index == commits.length - 1;
        return _CommitTile(commit: commit, isLast: isLast);
      },
    );
  }
}

class _CommitTile extends StatelessWidget {
  final Commit commit;
  final bool isLast;

  const _CommitTile({required this.commit, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 左侧：日期 + 时间
          SizedBox(
            width: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const SizedBox(height: 4),
                Text(
                  commit.dateTimeFormatted,
                  style: AppTheme.body.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          // 中间：时间线点+线
          SizedBox(
            width: 32,
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.accent,
                    border: Border.all(
                      color: AppTheme.bg,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: AppTheme.divider,
                    ),
                  ),
              ],
            ),
          ),
          // 右侧：提交卡片
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [AppTheme.cardShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          commit.hash,
                          style: AppTheme.commitHash,
                        ),
                        const Spacer(),
                        Text(
                          commit.author,
                          style: AppTheme.body.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      commit.message,
                      style: AppTheme.body.copyWith(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
