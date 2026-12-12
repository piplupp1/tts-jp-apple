# 开发规范：需求确认 → 开发 → Review 两轮门禁

每次非平凡代码改动都按这份流程走。两条硬门禁：**开工前用户确认过需求**；**收尾前有「实施方 ≠ 审查方」的累计两轮指摘，且逐条处置完**。已经满足门禁的不要重复审。

**阶段归属**：阶段 0/1/3/4/5/6/6.5/7 一律由与用户对话的主智能体执行。派出去的子 CLI 只做阶段 2 的实施与验证，**不得自己调 review CLI**（会套娃）、不得自己写 brief 或处置表、不得 `git add` / commit。

## 适用范围

| 情况 | 走不走 |
|---|---|
| 新功能、修 bug、重构、跨层改动 | 走全流程 |
| 纯部署 / 发布（AGENTS.md Verification 里标为发布的命令） | 不走，按对应 runbook |
| 纯文档：仅措辞、链接、格式修正 | 不走，按 `docs/roles/doc-writer.md`。**新增 / 删除 / 改变规则语义不算纯文档**，按非平凡走 |
| 平凡改动（定义见下） | 不走，改完一两句说明；AGENTS.md 的验证与提交规则照常 |

**平凡改动**要同时满足全部：根因唯一、改法唯一、≤2 文件、≤30 行、不需要新测试、**且不改变运行行为，不涉及安全 / 权限 / 数据 schema / 协议 / 支付 / 并发**。典型：拼写、注释、import 顺序、一行纯样式。常量 / 配置值 / 功能开关即使只改一行，只要会改变运行行为就**不算**平凡。平凡的 UI 改动仍要按 `docs/runbooks/ui-style-confirmation.md` 确认样式。

拿不准算不算平凡 → 按非平凡走，或问用户。

**多任务计划（superpowers）**：单个需求走本流程。由 `writing-plans` 产出、拆成多个任务的计划（存 `docs/planned/<topic>-plan.md`），改走 `subagent-driven-development` / `executing-plans`：在 worktree 分支上允许逐任务 commit（不受阶段 2「review 前禁止 commit」约束），逐任务由当前对话的智能体审查（Claude Code 里是 Opus，agy 里是 agy 当前智能体）、最后一次跨平台审查（agy / WorkBuddy，按 `dev-workflow-review-cli.md`），两者合起来就满足本流程的两轮门禁；合并照常走 `worktree-mode` 的 PR。

## 阶段 0：开工前问用户（选型问题一次问完，不许分批）

**涉及用户能看到的改动时，先走 `docs/runbooks/ui-style-confirmation.md` 把样式单独问完，再问下面的选型问题**；样式问题不占这一轮的题数。

用 AskUserQuestion（在 T3 Code 里继续用弹框点选）把下面几题放在同一次提问里。**精简题数原则**：合并关联项、只把真正需要选择的题放进弹框；简单的「确认继续 / 是或否」（如阶段 1 brief 确认）用纯文本问（T3 Code × Antigravity 会为每道 `ask_question` 额外渲染一张空白的 `Other` 选填卡）。**除用户已明确指定外，开发与 Review 分工每次都要问，不能替用户默认选。**

1. **方案**：有 ≥2 个合理思路才出这题（Plan A / Plan B），每个 2–4 行写清做法、影响范围、风险；只有一个思路就省略。
2. **开发与 Review 分工**（合并实施方与 Review 方为 1 题，满足「实施方 ≠ 审查方」硬约束、避免「不适用」废选项；推荐项放第 1 个）：
   - **Antigravity (`agy`) 会话**：当前智能体自己改 → `WorkBuddy` 两轮 review（方式 B）/ 当前智能体自己改 → `Claude Code` 两轮 review（方式 B，调用前先探测额度）/ 派 `WorkBuddy` 改 → 当前智能体两轮 review（方式 A）。
   - **Claude Code 会话**：派 `WorkBuddy` 改 → 当前智能体两轮 review（方式 A）/ 派 `agy` 改（档位 Hydrogen / Neon / Orchestrator 另问，见 `subagent-cli`） → 当前智能体两轮 review（方式 A）/ 当前智能体自己改 → `WorkBuddy` 两轮 review（方式 B）/ 当前智能体自己改 → `agy` 两轮 review（方式 B）。
   - **WorkBuddy 会话**：当前智能体自己改 → `agy` 两轮 review（方式 B）/ 当前智能体自己改 → `Claude Code` 两轮 review（方式 B）/ 派 `agy` 改 → 当前智能体两轮 review（方式 A）。
   - 可选项、命令和当前可用模型见 `docs/runbooks/dev-workflow-review-cli.md`；调用前先 PONG 探测。
   - **硬约束：实施方与 review 方不得同家同模型**——实施方是 Claude 系列时不得选 Claude Code，实施方是 agy 时不得选 agy，实施方是 WorkBuddy 时不得选 WorkBuddy。同厂商同模型自审会架空「实施方 ≠ 审查方」的门禁。
3. **UI 改动追加一题**：要不要截图核对（模拟器 / 无头浏览器做不到的场景在选项里说明）。

选定的 review 方调不通（额度 / 未登录 / 无模型）时，把 CLI 的**原始输出**贴给用户，问是换另一家还是等恢复，**不要静默换**。

### 门禁的两种满足方式（不要重复 review）

门禁 = 实施方与审查方是两方 + 累计两轮指摘逐条处置。

- **方式 A：实施派给了子 CLI**（WorkBuddy / agy 写代码，编排方 review）。按全局 `subagent-cli` 技能第 4、5 步走：编排方第 1 轮 review 出指摘 → 子 CLI 第 2 轮解决指摘 → 编排方再 review 一次。**这已满足门禁，不要再调 review CLI 重复审。**
  - 证据 = `tmp/subagent-runs/<task-id>/` 的运行记录，加上编排方两轮 review 的结论（按阶段 5 的处置表格式落盘到 `tmp/specs/<task-id>-findings-r<N>.md`）。
  - 编排方第 1 轮就 0 指摘 → 按阶段 6 的提前收尾处理。
  - 子 CLI 两轮后仍有 Blocker/Major、改由编排方自己动手改完 → 这部分的实施方变成编排方自己，**必须按方式 B 补外部 review**。
- **方式 B：编排方自己写代码**。没有独立实施方，必须调阶段 0 选定的 review CLI 走完阶段 3–6。

## 阶段 1：需求 brief 落盘 + 用户确认

```bash
mkdir -p tmp/specs   # tmp/ 已在 .gitignore，brief 与 findings 都不提交
```

写到 `tmp/specs/<task-id>.md`。`task-id` 用简短英文，整个任务不变，同时用作 `scripts/ai/agent-claim.sh` 的 label。

```markdown
# 需求：<一句话目标>

task-id: <slug>
实施方: <workbuddy|agy|self>
Review 方: <workbuddy|claude|agy|方式A（编排方自审）>  # 方式 B 下不得与实施方同家同模型
区域: <AGENTS.md 里的区域，跨层用 + 连接，如 app+backend>
FILES: <相对仓库根路径，逗号分隔，目录以 / 结尾>

## 背景与现状
<问题现象 / 需求来源；已定位的根因，具体到 文件:行；命中的 docs/features、docs/roles 文档>

## 用户已确认的方案
<具体到改哪些文件、怎么改。被否掉的方案及原因也写一行>

## 已确认的样式（有用户可见改动时必填）
<用户逐条确认的样式：位置 / 尺寸间距 / 颜色 / 文案 / 交互动效 / 各状态；大改附原型页面名与截图路径>
自行决定的样式：<没问用户、自己定的项 + 理由；没有写「无」>

## 验收标准（每条都要可验证）
1. <行为 + 怎么验证>

## 明确不做（边界）
- <这次不碰的东西，防止越界和顺手重构>

## 工作边界（派给子 CLI 时必填）
- 只改 FILES 里的文件；禁止 git add / commit / push / stash / restore；禁止部署与发布脚本；完成后只报告 diff 与验证输出。
- 必读文档：<列出，子 CLI 看不到对话>

## 验证命令
门禁前（本地）：<构建 / 单测 / 静态检查 / 截图>
门禁后（发布类）：<AGENTS.md 里标为发布的命令，没有就写「无」>
```

brief 写完，把**关键取舍**（不是全文）念给用户确认，用户点头才开工。阶段 0 的选型问题一次问完，阶段 1 的 brief 确认是独立的一道门禁，不能省。用户的补充要求回写进 brief——reviewer 和子 CLI 都看不到对话。

## 阶段 2：开发

1. `bash scripts/ai/agent-claim.sh status` 先看谁在改什么，再逐区域 claim（跨层任务每个区域各 claim 一次）：
   `bash scripts/ai/agent-claim.sh claim <area> <task-id> "<一句话任务>"`（长任务每 30 分钟续期）。
2. 按 AGENTS.md 的最小读取路径读文档，按 brief 实施；派给子 CLI 时 brief 就是任务书。
3. 只跑 brief 里「门禁前」的验证命令，失败就修到通过。真机部署、重载生产、上传商店这类**发布动作一律放到门禁通过之后、commit 之前**（见阶段 6.5）。
4. 客户端 bug / 性能 / 调试任务下结论前先拉设备端日志（项目有对应脚本时，见 AGENTS.md Verification）；设备不可用就记录该限制后继续。要用模拟器等共享设备先 `bash scripts/ai/sim-lock.sh acquire <task-id> "<做什么>"`，用完立刻 `release`。
5. **review 前禁止 `git add` / commit**：暂存会让阶段 3 的 diff 变空。等阶段 6 门禁通过、阶段 6.5 发布验证也过了，再按 AGENTS.md「Git 与多智能体协作」第 3、5 条提交并 push 日常分支。
6. 中途放弃任务也要立刻 `agent-claim.sh release <area> <task-id>`，不要等 TTL 过期。

## 阶段 3：准备 review 包（方式 B 用；方式 A 由编排方自己读 diff）

reviewer 看不到对话，输入必须自包含。生成 `tmp/specs/<task-id>-review-r<N>.md`：

1. 阶段 1 的 brief 全文（有更新用最新版）。
2. 全仓状态与统计（**不带 pathspec**，让 reviewer 能看到越界改动和被删的测试）：
   `git status --porcelain` + `git diff HEAD --stat`。
3. 本次改动的完整 diff：`git diff HEAD -- <FILES 逗号换成空格>`（用 `HEAD` 才包含已暂存的部分）；新建的未跟踪文件直接附全文。
4. 实际跑过的「门禁前」验证命令 + 输出末尾原文（不许只写「通过」）。
5. 本轮审查角度：
   - 第 1 轮：是否满足每条验收标准；逻辑与边界；引用的类型 / 函数是否真实存在（有没有编造 API）；有没有改到 `FILES` 之外（对照第 2 项）；有没有删或弱化既有测试；有没有残留调试代码；是否符合 AGENTS.md 与相关 `docs/roles/*.md`；docs 是否需要同步。
   - 第 2 轮：**逐条复核第 1 轮处置表**（「修」的要看到 diff 或验证证据，「反驳」的依据是否成立）；回归风险；并发与状态；错误处理；性能；上一轮的修复有没有引入新问题；文档同步是否到位。

包生成后先自检：diff 段非空、条数与 `--stat` 对得上。**空包或残缺包直接判本轮无效**，不要拿去审。macOS `ARG_MAX` 约 1MB，diff 超过 ~2000 行时不要整包塞进 prompt：改成分文件多轮审，或只附 `--stat` 让 reviewer 自己 Read 文件（此时给 review CLI 的工具集临时加 `Bash`——`codebuddy` / `claude` 同——并在 prompt 里明写禁止任何写操作）。

## 阶段 4：调用 review CLI（只读）

完整命令、各家参数与 findings 落盘规则见 `docs/runbooks/dev-workflow-review-cli.md`（方式 A 不需要读）。

## 阶段 5：逐条处置指摘（修 or 反驳）

严重度定义沿用 skill `code-reviewer`（Blocker / Major / Minor）。每条指摘都要落进 findings 文件末尾**追加**的处置表：

| # | 严重度 | 指摘（文件:行） | 处置 | 依据 |
|---|---|---|---|---|

- **修**：改完重跑阶段 2 的门禁前验证命令。
- **反驳**：必须给证据——读到的代码 `文件:行`、实测输出原文、或 AGENTS.md / docs 里的约定原文。「我觉得没问题」「应该是可以的」不算反驳。**Blocker / Major 的反驳要让用户裁决**，不能自己判自己赢。
- **记为已知风险**：只用于 Minor，写进完成报告的 known risks。

补充规则：

- 指摘本身是错的、但暴露了另一个真问题 → 按真问题修，处置写「反驳+另修」。
- 小到不值得占一轮的（一处命名、一个漏掉的判空）可以自己直接改，但**仍要写进处置表**并标注「self-fix，不计 reviewer 轮次」；**Blocker / Major 不许走这条**。
- reviewer 声称「测试通过 / BUILD SUCCEEDED」不是证据，只信自己跑出来的结果。
- 不许为了让指摘消失而删测试、放宽断言、加兜底 `try/catch`、加兼容分支。

## 阶段 6：轮次门禁（累计两轮）

判定**只看严重度计数，不看 reviewer 的 verdict**：通过 = 0 Blocker 且 0 Major 且所有指摘都有处置。

- 第 1 轮有任何指摘（含只有 Minor）→ 处置完 **必须**跑第 2 轮，review 包带上第 1 轮的处置表，角度换成阶段 3 的第 2 组。
- 第 1 轮 0 指摘、且自查（把阶段 3 第 1 轮角度自己逐条过一遍）也干净 → 可以提前收尾，但完成报告里必须写明「第 1 轮 0 指摘，提前收尾」。
- 第 2 轮仍有 Blocker/Major → 继续修 + 第 3 轮。**第 3 轮起沿用第 2 轮的角度，并追加复核上一轮的处置表**。**第 4 轮仍有 Blocker/Major → 停下，把双方分歧贴给用户裁决**，不要无限空转。
- 门禁未通过前不许 commit、不许 push、不许部署。

## 阶段 6.5：门禁通过后、commit 前的发布类验证

门禁通过后才跑 AGENTS.md 要求的发布动作（真机部署、重载生产等）；被 `agent-claim.sh check` 拦下（exit 3）就先等对方释放。

**若这一步之后又改了代码，改动的部分必须重跑阶段 3–6（至少一轮）**，不要拿旧门禁给新代码放行。

## 阶段 7：完成报告

按 AGENTS.md 的 Completion Report 格式，额外加两行（有用户可见改动时再加一行**样式**：对照 brief「已确认的样式」逐条说明，并列出自行决定的项）：

- **分工**：实施方是谁、审查方是谁、门禁走方式 A 还是 B、各跑了几轮（中途换过后端就写清原因和 CLI 原始输出）；跨区域任务列出所有 claim 过的区域。
- **Review 门禁**：每轮 Blocker/Major/Minor 各几条、修了几条、反驳几条（各附一句依据）、self-fix 几条、已知风险几条；**并列出各轮 findings 文件路径 + 结论行原文**（findings 不提交，路径是用户抽查原始输出的唯一线索）。

收尾：逐区域 `bash scripts/ai/agent-claim.sh release <area> <task-id>`。`tmp/specs/` 下的 brief 和 findings 保留不删、也不提交。

## 硬性禁止

- 不许跳过阶段 0 直接开工（平凡改动除外）。
- 不许跳过样式确认：用户能看到的改动（含平凡改动）没按 `docs/runbooks/ui-style-confirmation.md` 问过用户就不许开工；开发中遇到 brief 没覆盖的样式决策点要停下来问。
- 不许自己既实施又自审然后宣称「已 review 通过」——方式 A 的前提是实施方为子 CLI，方式 B 必须调 review CLI，门禁只认落盘的原始输出。
- 不许把 review 包或 findings 提交进仓库。
- 不许在门禁未通过时 commit / push / 部署。
- 方式 A 已经审过两轮的，不许再调 review CLI 重复审一遍充数。
