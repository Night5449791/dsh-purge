#!/bin/sh
# DSH Purge 统一版安装器
#
#   sh install.sh                 自动识别：dsh-go 手机环境走 go 分支，其余走桌面/Web 分支
#   sh install.sh --target go     强制 dsh-go（原生胶囊/面板 + 87 条补丁）
#   sh install.sh --target desktop 强制 DSH Desktop/Web（完整社区面板 + 73 条补丁）
#   sh install.sh --profile web   指定 profile（两分支都支持）
#
# go 分支的额外参数（--plugin-only / --dry / --force-dirty-backup / --no-topup /
# --repair-native）原样透传给 backends/go/install.sh。
set -e

ROOT=$(cd "$(dirname "$0")" && pwd)
TARGET=auto
PROFILE=web
DRY=0

for arg in "$@"; do
  case "$arg" in
    --target) ;;
    --target=*) TARGET=${arg#--target=} ;;
    --profile) ;;
    --profile=*) PROFILE=${arg#--profile=} ;;
    --dry) DRY=1 ;;
    -h|--help)
      sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
  esac
done

# --target VALUE 这种写法单独扫一遍
prev=""
for arg in "$@"; do
  if [ "$prev" = "--target" ]; then TARGET=$arg; fi
  if [ "$prev" = "--profile" ]; then PROFILE=$arg; fi
  case "$arg" in --target|--profile) prev=$arg ;; *) prev="" ;; esac
done

if [ "$TARGET" = "auto" ]; then
  if [ -f /etc/dsh-app/runtime.json ] || [ -d "${DSH_HOME:-$HOME/.dsh}/dsh-go" ]; then
    TARGET=go
  else
    TARGET=desktop
  fi
fi

case "$TARGET" in
  go|dsh-go)
    exec sh "$ROOT/backends/go/install.sh" "$@"
    ;;
  desktop|dsh|web)
    command -v dsh >/dev/null 2>&1 || {
      printf '✖ 找不到 dsh 命令。先装好 DSH Desktop/Web，或改用 --target go。\n' >&2
      exit 1
    }
    [ -f "$ROOT/package.json" ] || { printf '✖ 这里不是 DSH Purge 仓库目录：%s\n' "$ROOT" >&2; exit 1; }

    printf '\n▸ 统一版桌面/Web 后端（社区版功能）\n'
    printf '  目标 profile：%s\n' "$PROFILE"
    printf '  仓库目录：%s\n\n' "$ROOT"

    # 桌面后端依赖 yaml（dsh-go 后端不需要）。先确保它能在仓库里解析。
    if ! (cd "$ROOT" && node -e "import('yaml').then(()=>process.exit(0)).catch(()=>process.exit(1))" 2>/dev/null); then
      if command -v npm >/dev/null 2>&1; then
        printf '▸ 安装桌面后端依赖（yaml）…\n'
        (cd "$ROOT" && npm install --omit=dev --ignore-scripts --no-audit --no-fund) || {
          printf '✖ 依赖安装失败。请在仓库根目录运行：npm install --omit=dev --ignore-scripts\n' >&2
          exit 1
        }
      else
        printf '✖ 缺少 yaml 依赖且找不到 npm。请安装 Node/npm 后在仓库根目录运行 npm install --omit=dev --ignore-scripts。\n' >&2
        exit 1
      fi
    fi

    if [ "$DRY" = "1" ]; then
      printf '（--dry 预演：将执行 dsh plugin --profile %s add %s）\n' "$PROFILE" "$ROOT"
      exit 0
    fi

    dsh plugin --profile "$PROFILE" add "$ROOT" || {
      printf '\n✖ dsh plugin add 失败；若是写锁超时，等十几秒重跑一次。\n' >&2
      exit 1
    }

    printf '\n'
    printf '════════════════════════════════════════\n'
    printf ' 安装完成（桌面/Web 后端）\n'
    printf '════════════════════════════════════════\n\n'
    printf ' 下一步：\n'
    printf '  1. 重启 DSH（完整退出后重开）让插件加载。\n'
    printf '  2. 打开左侧栏「Purge」面板，点「应用」写入 73 条宿主补丁。\n'
    printf '  3. 再次重启 DSH，补丁才会生效。\n\n'
    printf '  统一版不做在线更新：更新请在仓库根目录 git pull，再重跑本脚本。\n'
    ;;
  *)
    printf '✖ 未知 --target：%s（可选 auto | desktop | go）\n' "$TARGET" >&2
    exit 1
    ;;
esac
