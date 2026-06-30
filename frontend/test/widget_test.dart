import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/project.dart';
import 'package:frontend/models/commit.dart';
import 'package:frontend/models/sync_status.dart';

void main() {
  group('SyncStatus', () {
    test('synced', () {
      final s = SyncStatus(ahead: 0, behind: 0, synced: true);
      expect(s.label, '已同步');
    });

    test('ahead', () {
      final s = SyncStatus(ahead: 3, behind: 0, synced: false);
      expect(s.label, '领先 3 提交');
    });

    test('behind', () {
      final s = SyncStatus(ahead: 0, behind: 2, synced: false);
      expect(s.label, '落后 2 提交');
    });

    test('diverged', () {
      final s = SyncStatus(ahead: 2, behind: 1, synced: false);
      expect(s.label, '有分歧');
    });

    test('no remote branch', () {
      final s = SyncStatus(ahead: 0, behind: 0, synced: true, noRemoteBranch: true);
      expect(s.label, '无远程分支');
    });
  });

  group('Commit', () {
    test('fromJson and dateOnly', () {
      final c = Commit.fromJson({
        'hash': 'abc1234',
        'fullHash': 'abc1234567890',
        'date': '2026-06-30T11:08:02+08:00',
        'message': '修复：某个bug',
        'author': 'zhc',
      });
      expect(c.hash, 'abc1234');
      expect(c.dateOnly, '2026-06-30');
      expect(c.dateTimeFormatted, '06-30 11:08');
      expect(c.message, '修复：某个bug');
      expect(c.author, 'zhc');
    });
  });

  group('Project', () {
    test('fromJson with remote', () {
      final p = Project.fromJson({
        'name': 'test-project',
        'path': '/tmp/test',
        'branch': 'main',
        'lastCommit': {
          'hash': 'abc1234',
          'fullHash': 'abc1234567890',
          'date': '2026-06-30T11:08:02+08:00',
          'message': '测试提交',
          'author': 'zhc',
        },
        'totalCommits': 42,
        'hasRemote': true,
        'remoteUrl': 'https://github.com/wengelchz/test',
        'syncStatus': {'ahead': 0, 'behind': 0, 'synced': true},
      });
      expect(p.name, 'test-project');
      expect(p.totalCommits, 42);
      expect(p.hasRemote, true);
      expect(p.syncStatus.synced, true);
    });

    test('fromJson local only', () {
      final p = Project.fromJson({
        'name': 'local-project',
        'path': '/tmp/local',
        'branch': 'master',
        'lastCommit': null,
        'totalCommits': 0,
        'hasRemote': false,
        'remoteUrl': null,
        'syncStatus': {'ahead': 0, 'behind': 0, 'synced': true},
      });
      expect(p.name, 'local-project');
      expect(p.totalCommits, 0);
      expect(p.hasRemote, false);
      expect(p.lastCommit, isNull);
    });
  });
}
