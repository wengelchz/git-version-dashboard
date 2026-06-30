# Git 版本总览

Flutter 桌面应用，纯本地运行，统一查看所有项目的 Git 版本状态和提交历史。

## 启动

```bash
start.bat
# 或
cd frontend && flutter run -d windows
```

## 技术栈

Flutter 3.44 (Windows Desktop) — 单进程，零依赖后端，直接用 `dart:io` 调 git 命令
