#!/bin/sh
# DSH Purge 统一版（DSH Desktop / Web 后端）安装脚本。
#
#   sh install-desktop.sh                 安装到当前 profile（默认 web）
#   sh install-desktop.sh --profile web   指定 profile
#   sh install-desktop.sh --dry           只预演，不改 profile
#
# 安装后需重启 DSH → 打开左侧栏「Purge」点「应用」→ 再重启一次使补丁生效。
set -e

ROOT=$(cd "$(dirname "$0")" && pwd)
PROFILE=web
DRY=0
while [ $# -gt 0 ]; do
  case "$1" in
    --profile)
      [ -n "${2:-}" ] || { printf '✖ --profile 后面要跟 profile 名\n' >&2; exit 1; }
      PROFILE=$2; shift 2 ;;
    --profile=*) PROFILE=${1#--profile=}; shift ;;
    --dry) DRY=1; shift ;;
    -h|--help)
      sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) printf '✖ 不认识的参数：%s\n' "$1" >&2; exit 1 ;;
  esac
done

command -v dsh >/dev/null 2>&1 || {
  printf '✖ 找不到 dsh 命令。先装好 DSH Desktop/Web。\n' >&2
  exit 1
}
command -v node >/dev/null 2>&1 || {
  printf '✖ 找不到 node（需要 Node ≥18）。\n' >&2
  exit 1
}
[ -f "$ROOT/package.json" ] || { printf '✖ 这里不是 DSH Purge 仓库目录：%s\n' "$ROOT" >&2; exit 1; }

printf '\n▸ DSH Purge 统一版 — 桌面/Web 后端（社区版功能）\n'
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
