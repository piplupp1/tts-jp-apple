---
doc_type: common
truth_mode: current-state
status: active
---

# Agent Facts 索引

本项目已验证的环境事实和踩坑结论，按主题分文件放在 `docs/common/facts/`。**只打开命中的那一篇**；拿不准就 `rg -n "关键词" docs/common/facts`。

跨项目通用的坑（xcodebuild 沙箱、模拟器、App Store、子 CLI 调用、zsh / docker 等）先看全局 skill `engineering-lessons`，这里只记本项目专有的。

| 遇到什么 | 读 |
|---|---|
| MLX 算子、Metal 内存、速度上限、声纹缓存、长句/短句尾音 | `docs/common/facts/mlx-and-audio.md` |
| Python 3.13、端口 `7790` / UDS、launchd、ffmpeg、tokenizer、SwiftBar | `docs/common/facts/runtime-and-service.md` |
| 用全局技能（dev-kit）时的占位符取值、本项目特殊规则 | `docs/common/facts/skill-notes.md` |

## 写法

- 一条一个 bullet：现象 → 原因 → 做法，结尾标 `（YYYY-MM-DD 实测）`。
- 只写验证过的；被证伪的旧条目直接改掉，不留矛盾。
- 换个项目也成立的，同时写进 `engineering-lessons`。
