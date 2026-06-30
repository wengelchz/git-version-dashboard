import 'dart:convert';
import 'dart:io';
import '../models/project.dart';
import '../models/commit.dart';
import '../models/sync_status.dart';

/// 所有 git 操作，直接用 dart:io 调 git 命令完成
class GitService {
  static const projectsDir = r'H:\Claude\work\myprojects';

  static final Set<String> _skipDirs = {
    'node_modules',
    '.claude',
    '.git',
    'dist',
    'build',
    '.dart_tool',
  };

  // ── 扫描 ──

  /// 扫描所有包含 .git 子目录的项目
  static List<Map<String, String>> scan() {
    final dir = Directory(projectsDir);
    if (!dir.existsSync()) return [];

    return dir
        .listSync()
        .whereType<Directory>()
        .where((d) => !_skipDirs.contains(_basename(d.path)))
        .where((d) => Directory('${d.path}/.git').existsSync())
        .map((d) => {
              'name': _basename(d.path),
              'path': d.path,
            })
        .toList()
      ..sort((a, b) => a['name']!.compareTo(b['name']!));
  }

  // ── 项目信息 ──

  /// 获取单个项目的基本信息（分支、远程、提交数、最后提交）
  static Future<Project> getProject(String name) async {
    final repos = scan();
    final repo = repos.where((r) => r['name'] == name).firstOrNull;
    if (repo == null) throw Exception('项目不存在: $name');
    return _buildProject(repo['name']!, repo['path']!);
  }

  /// 获取所有项目列表（单个项目出错不影响其他）
  static Future<List<Project>> getAllProjects() async {
    final repos = scan();
    final projects = <Project>[];
    for (final repo in repos) {
      try {
        projects.add(await _buildProject(repo['name']!, repo['path']!));
      } catch (e) {
        // 单个项目失败不影响整体
        projects.add(Project(
          name: repo['name']!,
          path: repo['path']!,
          branch: 'error',
          totalCommits: 0,
          hasRemote: false,
          syncStatus: SyncStatus(ahead: 0, behind: 0, synced: true),
          error: e.toString(),
        ));
      }
    }
    return projects;
  }

  static Future<Project> _buildProject(String name, String path) async {
    final branch = await _git(path, ['rev-parse', '--abbrev-ref', 'HEAD']);
    final totalCommits =
        int.tryParse(await _git(path, ['rev-list', '--count', 'HEAD'])) ?? 0;

    final lastCommit = await _getLastCommit(path);
    final remoteUrl = await _getRemoteUrl(path);
    final hasRemote = remoteUrl != null;

    SyncStatus syncStatus = SyncStatus(ahead: 0, behind: 0, synced: true);
    if (hasRemote) {
      syncStatus = await _compareRemote(path, branch);
    }

    return Project(
      name: name,
      path: path,
      branch: branch,
      lastCommit: lastCommit,
      totalCommits: totalCommits,
      hasRemote: hasRemote,
      remoteUrl: remoteUrl,
      syncStatus: syncStatus,
    );
  }

  // ── 提交历史 ──

  /// 获取完整提交历史
  static Future<List<Commit>> getCommits(String projectName) async {
    final repos = scan();
    final repo = repos.where((r) => r['name'] == projectName).firstOrNull;
    if (repo == null) return [];

    final path = repo['path']!;

    // 用 || 分隔各字段，---COMMIT--- 分隔各条提交
    final output = await _git(path, [
      'log',
      '--format=---COMMIT---%n%H||%h||%aI||%an||%s',
    ]);

    final commits = <Commit>[];
    for (final block in output.split('---COMMIT---')) {
      final trimmed = block.trim();
      if (trimmed.isEmpty) continue;
      final parts = trimmed.split('||');
      if (parts.length < 5) continue;
      commits.add(Commit(
        hash: parts[1],
        fullHash: parts[0],
        date: parts[2],
        message: parts.sublist(4).join('||'), // message 可能包含 ||
        author: parts[3],
      ));
    }
    return commits;
  }

  // ── 内部 git 命令 ──

  /// 执行 git 命令，返回去首尾空白的 stdout
  static Future<String> _git(String workDir, List<String> args) async {
    final result = await Process.run(
      'git',
      args,
      workingDirectory: workDir,
      stdoutEncoding: utf8,
    );
    return (result.stdout as String).trim();
  }

  /// 获取最后一次提交
  static Future<Commit?> _getLastCommit(String path) async {
    try {
      final output = await _git(path, [
        'log',
        '-1',
        '--format=%H||%h||%aI||%an||%s',
      ]);
      if (output.isEmpty) return null;
      final parts = output.split('||');
      if (parts.length < 5) return null;
      return Commit(
        hash: parts[1],
        fullHash: parts[0],
        date: parts[2],
        message: parts.sublist(4).join('||'),
        author: parts[3],
      );
    } catch (_) {
      return null;
    }
  }

  /// 获取 GitHub 远程 URL（自动清洗 token）
  static Future<String?> _getRemoteUrl(String path) async {
    try {
      final url = await _git(path, ['remote', 'get-url', 'origin']);
      if (url.isEmpty) return null;
      if (url.contains('@github.com')) {
        final match = RegExp(r'github\.com[/:](.+?)(?:\.git)?$').firstMatch(url);
        if (match != null) return 'https://github.com/${match.group(1)}';
      }
      return url;
    } catch (_) {
      return null;
    }
  }

  /// 比较本地与远程分支的 ahead/behind
  static Future<SyncStatus> _compareRemote(String path, String branch) async {
    try {
      // 检查远程分支是否存在
      final remoteBranches =
          await _git(path, ['branch', '-r']);
      if (!remoteBranches.contains('origin/$branch')) {
        return SyncStatus(
          ahead: 0,
          behind: 0,
          synced: true,
          noRemoteBranch: true,
        );
      }

      final output = await _git(path, [
        'rev-list',
        '--left-right',
        '--count',
        '$branch...origin/$branch',
      ]);

      final parts = output.split('\t');
      final ahead = int.tryParse(parts[0]) ?? 0;
      final behind = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

      return SyncStatus(
        ahead: ahead,
        behind: behind,
        synced: ahead == 0 && behind == 0,
      );
    } catch (_) {
      return SyncStatus(ahead: 0, behind: 0, synced: true);
    }
  }

  static String _basename(String path) {
    return path.split('/').last.split('\\').last;
  }
}
