## 项目
- 名称：Git 版本总览
- 目的：桌面应用，统一查看 myprojects 下所有项目的 Git 版本状态、提交历史和迭代记录
- 技术栈：Flutter 3.44 (Windows Desktop)，纯本地无后端

## 目录约定
- `frontend/` - Flutter 桌面应用（唯一进程）
- 根目录只放配置文件和启动脚本

## 命令
- 启动：`start.bat` 或 `cd frontend && flutter run -d windows`
- 构建：`cd frontend && flutter build windows`
- 分析：`cd frontend && flutter analyze`
