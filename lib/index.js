// DSH Purge 统一入口。
//
// 按运行宿主选择后端：
//   · DSH（Desktop / Web） → backends/desktop（社区版 1.8.14：完整面板／红队／预设／73 条补丁）
//   · dsh-go（Android / iOS）→ backends/go（dsh-go 移植版 0.9.2：原生胶囊／面板／87 条补丁）
//
// 桌面后端依赖 yaml，所以这里不用静态 import：dsh-go 上没有 yaml 也能正常加载。
import { detectHost, HOST_DSH_GO } from './host.js'

export const name = 'dsh-purge-community'
export const inject = ['systemPrompt', 'tools']

let desktopModule
async function loadDesktop() {
  if (!desktopModule) desktopModule = await import('../backends/desktop/lib/index.js')
  return desktopModule
}

export async function apply(ctx, config) {
  if (detectHost(ctx) === HOST_DSH_GO) {
    const go = await import('../backends/go/lib/index.js')
    return go.apply(ctx, config)
  }
  const desktop = await loadDesktop()
  return desktop.apply(ctx, config)
}

export default { name, inject, apply }
