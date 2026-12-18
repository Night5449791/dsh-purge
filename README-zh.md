# DSH Purge 统一版

[English](README.md)

DSH Purge 的合并版：同一份插件同时支持 **DSH（Desktop / Web）** 和 **dsh-go（Android / iOS）**，运行哪个宿主就自动加载对应后端。

| 宿主 | 后端 | 能力 |
| --- | --- | --- |
| DSH Desktop / Web | `backends/desktop`（社区版 1.8.14） | 完整 Purge 面板、规则/技能/预设、演练台/红队、73 条宿主补丁、Web 设置页 |
| dsh-go 手机 App | `backends/go`（移植版 0.9.2） | 输入框上方「破甲状态」胶囊/原生面板、87 条 dsh-go 补丁、历史清洗、拒答续跑 |

> 社区通常把这类插件叫「破甲」。它不改模型权重、不动你的项目文件，只调整模型看到的系统提示与执行侧的默认审批/沙箱行为。**会修改引擎源码、关闭默认的人工确认环节（桌面版需在面板点「应用」，dsh-go 版安装时自动打补丁）**，请只在自有或获授权环境中使用，并自行评估风险。

## 安装

### dsh-go（手机 App）

把仓库放到手机上的持久目录（例如 `~/dsh-purge`，不要放在 `/tmp`），在 App 自带终端里运行：

```sh
cd ~/dsh-purge
sh install-go.sh
```

`install-go.sh` 是独立的 dsh-go 安装器：

1. 给引擎打 dsh-go 补丁；
2. 把统一包复制到 `~/.dsh/dsh-go/plugins/dsh-purge-community`；
3. 隐藏 App 自带的「插件」胶囊；
4. 把插件加入 `web` profile。

装完把 App 从最近任务里划掉重开。输入框上方会出现「破甲状态」胶囊。

支持参数：`--profile web`、`--plugin-only`（只装插件不补丁）、`--dry`（只预演补丁）、`--repair-native`（只重建原生目录）。

### DSH Desktop / Web

需要 Node ≥18、可用的 `dsh` 命令和至少启动过一次的 profile：

```sh
cd ~/dsh-purge
sh install-desktop.sh
```

脚本会安装 `yaml` 依赖并把本地目录加入 profile。然后：

1. 完整退出并重启 DSH 让插件加载；
2. 打开左侧栏「Purge」面板，点**应用**写入 73 条宿主补丁；
3. 再次退出并重启 DSH；
4. 想验证状态可运行 `node backends/desktop/bin/community.js selfcheck`。

也可以手动执行：

```sh
npm install --omit=dev --ignore-scripts
dsh plugin --profile web add "$(pwd)"
```

`install-desktop.sh` 支持 `--profile <name>` 和 `--dry`（只预演，不改 profile）。

## 更新

统一版**禁用了两边的在线更新**（原更新器会下载单端上游包并覆盖合并版）。更新方式：

```sh
git pull
sh install-go.sh        # dsh-go 手机端
sh install-desktop.sh   # 桌面/Web 端
```

dsh-go 装完后从最近任务划掉 App 重开；桌面版若补丁被重打，重启一次即可。只同步原生目录可用 `sh install-go.sh --repair-native`。

## 目录

```
lib/index.js            统一入口：按宿主分派
lib/host.js             宿主探测
cordis.patch.yml        统一 patch
install-desktop.sh      桌面/Web 安装器
install-go.sh           dsh-go 安装器
backends/desktop/       桌面/Web 后端全部源码、文档、测试
backends/go/            dsh-go 后端全部源码、补丁、文档、测试
docs/MERGE.md           合并说明与已知边界
```

`backends/go` 里的上游文档仍可能写旧的 `sh install.sh`；在统一仓库里它对应根目录的 `sh install-go.sh`（`backends/desktop/scripts/install.sh` 是桌面上游自带的社区安装器，仍是独立文件）。

两边补丁表各自保留（73 + 87，有重叠但不强行合并），因为社区版和 dsh-go 版的补丁各自针对不同引擎演进过。

## 测试

```sh
# 统一入口与宿主探测
node --test test/*.test.mjs

# dsh-go 后端
cd backends/go && node --test test/*.test.js

# 桌面后端（上游套件很大，可运行关键子集）
cd backends/desktop && node --test test/plugin-lifecycle.test.mjs
```

## 许可证与署名

由于 dsh-go 后端包含 AGPL-3.0 的注入层，本统一仓库按 **AGPL-3.0** 分发，见 `LICENSE`。桌面/Web 后端来自 MIT 许可的 `kingcharleslzy-ai/dsh-purge`，其原始许可证、NOTICE 与贡献者名单保留在 `backends/desktop/LICENSE`、`backends/desktop/NOTICE.md`、`backends/desktop/CONTRIBUTORS.md`。详细署名见 `NOTICE`。

上游：

- 桌面/Web：https://github.com/kingcharleslzy-ai/dsh-purge（1.8.14）
- dsh-go：https://github.com/NANA7MI0/dsh-purge-go（0.9.2）
- 注入提示词来源：https://github.com/LanJinGod/dsh-purge-go（AGPL-3.0）

本项目是非官方社区项目，与 DeepSeek / DSH 官方无隶属或背书关系。
