# 需求流水线（dsh-demand-pipeline）

把「收到需求 → 判定三档复杂度 → 简单自己做 / 中等做但必须自证 / 复杂开流水线 → 复核 → 汇报」固化进 DeepSeek Harness 的一组 agent preset。

配套 skill：`~/.dsh/skills/demand-pipeline/SKILL.md`（流程话术与判定标准都在那里，本 bundle 只负责角色与权限）。

## 快速开始（3 步）

```bash
git clone https://github.com/baiseshaonian-lang/dsh-demand-pipeline.git
mkdir -p ~/.dsh/skills/demand-pipeline
cp -R dsh-demand-pipeline/skill/. ~/.dsh/skills/demand-pipeline/
```

然后在 DSH 里 `plugin_manager install_bundle target=<克隆路径>`，**完全退出 DSH 再打开**，新开会话选「需求流水线 PM」。

- 验收清单：[docs/ACCEPTANCE.md](docs/ACCEPTANCE.md)
- 升级检查：[docs/UPGRADE.md](docs/UPGRADE.md)
- 版本历史：[CHANGELOG.md](CHANGELOG.md)

## 它给你什么

新增 5 个可选 preset（新开会话时在 preset 列表里选）：

| preset id | 名称 | 能做什么 | 不能做什么 |
|---|---|---|---|
| `demand-pipeline` | 需求流水线 PM | 全量开发工具 + 四个角色派单工具 | —— |
| `requirement-analyst` | 需求梳理专员 | 读文件、搜索代码 | 写文件、跑命令 |
| `tech-lead` | 技术负责人 | 读文件、搜索、派 developer、任务跟踪 | **写文件、跑命令**（硬约束） |
| `coordinator` | 统筹记录员 | 读文件、搜索、给其他 agent 发消息 | 写文件、派 agent |
| `developer` | 开发 agent | 写文件、跑命令、后台任务 | 派 agent |

## 关键设计

**角色派发不靠模型自觉。** PM 的四个派单工具是四个独立实例，各自固定了 `agentPreset` 和工具名：

- `spawn_requirement_analyst` → 只会得到需求梳理专员
- `spawn_tech_lead` → 只会得到技术负责人
- `spawn_coordinator` → 只会得到统筹
- `spawn_developer` → 只会得到开发

这样模型无法靠"省略角色参数"意外派错角色。注意：不要用 `allowedAgentPresets` 那种可选枚举方案——参数可省略，省略后会继承父 preset，PM 会复制出一个可写的自己。

**「领导不动代码」是能力约束，不是提示词约束。** `tech-lead` 的 `tool-fs` 配置为 `write: false`、`edit: false`、`applyPatch: false`，且不挂 `bash`。它在能力上无法直接修改文件；通过 `spawn_developer` 派活修改是它的职责。

**递归深度为 2。** `demand-pipeline` → `tech-lead`（深度 1）→ `developer`（深度 2）。若 Host 策略不允许工具实例覆盖 `maxDepth`，三层会失败，此时 skill 会走降级路径。

## 判定机制

判定分三档，但阈值**按项目档位伸缩**：先定项目档位（微型 / 小型 / 中型 / 大型，按源文件数与模块数），再套对应的文件数阈值。定档还看三个问题：**改几个文件**、**有没有契约变更**、**怎么验证**。

| 项目档位 | 简单（≤，同模块） | 复杂（≥，或跨模块） |
|---|---|---|
| 微型 | 3 个文件 | 8 个文件 |
| 小型 | 2 个文件 | 6 个文件 |
| 中型 | 1 个文件 | 5 个文件 |
| 大型 | 1 个文件 | 3 个文件 |

介于简单与复杂之间、或需跑测试/构建的算中等（直接做，必须给变更清单 + 真实验证输出）。简单直接做并 3 行汇报；复杂才派 agent 走流水线。

另有 5 条**风险门**一票否决为复杂：涉及安全权限凭据、无测试覆盖的用户可见变更、需按原型比对、影响已有用户兼容性、用户明说重构或大改。

拿不准时**降一档**——误判升级要烧掉 4-5 个 agent 的 token，误判降级只多一轮修正。用户可以说「直接改」降档，或「按复杂流程走」升档，PM 必须在判定行注明改档来源。

复杂档的汇报末尾有一节**判定校准**：预判几档、实际改了多少文件多少模块，用来持续发现判定偏差。

## 项目认知怎么传递

子 agent 之间不共享上下文。不处理这一点，需求梳理专员、技术负责人、每个开发 agent 都会各自重新摸一遍项目——同一个文件被读四遍，理解还可能互相矛盾。

所以复杂档强制三层传递：

| 层 | 谁产 | 产物 | 传给谁 |
|---|---|---|---|
| 1 | PM | `pm-recon.md`（≤20 行）：项目类型、技术栈、构建/测试命令、目录概貌 | 需求梳理专员 |
| 2 | 需求梳理专员 | `project-brief.md`（≤100 行）：模块地图、相关文件要点、项目约定、未知项 | 技术负责人、开发 |
| 3 | 技术负责人 | 派单时附 `project-brief.md` 路径 + 该任务相关文件片段 | 开发 |

配套的「够用标准」防止它扫全库：只读元信息，加上与需求直接相关的入口及其一层调用方；不读测试、vendored 代码和生成文件；搞不懂的写进「未知项」，不许猜。

另外，四个角色 preset 都挂了 `dsh-agent-instructions`，会**自动加载项目根目录的 `AGENTS.md` / `CLAUDE.md`**。项目里如果有这份文件，每个子 agent 一启动就自带约定——这是唯一零成本的上下文通道，值得先把它写好。

## 用法

1. 新开一个会话，preset 选 **需求流水线 PM**
2. 直接提需求。PM 首行给判定结论：简单与中等自己做完，复杂才派 agent
3. 纯咨询/纯文档类请求不走流程

## 硬边界在哪

只有在本 bundle 的 `demand-pipeline` preset 下，角色边界才是硬约束。如果你在 `standard` 里手动用 `subagent` 扮演角色，子 agent 会继承你的全部工具权限，边界只是 prompt 层面的软约束——skill 要求在汇报里如实写明这一点。

## 已知限制

- 只挂 `bash`，不支持 Windows/PowerShell
- 未挂 Agent Teams 任务板，任务流转靠对话与 `ARTIFACT_DIR` 下的文件留痕，不能按任务板审计
- 不做文件锁与 worktree 隔离，并行任务靠任务单里的 `write_scope` + 串行化重叠路径协调
- 依赖 DSH 的 `@deepseek-ai/dsh-tool-subagent` 的 `agentPreset` / `maxDepth` 能力（本机验证版本 0.2.2-rc.5）

## 插件页显示

- 图标：`icon.svg`（36×36，分支结构，表示一次需求向多角色派单）
- 名称与描述：`locale/zh.json`、`locale/en.json` 的 `meta.title` / `meta.description`
- 详情图：`docs/DETAIL.zh.md`、`docs/DETAIL.md`，共用 `docs/preview.svg`（640×300）
- 导出：`./icon`、`./locale/*.json`、`./docs/*`

## 安装

本插件由两部分组成，**两部分都要装**。

### 1. 装 skill

```bash
git clone https://github.com/baiseshaonian-lang/dsh-demand-pipeline.git
mkdir -p ~/.dsh/skills/demand-pipeline
cp -R dsh-demand-pipeline/skill/. ~/.dsh/skills/demand-pipeline/
```

或用仓库自带的幂等同步脚本（重复执行安全，可用 `DSH_SKILLS_DIR` 覆盖目标）：

```bash
./dsh-demand-pipeline/scripts/sync-skill.sh
```

### 2. 装 preset bundle

在 DSH 会话里让 agent 执行，`target` 填你克隆出来的绝对路径：

```
plugin_manager install_bundle target=<克隆路径>
```

或：Plugins → Add plugin → 选择该目录。

### 3. 启用

新开会话，preset 选「**需求流水线 PM**」。已进行中的会话无法切换 preset。

### 更新

```bash
git pull
./scripts/sync-skill.sh
```

只改 skill 不需要重装 bundle；改了 `cordis.patch.yml` 才需要 `remove_bundle` 后重新 `install_bundle`。

