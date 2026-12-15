# DSH 升级检查清单

两个插件都依赖 DSH 的内部扩展点。升级 DSH 后按这个清单检查。

## 1. 引擎约束

两个插件的 `package.json` 都声明了：

```json
"engines": { "dsh": "^0.3.0-rc.2" }
```

升级到 0.4.x 会被 DSH 拒绝加载（`incompatible-version`）。确认仍兼容后放宽或上移范围，不要用版本豁免绕过。

## 2. 看启动日志有没有被跳过

启动 DSH 时留意：

```
dsh: skipping profile bundle "<name>": <reason>
dsh: disabling profile plugin <row>: <reason>
```

在会话里也可以用 `plugin_manager list_bundles` / `list_plugins` 查 `availability` 与 `fiberPhase`。

## 3. 重跑验收

按 [ACCEPTANCE.md](ACCEPTANCE.md) 逐条确认，重点：

- 5 个 preset 都是 `active`
- 新会话问「你现在有哪些子 agent 工具」，回答里能看到 `spawn_*`
- auto 插件：system prompt 末尾出现「本会话能力（运行时检测）」

## 4. auto 插件依赖的 DSH API

| 依赖 | 用途 |
|---|---|
| `ctx.systemPrompt.section({ name, order, text, interpolate })` | 注入协议段；`text` 支持函数 |
| `ctx.on('agent/created' / 'agent/disposed', …)` | 按 agent 生命周期注册/释放 |
| `agent.ctx.systemPrompt` / `agent.ctx.effect` | 只对顶层 agent 作用域生效 |
| `SessionHeader.origin` / `agentPreset` / `delegationDepth` | 子 agent 判定、preset 跳过、深度展示 |
| `ctx.tools.getAll(scope)` | 运行时能力检测（派单工具、中断工具） |

任何一项改名或移除，都要改 `index.js` 并升版本。

## 5. 主插件依赖的 preset 工具配置

| 配置 | 用在 |
|---|---|
| `@deepseek-ai/dsh-tool-subagent` 的 `agentPreset` / `maxDepth` / `provider` / `toolName` | 四个固定角色派单工具 |
| `@deepseek-ai/dsh-tool-fs` 的 `read` / `write` / `edit` / `applyPatch` | `tech-lead` 只读硬约束 |
| `@deepseek-ai/dsh-tool-subagent-control` 的 `interrupt` | 中断失控子 agent |
| `@deepseek-ai/dsh-persona` 的 `prefix` / `complete` | 角色人设与 Minimal 的 prompt 接管 |

升级后跑一次 `plugin_manager list_plugins`，确认 5 个 preset 都是 `active`。
