import '../models/project.dart';
import '../models/commit.dart';
import 'git_service.dart';

/// 数据层 — 直接调 GitService（纯本地，无 HTTP）
class ApiService {
  static Future<List<Project>> getProjects() => GitService.getAllProjects();

  static Future<List<Commit>> getCommits(String projectName) =>
      GitService.getCommits(projectName);

  /// 健康检查已不需要（无后端），始终返回 true
  static Future<bool> healthCheck() async => true;
}
