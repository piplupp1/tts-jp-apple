# scripts/ai — 多智能体守卫

都是只读本地状态或只写 git 公共目录（`.git/` 下，不进工作区、不进提交）的小脚本，给 hooks 和智能体调用。

| 脚本 | 用途 |
|---|---|
| `agent-claim.sh` | 登记「我在改哪个区域」；部署前 `check` 同区域有没有别人在改（exit 3 = 有） |
| `sim-lock.sh` | 模拟器 / 测试设备排队锁（exit 3 = 还在排队，重跑继续等） |
| `check-git-preflight.sh` | UserPromptSubmit hook：fetch 日常分支，报告当前分支是否落后 |
| `check-git-ready-to-edit.sh` | PreToolUse hook：编辑前提醒，不联网 |
| `check-git-completion.sh` | Stop hook：日常分支上只提醒；独立分支上没 push 就阻塞 |
| `lib/git-state.sh` | 共享函数；`AI_BASE_BRANCH` 是日常分支名 |

区域列表在 `agent-claim.sh` 的 `AREAS`，日常分支在 `lib/git-state.sh`；两者都可用环境变量覆盖。
