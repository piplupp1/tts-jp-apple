Read and follow `AGENTS.md`.

写代码、修 bug、开发功能时，先按 `subagent-cli` 技能（全局技能）分级：很简单的直接改；稍复杂的先给方案，并且每次都问用户选执行方（子 CLI 或 Claude 直接改）。子 CLI 只负责实施，Claude 只 review。非平凡改动另按 `docs/runbooks/dev-workflow.md` 走门禁：「子 CLI 实施 + Claude review 两轮」就是门禁的**方式 A**，不要再调 review CLI 重复审；只有 Claude 自己动手写代码（方式 B）时，才在阶段 0 同一批提问里加问 review 方并跑两轮——**实施方与 review 方不得同家同模型**。review 方的命令与当前可用模型见 `docs/runbooks/dev-workflow-review-cli.md`，调不通时不自动换，把 CLI 原始输出贴给用户再问。从排查问题转为动手修复时，也要先分级。Claude 自己做时，可以自行判断派 Sonnet 子 agent 做实现片段、读码、写脚本验证，以减少上下文占用，不用问用户；`writing-plans` 产出的多任务计划走 superpowers 的 `subagent-driven-development`。
