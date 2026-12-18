import { test } from 'node:test'
import assert from 'node:assert/strict'
import fs from 'node:fs'
import { detectHost, hasDshGoService, HOST_DSH, HOST_DSH_GO } from '../lib/host.js'

test('DSH_PURGE_TARGET 可强制指定宿主', () => {
  assert.equal(detectHost(undefined, { DSH_PURGE_TARGET: 'go' }), HOST_DSH_GO)
  assert.equal(detectHost({ get: () => ({}) }, { DSH_PURGE_TARGET: 'desktop' }), HOST_DSH)
})

test('ctx 上存在 dshGo 服务时判定为 dsh-go', () => {
  const ctx = { get: (name) => (name === 'dshGo' ? { panel() {} } : undefined) }
  assert.equal(hasDshGoService(ctx), true)
  assert.equal(detectHost(ctx, { DSH_HOME: '/nonexistent' }), HOST_DSH_GO)
})

test('没有 dshGo 服务且无运行时标记时判定为桌面/Web', () => {
  const ctx = { get: () => undefined }
  assert.equal(hasDshGoService(ctx), false)
  assert.equal(detectHost(ctx, { DSH_HOME: '/nonexistent', DSH_GO: '', DSHGO: '' }), HOST_DSH)
})

test('统一包清单同时声明 dsh 与 dshGo', () => {
  const pkg = JSON.parse(fs.readFileSync(new URL('../package.json', import.meta.url), 'utf8'))
  assert.equal(pkg.name, 'dsh-purge-community')
  assert.ok(pkg.dsh?.bundle?.patch)
  assert.ok(pkg.dsh?.client)
  assert.ok(pkg.dshGo?.contributes?.panels?.length)
  assert.ok(pkg.exports['./redteam'])
  assert.ok(pkg.exports['./presets-plugin'])
  assert.ok(pkg.exports['./client'])
})
