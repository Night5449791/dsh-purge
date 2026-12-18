// 统一版宿主探测：同一份插件要同时服务 DSH（Desktop / Web）与 dsh-go（Android / iOS）。
//
// 判定顺序：
//   1. DSH_PURGE_TARGET=go|desktop 显式覆盖（测试/排障用）；
//   2. Cordis 上下文里存在 dshGo 服务（dsh-go bridge 提供；
//      dsh-go-workbuddy 等原生插件也用它）；
//   3. 只有没有 ctx 时（CLI / 静态探测）才回退到 dsh-go 运行时标记：
//      /etc/dsh-app/runtime.json 或 $DSH_HOME/dsh-go。
//      安装器用同样的标记在启动插件前选择分支。
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'

export const HOST_DSH = 'dsh'
export const HOST_DSH_GO = 'dsh-go'

/** 只按 ctx 里的 dshGo 服务判断，供后端内部钩子使用（测试注入的 mock ctx 不会被机器标记误判）。 */
export function hasDshGoService(ctx) {
  try {
    return Boolean(ctx && typeof ctx.get === 'function' && ctx.get('dshGo', false))
  } catch {
    return false
  }
}

/** 完整宿主探测。 */
export function detectHost(ctx, env = process.env) {
  const forced = String(env.DSH_PURGE_TARGET || '').trim().toLowerCase()
  if (forced === 'go' || forced === 'dsh-go') return HOST_DSH_GO
  if (forced === 'desktop' || forced === 'dsh' || forced === 'web') return HOST_DSH
  if (ctx && typeof ctx.get === 'function') {
    return hasDshGoService(ctx) ? HOST_DSH_GO : HOST_DSH
  }
  try {
    if (env.DSH_GO === '1' || env.DSHGO === '1') return HOST_DSH_GO
    if (fs.existsSync('/etc/dsh-app/runtime.json')) return HOST_DSH_GO
    const home = String(env.DSH_HOME || '').trim() || path.join(os.homedir(), '.dsh')
    if (fs.existsSync(path.join(home, 'dsh-go'))) return HOST_DSH_GO
  } catch {
    /* 探测失败按桌面处理 */
  }
  return HOST_DSH
}

export function isDshGoHost(ctx, env = process.env) {
  return detectHost(ctx, env) === HOST_DSH_GO
}
