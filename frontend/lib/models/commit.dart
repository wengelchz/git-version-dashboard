/// 一次 Git 提交
class Commit {
  final String hash;
  final String fullHash;
  final String date;
  final String message;
  final String author;

  Commit({
    required this.hash,
    required this.fullHash,
    required this.date,
    required this.message,
    required this.author,
  });

  factory Commit.fromJson(Map<String, dynamic> json) {
    return Commit(
      hash: json['hash'] ?? '',
      fullHash: json['fullHash'] ?? '',
      date: json['date'] ?? '',
      message: json['message'] ?? '',
      author: json['author'] ?? '',
    );
  }

  /// 格式化的日期（仅日期部分）
  String get dateOnly {
    if (date.length >= 10) return date.substring(0, 10);
    return date;
  }

  /// 格式化日期+时间，如 "06-30 12:04"
  String get dateTimeFormatted {
    if (date.length < 16) return date;
    // ISO 8601: "2026-06-30T12:04:41+08:00"
    // 取 MM-DD HH:MM
    final monthDay = date.substring(5, 10); // "06-30"
    final hourMin = date.substring(11, 16); // "12:04"
    return '$monthDay $hourMin';
  }
}
