# 合并说明

## 目录结构

```
dsh-purge/
├── lib/index.js            统一入口：按宿主分派
├── lib/host.js             宿主探测（DSH vs dsh-go）
├── cordis.patch.yml        统一 profile patch（主插件 + 桌面附加模块）
├── install-desktop.sh      桌面/Web 安装器
├── install-go.sh           dsh-go 安装器
├── backends/desktop/       桌面/Web 后端（社区版 1.8.14）
└── backends/go/            dsh-go 后端（移植版 0.9.2）
```

## 宿主判定

- 插件运行时：环境变量 `DSH_PURGE_TARGET=go|desktop` 可强制指定；否则 Cordis 上下文中有
  `dshGo` 服务 → dsh-go，否则桌面/Web。
- 安装器已拆分为两个独立脚本，不再自动判断：dsh-go 用 `install-go.sh`，
  桌面/Web 用 `install-desktop.sh`。

## 各后端保留什么

- 桌面/Web：完整社区面板、`purge_*` 工具、规则/技能/预设管理、演练台、红队、
  73 条宿主补丁、Windows/macOS 的 asar/换包适配。
- dsh-go：原生「破甲状态」胶囊/面板、提示词注入、87 条 dsh-go 引擎补丁、
  历史清洗、拒答续跑、更新/安装辅助。

两边的补丁表没有强行合并：桌面版从 1.6.93 之后单独演进过，dsh-go 也有自己的
适配补丁，各自使用经过测试的那一份更安全。补丁数分别为 73 与 87。

## 已知边界

- 在线更新被禁用：两边原更新器都会下载单端上游包并覆盖统一版。更新方式：
  `git pull` 后重跑对应安装器（dsh-go 用 `install-go.sh`，会重打补丁并同步原生目录），再重启。
- 在 dsh-go 上，桌面专属的演练台/预设/HTTP 桥模块会以空操作返回；桌面 UI 的
  Web 面板在 App 原生界面中不会加载，原生界面用「破甲状态」胶囊。
- 两边数据目录沿用各自上游约定（`$DSH_HOME/dsh-purge`、
  `$DSH_HOME/dsh-purge-community`），注入正文共用 `$DSH_HOME/prompt-inject.md`。
