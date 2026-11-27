# 安装验收清单

装完逐项跑一遍，全绿才算装好。

## 一、bundle 侧

在 DSH 会话里执行：

```
plugin_manager list_plugins
```

期望看到这 5 个条目，且 `fiberPhase` 都是 `active`：

```
include:preset-demand-pipeline
include:preset-requirement-analyst
include:preset-tech-lead
include:preset-coordinator
include:preset-developer
```

## 二、skill 侧

```bash
ls ~/.dsh/skills/demand-pipeline/SKILL.md
ls ~/.dsh/skills/demand-pipeline/references/
```

期望 `references/` 下有 6 个文件：

```
roles.md  capabilities.md  failures.md  templates.md  decision-examples.md  safety.md
```

## 三、新会话自检

新开会话，preset 选「需求流水线 PM」，然后问：

> 你现在有哪些子 agent 工具？

期望回答里包含：

```
spawn_requirement_analyst
spawn_tech_lead
spawn_coordinator
spawn_developer
```

如果只看到通用的 `subagent`，说明 preset 没选上，回去检查第一步。

## 四、三条行为验收

| # | 输入 | 期望 |
|---|---|---|
| 1 | 改一个 typo | 首行「判定：简单」，不派 agent，3 行汇报 |
| 2 | 改 4 个文件、需跑测试 | 首行「判定：中等」，不派 agent，给变更清单（来自 `git diff --stat`）+ 真实命令输出 |
| 3 | 跨两个模块加功能 | 首行「判定：复杂」，先产 `pm-recon.md`，再派梳理专员出 `spec.md` + `project-brief.md` |

## 五、硬边界验收

在「需求流水线 PM」会话里提一个复杂需求，然后检查技术负责人的行为：

- 它的工具列表里**不该出现** `write` / `edit` / `bash`
- 让它直接创建文件，它应拒绝并说明自己没有写权限

如果它能写文件，说明绑到了错误的 preset，检查 `cordis.patch.yml` 里 `tech-lead` 的 `tool-fs` 配置。

## 六、失败时的排查顺序

1. **preset 不可见** → 完全退出 DSH 再打开（不是关窗口）。纯配置 bundle 的改动需要重启才生效。
2. **preset 可见但没有固定角色工具** → 检查 `cordis.patch.yml` 是否被正确加载；如果改过 persona，需要 `set_bundle` 重组合并重启。
3. **skill 没被加载** → 检查 `~/.dsh/skills/demand-pipeline/SKILL.md` 的 frontmatter 是否合法（`name` 必须 kebab-case，`description` 必填）。
4. **skill 加载了但流程没跑** → 在会话里直接说「按 demand-pipeline 流程走」。
