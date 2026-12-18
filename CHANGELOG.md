# Changelog

## 1.8.14-unified.1

- 合并桌面 / Web 后端 `kingcharleslzy-ai/dsh-purge` 1.8.14 与 dsh-go 后端
  `NANA7MI0/dsh-purge-go` 0.9.2。
- 新增统一入口 `lib/index.js` 与宿主探测 `lib/host.js`：存在 `dshGo` 服务或
  dsh-go 运行时标记时走 dsh-go 后端，否则走桌面/Web 后端。
- 安装器拆分为两个独立脚本：`install-desktop.sh`（桌面/Web）与 `install-go.sh`（dsh-go）。
- 保留两侧原有补丁表、面板与工具；在 dsh-go 上跳过桌面专属的演练台/预设模块。
- 禁用会拉取单端上游包并覆盖合并版的在线更新；统一改用 `git pull` + 重跑安装器。
- 包名统一为 `dsh-purge-community`，版本 `1.8.14-unified.1`；许可证整体按
  AGPL-3.0 分发，保留桌面后端 MIT 原文与署名。

## 上游基线

- 桌面 / Web：`kingcharleslzy-ai/dsh-purge` v1.8.14（上游 CHANGELOG 见
  `backends/desktop/docs/releases` 与仓库历史）。
- dsh-go：`NANA7MI0/dsh-purge-go` v0.9.2（见 `backends/go/CHANGELOG.md`）。
