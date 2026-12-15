# 更新日志

## 1.4.0

- 判定阈值改为**按项目档位伸缩**：先定项目档位（微型 / 小型 / 中型 / 大型，按源文件数与模块数），再套对应的简单 / 复杂文件数阈值
- 判定行新增「项目档位」字段；示例、回归用例与汇报模板同步
- 先例库补「档位边界」用例（同一需求在不同项目档位下的判定）

## 1.3.0

- 产物目录持久化：`ARTIFACT_DIR` 默认改为 `~/.dsh/demand-pipeline-runs/`，可用 `DSH_PIPELINE_ARTIFACT_DIR` 覆盖，不再放在 `$TMPDIR` 随系统清理丢失
- 新增 `scripts/sync-skill.sh`：幂等同步 skill 到 `~/.dsh/skills/demand-pipeline`，可反复执行
- 新增 `docs/UPGRADE.md`：DSH 升级检查清单（engines、被跳过的 bundle、验收、依赖的 API 与工具配置）
- README 安装与更新说明改用同步脚本

## 1.2.1

- 修正 skill 安装/更新命令：`cp -r skill ~/.dsh/skills/demand-pipeline` 在目标目录已存在时会嵌套成 `demand-pipeline/skill/`，改为 `cp -R skill/. ~/.dsh/skills/demand-pipeline/`，并显式 `mkdir -p` 目标目录

## 1.2.0

适配 DSH 0.3.0-rc.2，并修掉上一轮审核指出的问题：

- 判定改为两段式：先过风险门（定性），再看工作量（定量），修复「4 个同模块文件、肉眼可验收」无法定档的空档
- 新增「纯机械替换例外」，与先例库例 18 对齐，消除规则与先例互相矛盾
- 先例库补 7 条回归用例；判定规则改动后必须逐条重跑
- 变更清单取证改为三路：`git status --porcelain` + `git diff HEAD --stat` + 开工基线对比
  （原 `git diff --stat` 会漏掉已暂存的本次改动、混入用户原有的未暂存改动）
- ARTIFACT_DIR 加随机后缀避免同秒撞名；新增 `STATE.md` 记录阶段、在跑 agent、已完成验收项，供压缩恢复后继续
- `package.json` 声明 `engines.dsh: ^0.3.0-rc.2`

## 1.1.0

- 新增「四、上下文旅程」章节：区分全新 / 有上下文 / 已压缩三种状态，决定摸底方式
- 有上下文时改为**萃取 + 验证**（带置信度的 brief），而不是从零重扫
- 动手前强制跑 `git status` + `git diff --stat` 确认代码现状，禁止凭记忆下结论
- 新增冲突裁决顺序：代码 > 产物文件 > 对话记忆
- 反模式新增三条：凭记忆判断现状、有上下文仍重扫、冲突时相信记忆

## 1.0.0

首个稳定版，核心能力定稿。

- **判定**：三档（简单 / 中等 / 复杂），三个结构化问题定档（改几个文件、有无契约变更、怎么验证），5 条风险门一票否决，配 18 个判定先例与 3 条易错边界
- **项目认知**：三层传递链（`pm-recon.md` → `project-brief.md` → 开发），解决子 agent 各自重新摸项目的问题
- **角色**：5 个 agent preset，技术负责人硬只读（无 write/edit/bash），派单用固定 `agentPreset` 工具实例
- **结构**：skill 拆为主控 + `references/`（角色、能力、失败、模板、示例、安全），按需加载
- **安全**：危险操作清单、`write_scope` 约束、PM 自我证明、证据强度分级

## 0.9.0

- 新增 `references/safety.md`：10 类危险操作先问用户、清理禁区、`write_scope` 约束、PM 自我证明、证据强度分级
- Step 5 五项必查增至六项，加入危险操作检查

## 0.8.0

- 新增 `references/decision-examples.md`：15 个判定先例 + 3 个反例 + 3 条易错边界
- 判定明确"文件数多 ≠ 复杂"、"关键词 ≠ 规模"、"参数去哪决定契约性质"

## 0.7.0

- skill 拆分为 `SKILL.md` 主控 + `references/`：roles、capabilities、failures、templates
- 新增资源索引表，按需加载而非一次全读
- 主流程改为表格化，Step 5 明确六项必查

## 0.6.0

- 新增「项目认知」章节与三层传递链
- 摸底够用标准、认知漂移检查、brief 缺失与不符两种失败情形
- PM 侦察预算从 3 个文件放宽到 10 个（元信息优先）
- 四个子角色 persona 同步

## 0.5.0

- 判定从二档改为三档，中等档强制变更清单与真实验证输出
- 新增 5 条风险门、用户改档规则、复杂档判定校准环节

## 0.4.0

- PM persona 改为开场协议
- 新增需求延续判定与"累积效应"规则
- 派单强制时间盒

## 0.3.0

- 补全插件页显示资源：图标、中英双语 locale、详情页、640×300 特征图

## 0.2.0

- 角色派单改为四个固定 `agentPreset` 工具实例，修复 `allowedAgentPresets` 可省略导致子 agent 继承父 preset 的缺陷
- 技术负责人改为无 shell，只做静态审查
- 开启中断能力，补失败矩阵

## 0.1.0

- 首个版本：5 个 agent preset + 流程 skill
