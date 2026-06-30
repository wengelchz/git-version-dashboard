/// 同步状态
class SyncStatus {
  final int ahead;
  final int behind;
  final bool synced;
  final bool noRemoteBranch;

  SyncStatus({
    required this.ahead,
    required this.behind,
    required this.synced,
    this.noRemoteBranch = false,
  });

  factory SyncStatus.fromJson(Map<String, dynamic> json) {
    return SyncStatus(
      ahead: json['ahead'] ?? 0,
      behind: json['behind'] ?? 0,
      synced: json['synced'] ?? true,
      noRemoteBranch: json['noRemoteBranch'] ?? false,
    );
  }

  /// 同步状态文字描述
  String get label {
    if (noRemoteBranch) return '无远程分支';
    if (synced) return '已同步';
    if (ahead > 0 && behind > 0) return '有分歧';
    if (ahead > 0) return '领先 $ahead 提交';
    if (behind > 0) return '落后 $behind 提交';
    return '已同步';
  }
}
