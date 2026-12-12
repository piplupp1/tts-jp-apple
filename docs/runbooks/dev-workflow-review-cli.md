# 开发规范附：阶段 4 review CLI 调用

`docs/runbooks/dev-workflow.md` 阶段 4 的完整命令与落盘规则；只在要调 review CLI（方式 B）时读。

## 阶段 4：调用 review CLI（只读）

下面几条命令都在仓库根目录跑，用 Bash 的 `run_in_background: true`，等完成通知，不要轮询。**输出必须重定向落盘**——落盘的原始输出是门禁唯一的证据来源。命令里的 `r1` 按轮次替换成 `r2` / `r3`，不要拿第 1 轮的包重审一遍当作第 2 轮。

**WorkBuddy（deepseek-v4.1-flash, high, 600K）**

```bash
cd "$(git rev-parse --show-toplevel)" && env -i HOME="$HOME" PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin" TERM=xterm-256color \
  codebuddy -p "$(cat tmp/specs/<task-id>-review-r1.md)

只读审查。禁止修改任何文件、禁止 git 写操作、禁止调用其它 CLI。
输出格式：Blocker / Major / Minor / 结论(通过|不通过)。
每条指摘给 文件:行 + 问题 + 期望改法；某一级没有就写「无」。不要复述原文。" \
  --model deepseek-v4.1-flash --effort high --autocompact 600k \
  --tools Read,Grep,Glob --output-format text --port <空闲端口> </dev/null \
  > tmp/specs/<task-id>-findings-r1.md 2>&1
```

`env -i` 与 `--port` 不是洁癖：**在 WorkBuddy App 会话里直接跑 `codebuddy -p` 会撞 `EADDRINUSE 127.0.0.1:64358`，换个端口又报 `Authentication required`**（App 注入的环境破坏了 CLI 的认证路径，见 skill `engineering-lessons` 的 `references/ai-clis.md`）。普通终端里可以省掉 `env -i`，`--port` 被占就换一个号（多智能体并发时各用各的）。命令跑不起来先按这条排查，别直接当成「未登录/额度用尽」丢给用户。

`--tools Read,Grep,Glob` 是硬只读边界（拿不到 Edit/Write/Bash）：WorkBuddy 已实测；Claude Code 额度恢复后同属这一档（按 `--help` 与 codebuddy 类比推断，未实测）。

**Claude Code（opus, medium, 只读工具集）**

```bash
cd "$(git rev-parse --show-toplevel)" && claude -p "$(cat tmp/specs/<task-id>-review-r1.md)

只读审查。禁止修改任何文件、禁止 git 写操作、禁止调用其它 CLI。
输出格式：Blocker / Major / Minor / 结论(通过|不通过)。
每条指摘给 文件:行 + 问题 + 期望改法；某一级没有就写「无」。不要复述原文。" \
  --model opus --effort medium --tools Read,Grep,Glob \
  --output-format text --permission-mode dontAsk </dev/null \
  > tmp/specs/<task-id>-findings-r1.md 2>&1
```

`--tools Read,Grep,Glob` 同样是硬只读边界（未实测）。订阅账号是账号级周额度，调用前先 `claude -p "只回复 PONG"` 探测。

这条命令通常在 Claude Code 自己的 Bash 里执行，会继承 `CLAUDECODE` / `CLAUDE_CODE_*` / `ANTHROPIC_*` 一类变量，也可能撞上嵌套启动限制——失败时表现为非额度类报错。**报嵌套 / 认证 / 端口类错误时，先用 `env -i HOME="$HOME" PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin" TERM=xterm-256color` 复跑一次再判断**，不要直接当成「额度还没恢复」；首次跑通后把结论回写到 `engineering-lessons`。额度确实没恢复时，按阶段 0 的规则贴原始输出问用户，不要静默换家。

**agy（gemini-4-neon-medium，`/review` 技能）**

```bash
cd "$(git rev-parse --show-toplevel)" && agy --mode plan --model gemini-4-neon-medium --print-timeout 30m \
  --print "/review tmp/specs/<task-id>-review-r1.md" \
  > tmp/specs/<task-id>-findings-r1.md 2>&1
```

`/review` 是全局技能 `review`（dev-kit 用 `install.sh` 链接到 `~/.agents/skills/review`）注册的 slash 命令，审查协议（只读、三级分节、`文件:行`、不复述原文）都写在技能里，所以命令里不用再重复那段自然语言。**全局没装这个技能，`/review` 就退化成会被吞掉的未知命令**（先跑 dev-kit 的 `install.sh`）。agy 没有工具白名单开关，只读靠 `--mode plan` + 技能铁律；`--print` 必须放在命令最后（它会吞掉紧跟其后的 token），`--print-timeout` 必须带单位（`30m` / `0`）。

**每轮 findings 落盘后，在文件开头补一段元信息**（不许编辑 reviewer 的原始输出，只能追加）：命令、模型、时间、review 包路径、退出码。然后校验四条：退出码 0、文件非空、含「结论」行、**含 Blocker / Major / Minor 三级分节**。任一条不满足 → **本轮无效，重跑，不计入轮次，绝不能当成「0 指摘」**。CLI 报错（`EADDRINUSE`、额度用尽、模型名不存在）同理，按阶段 0 的规则贴原始输出问用户。「结论(通过|不通过)」只用来判断输出是否完整，不参与门禁判定（判定只看严重度计数，见阶段 6）。
