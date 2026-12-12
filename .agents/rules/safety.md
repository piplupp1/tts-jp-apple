---
trigger: always_on
---

# Security & Destructive Operations Guardrails

## 1. 执行与权限

- **常规操作直接执行（免确认）**：代码阅读、检索、新建与编辑文件；常规 Git（`status` / `add <路径>` / `commit` / `log` / `diff` / `fetch` / `rebase`）；构建、测试与本地验证（`AGENTS.md` Verification 里列出的命令）。
- **必须先向用户说明目标与原因并获得确认**：
  - 文件与目录删除（`rm`、`rm -rf`、`trash`、`git clean`）；
  - 不可逆覆盖与回退（`git reset --hard`、`git restore .`、强推）；
  - 数据与卷销毁（`docker compose down -v`、`docker volume rm`、`docker system prune`）——默认禁止，必须用户专门确认；
  - 「等于发布到生产」的命令（`AGENTS.md` Verification 里标注的那类），只在门禁通过后执行。

## 2. 严禁

- 无约束的递归删除（`rm -rf /`、在根目录或上级目录 `rm -rf *`）。
- 删除共享数据库 / 缓存卷：数据持久化必须跨所有开发与测试会话保留。
- 输出、记录或泄露 `.env`、`.env.*`、私钥、cookie 等凭据文件的原始内容。
- 让测试工具（reset / truncate 类接口）连到非一次性数据库：必须校验库名、主机、端口。

## 3. 约定

- 临时文件放仓库 `tmp/` 或 `/tmp`，不放进产品源码目录。
- 删除大目录前先确认没人在用：skill `pre-deletion-usage-audit`。
