---
name: comet-flash-archive
description: 轻量 Archive — 产物完整性检查 → 合并 spec → 归档。不阻塞，但确认后才执行。
---

# Comet Flash — Archive（归档）

## 输入

- `openspec/changes/<name>/` 目录下所有产物
- `openspec/changes/<name>/verify-report.md`（或 docs 下的验证报告）

## 前置

- 验证已完成（建议但非强制）
- 分支已处理（建议但非强制）

---

## Step 1: 产物完整性检查

归档前确认以下产物齐全（若存在则必须完整）：

| 产物 | 缺失处理 |
|------|---------|
| `proposal.md` | WARNING — 建议补 |
| `prd.md` | 若 spec-pack 方法则必须，缺失阻止 |
| `requirements-mapping.md` | 若使用 spec-pack 方法则必须 |
| `design.md` | WARNING |
| Design Doc | WARNING |
| `tasks.md` | WARNING |
| FSP (`specs/fsp-*.md`) | 若 spec-pack 已产出则 WARNING |
| DEV (`devs/dev-*.md`) | 若 spec-pack 已产出则 WARNING |
| `verify-report.md` | WARNING — 建议补 |
| 评测档案 (`evaluation/`) | 如已启用则 WARNING |

若有阻止项，告知用户补齐后再归档。

---

## Step 2: 归档前最终确认（阻塞点）

展示摘要并等待用户确认：

```
Change: <change-name>
验证结论: <pass / 未验证>
分支状态: <已处理 / 未处理>

不可逆动作:
- 按 OpenSpec delta 语义合并主 spec
- 标注 Design Doc / Plan 归档状态
- 移动 change 到 openspec/changes/archive/<date>-<name>/

选项:
- 「确认归档」→ 立即执行
- 「需要调整」→ 暂停，等待用户后续再次调用
- 「暂不归档」→ 保留当前状态
```

**只有「确认归档」才继续。**

---

## Step 3: 执行归档（必须实际执行，不得只描述）

1. 如有 delta spec，运行 `openspec archive <change-name>` 合并主 spec
2. 用 **Edit 工具**在 Design Doc 和 Plan 文件的 frontmatter 中追加：
   ```yaml
   archived-with: openspec/changes/archive/<date>-<name>/
   status: archived
   ```
3. 用 bash 移动目录：`mv openspec/changes/<name> openspec/changes/archive/YYYY-MM-DD-<name>/`
4. 提交：`git add -A && git commit -m "chore: archive <change-name>"`

**以上每步必须实际执行。**

---

## Step 4: 运行产物校验脚本

归档执行完毕后，**必须运行校验脚本**确认归档目录存在：

```bash
bash ~/.claude/skills/comet-flash/comet-flash-check.sh <name> archive
```

- 退出码 0 → 归档目录存在 → 输出完成信息
- 退出码 1 → 归档未完成 → 回到 Step 3 重新执行，**不得输出完成**

---

## 完成

```
Archive 完成 — <change-name> 已移至 archive/。

流程结束。新需求用 /comet-flash-open 开启。
```
