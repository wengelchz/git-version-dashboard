import 'commit.dart';
import 'sync_status.dart';

/// 一个 Git 项目
class Project {
  final String name;
  final String path;
  final String branch;
  final Commit? lastCommit;
  final int totalCommits;
  final bool hasRemote;
  final String? remoteUrl;
  final SyncStatus syncStatus;
  final String? error;

  Project({
    required this.name,
    required this.path,
    required this.branch,
    this.lastCommit,
    required this.totalCommits,
    required this.hasRemote,
    this.remoteUrl,
    required this.syncStatus,
    this.error,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      name: json['name'] ?? '',
      path: json['path'] ?? '',
      branch: json['branch'] ?? '',
      lastCommit:
          json['lastCommit'] != null
              ? Commit.fromJson(json['lastCommit'])
              : null,
      totalCommits: json['totalCommits'] ?? 0,
      hasRemote: json['hasRemote'] ?? false,
      remoteUrl: json['remoteUrl'],
      syncStatus: SyncStatus.fromJson(
        json['syncStatus'] ?? {'ahead': 0, 'behind': 0, 'synced': true},
      ),
      error: json['error'],
    );
  }

  /// 是否选中（UI 状态）
  bool selected = false;
}
