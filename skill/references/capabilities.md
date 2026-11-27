# 执行路径与派单规则

## 按工具名确定性检查，选一条路径

| 路径 | 触发条件 | 派单方式 | 角色边界 |
|---|---|---|---|
| **A 完整**（首选） | 有 `spawn_requirement_analyst` / `spawn_tech_lead` / `spawn_coordinator` | 固定工具名派单，**绝不**用通用 `subagent` 冒充角色 | 硬边界 |
| **B 降级** | 只有通用 `subagent` | prompt 首段注入角色简报（见 `roles.md`） | 软边界 |
| **C 深度 1** | 有 `subagent` 但子 agent 派不了人 | PM 代领导派 developer；PM 不写业务代码 | 软边界 |
| **D 单机** | 连 `subagent` 都没有 | PM 自己做，但走完整复核与汇报 | 无 |

## 硬边界 vs 软边界

- **硬边界**：`tech-lead` preset 无 `write`/`edit`/`bash`，能力上改不了文件。
- **软边界**：路径 B/C 下子 agent 仍有写权限，只能靠 prompt 约束。**必须在汇报里写明**。
- 要硬边界，就在 `demand-pipeline` preset 的新会话里跑。

## 派单前必查

1. 调用的工具名存在（不是用 `subagent` 通用名冒充角色）
2. 要派长任务时 `interrupt_agent` 可用；不可用就自己拆小步做
3. 需要问用户时 `ask_user_question` 可用
4. 有 git 就记 baseline（`git rev-parse HEAD` + `git status --short`）；无 git 就在汇报里声明「无 diff 证据」

## 派单时间盒（硬要求）

每次派子 agent，prompt 末尾必须附：

```
时间盒：30 分钟内完成。只读我列出的文件，不要扩大探索范围。输出不超过 80 行。
接近时间盒时先给已有结论，不要继续深挖。
```

理由：无时间盒的梳理任务实测可跑 19 分钟且无法中断，成本不可控。

## 派单 prompt 的自包含清单

子 agent 看不到你的对话。每次派单至少带上：

- [ ] 角色简报（路径 B/C）或固定工具名（路径 A）
- [ ] 任务目标与边界
- [ ] 相关文件绝对路径
- [ ] 验收标准
- [ ] 已有产物的路径（spec / brief / tasks）
- [ ] 时间盒
- [ ] 产出写到哪（具体文件路径）
