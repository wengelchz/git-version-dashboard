import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/project.dart';
import '../models/commit.dart';
import '../services/api.dart';
import '../theme.dart';
import '../widgets/project_card.dart';
import '../widgets/commit_timeline.dart';
import '../widgets/custom_title_bar.dart';

const _orderFile = r'H:\Claude\work\myprojects\.git-dashboard-order.json';

/// 主界面
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  List<Project> _projects = [];
  List<Commit> _commits = [];
  Project? _selectedProject;
  bool _loadingProjects = true;
  bool _loadingCommits = false;
  List<String> _order = []; // 持久化的项目顺序

  // ── 顺序持久化 ──

  List<String> _loadOrder() {
    try {
      final f = File(_orderFile);
      if (!f.existsSync()) return [];
      final list = json.decode(f.readAsStringSync()) as List;
      return list.cast<String>();
    } catch (_) {
      return [];
    }
  }

  void _saveOrder() {
    try {
      File(_orderFile).writeAsStringSync(json.encode(_order));
    } catch (_) {}
  }

  void _applyOrder() {
    if (_order.isEmpty) return;
    // 将 _projects 按 _order 重排，不在 _order 中的新项目放末尾
    final map = <String, Project>{};
    for (final p in _projects) {
      map[p.name] = p;
    }
    final ordered = <Project>[];
    for (final name in _order) {
      if (map.containsKey(name)) {
        ordered.add(map[name]!);
        map.remove(name);
      }
    }
    // 新项目（不在保存顺序中的）追加到末尾
    ordered.addAll(map.values);
    _projects = ordered;
  }

  void _reorderProjects(int oldIndex, int newIndex) {
    // onReorderItem 已自动调整 newIndex，无需手动 --
    setState(() {
      final item = _projects.removeAt(oldIndex);
      _projects.insert(newIndex, item);
      _order = _projects.map((p) => p.name).toList();
      _saveOrder();
    });
  }
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() {
      _loadingProjects = true;
      _error = null;
    });

    try {
      _order = _loadOrder();
      _projects = await ApiService.getProjects();
      _applyOrder();

      String? restoreName;
      bool needReloadCommits = false;

      if (_selectedProject != null) {
        final found = _projects.where(
          (p) => p.name == _selectedProject!.name,
        );
        if (found.isNotEmpty) {
          restoreName = found.first.name;
          needReloadCommits = found.first.totalCommits != _selectedProject!.totalCommits;
        }
      }

      setState(() {
        _loadingProjects = false;

        if (restoreName != null) {
          _selectedProject = _projects.firstWhere((p) => p.name == restoreName);
        } else {
          _selectedProject = null;
          _commits = [];
        }
      });

      // 移到 setState 外面，避免异步操作在 build 周期内执行
      if (restoreName != null && needReloadCommits) {
        setState(() => _loadingCommits = true);
        _doLoadCommits(restoreName);
      }
    } catch (e) {
      setState(() {
        _error = '加载失败: $e';
        _loadingProjects = false;
      });
    }
  }

  Future<void> _doLoadCommits(String projectName) async {
    try {
      final commits = await ApiService.getCommits(projectName);
      setState(() {
        _commits = commits;
        _loadingCommits = false;
      });
    } catch (e) {
      setState(() {
        _commits = [];
        _loadingCommits = false;
      });
    }
  }

  void _selectProject(Project project) {
    if (_selectedProject?.name == project.name) return;
    setState(() {
      _selectedProject = project;
      _loadingCommits = true;
      _commits = []; // 清空旧的，立即显示 loading
    });
    _doLoadCommits(project.name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const CustomTitleBar(),
          Expanded(
            child: Row(
              children: [
                // ── 左侧栏 ──
                _buildSidebar(),
                // 分割线
                Container(width: 1, color: AppTheme.divider),
                // ── 右侧主区域 ──
                Expanded(child: _buildMainArea()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      color: AppTheme.sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题区
          Container(
            padding: const EdgeInsets.fromLTRB(20, 36, 20, 16),
            child: Row(
              children: [
                Icon(Icons.code, color: AppTheme.accent, size: 22),
                const SizedBox(width: 10),
                Text('项目列表', style: AppTheme.heading),
              ],
            ),
          ),
          Container(height: 1, color: AppTheme.divider),
          // 项目列表
          Expanded(child: _buildProjectList()),
          // 底部栏
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppTheme.divider)),
            ),
            child: Row(
              children: [
                Icon(Icons.folder_outlined, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text(
                  '${_projects.length} 个项目',
                  style: AppTheme.body.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectList() {
    if (_loadingProjects) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppTheme.accent,
          ),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 32, color: AppTheme.textSecondary),
              const SizedBox(height: 10),
              Text(_error!, style: AppTheme.body, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _projects.length,
      buildDefaultDragHandles: false, // 去掉默认的 = 手柄
      onReorderItem: _reorderProjects,
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Material(
            color: Colors.transparent,
            elevation: 4,
            borderRadius: BorderRadius.circular(10),
            child: child,
          ),
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final project = _projects[index];
        return ReorderableDragStartListener(
          key: ValueKey(project.name),
          index: index,
          child: ProjectCard(
            project: project,
            isSelected: _selectedProject?.name == project.name,
            onTap: () => _selectProject(project),
          ),
        );
      },
    );
  }

  Widget _buildMainArea() {
    if (_selectedProject == null) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题栏
        _buildHeader(),
        Container(height: 1, color: AppTheme.divider),
        // 同步状态条
        _buildSyncBar(),
        Container(height: 1, color: AppTheme.divider),
        // 提交时间线
        Expanded(child: _buildCommitArea()),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedProject!.name,
                  style: AppTheme.heading.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _selectedProject!.branch,
                      style: AppTheme.body.copyWith(fontSize: 12),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.circle, size: 4, color: AppTheme.textSecondary),
                    const SizedBox(width: 10),
                    Text(
                      '${_selectedProject!.totalCommits} 次提交',
                      style: AppTheme.body.copyWith(fontSize: 12),
                    ),
                    if (_selectedProject!.hasRemote) ...[
                      const SizedBox(width: 10),
                      Icon(Icons.circle, size: 4, color: AppTheme.textSecondary),
                      const SizedBox(width: 10),
                      Icon(Icons.link, size: 12, color: AppTheme.success),
                      const SizedBox(width: 4),
                      Text(
                        'GitHub',
                        style: AppTheme.body.copyWith(
                          fontSize: 12,
                          color: AppTheme.success,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // 刷新按钮
          GestureDetector(
            onTap: _loadingProjects ? null : _loadProjects,
            child: AnimatedRotation(
              turns: _loadingProjects ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 600),
              child: Icon(
                Icons.refresh,
                color: _loadingProjects
                    ? AppTheme.accent
                    : AppTheme.textSecondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncBar() {
    final p = _selectedProject!;
    if (!p.hasRemote) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
        color: AppTheme.bg,
        child: Row(
          children: [
            Icon(Icons.folder, size: 14, color: AppTheme.textSecondary),
            const SizedBox(width: 8),
            Text('本地仓库，未关联 GitHub', style: AppTheme.body.copyWith(fontSize: 12)),
          ],
        ),
      );
    }

    final s = p.syncStatus;
    final Color color;
    final IconData icon;
    final String text;

    if (s.synced) {
      color = AppTheme.success;
      icon = Icons.check_circle_outline;
      text = '与 GitHub 已同步';
    } else if (s.ahead > 0 && s.behind > 0) {
      color = AppTheme.warning;
      icon = Icons.swap_horiz;
      text = '与 GitHub 有分歧 — 领先 $s.ahead、落后 $s.behind 提交';
    } else if (s.ahead > 0) {
      color = AppTheme.warning;
      icon = Icons.arrow_upward;
      text = '领先 GitHub $s.ahead 个提交，尚未推送';
    } else {
      color = AppTheme.warning;
      icon = Icons.arrow_downward;
      text = '落后 GitHub $s.behind 个提交，需要拉取';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
      color: color.withAlpha(12),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 8),
          Text(text, style: AppTheme.body.copyWith(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  Widget _buildCommitArea() {
    if (_loadingCommits) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppTheme.accent,
        ),
      );
    }

    return CommitTimeline(commits: _commits);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.accent.withAlpha(20),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.history, size: 28, color: AppTheme.accent),
          ),
          const SizedBox(height: 20),
          Text('选择一个项目查看提交历史', style: AppTheme.body.copyWith(fontSize: 14)),
          const SizedBox(height: 6),
          Text(
            '左侧列表中点击任意项目',
            style: AppTheme.body.copyWith(fontSize: 12, color: AppTheme.divider),
          ),
        ],
      ),
    );
  }
}
