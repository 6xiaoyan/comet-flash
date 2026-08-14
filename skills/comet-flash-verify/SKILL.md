---
name: comet-flash-verify
description: 轻量 Verify — 4 层验收模型。规模评估 → 分层验证 → 分支处理。缺失上游不阻塞。
---

# Comet Flash — Verify（验证与收尾）

## 输入

- 已提交的代码
- `openspec/changes/<name>/tasks.md`
- `openspec/changes/<name>/devs/` — DEV 任务书（如有）
- `openspec/changes/<name>/design.md` + Design Doc
- `openspec/changes/<name>/proposal.md`
- Plan 文件（如有，用于 base-ref 跨提交统计）

## 缺失上游的处理

- 无 tasks.md → 跳过任务逐项验收
- 无 design.md → 跳过设计一致性检查
- 无 proposal.md → 跳过需求覆盖检查
- 有多少产物就验多少维度

---

## Step 1: 规模评估

自动评估改动规模，决定验证深度：

| 条件 | 满足任一即 full |
|------|----------------|
| 任务数 > 3 | full |
| delta spec 能力数 > 1 | full |
| 变更文件数 > 4 | full |

如果有 plan 文件，用 base-ref 跨提交复核：

```bash
BASE_REF=$(grep '^base-ref:' <plan-file> | head -1 | sed 's/^base-ref: *//')
git diff --stat "$BASE_REF"...HEAD
```

如果提交区间超出轻量阈值，手动升级为 full。

**向用户报告评估结果**，用户可手动覆盖。

---

## Step 2: 4 层验收模型

验证前加载 Superpowers `verification-before-completion` 技能。

| 层级 | 检查什么 | 不检查什么 |
|------|---------|-----------|
| **L1 单元/契约** | 局部规则和接口行为正确 | 整体完成 |
| **L2 回归/构建/静态** | 没有破坏现有基线 | 用户认可 |
| **L3 运行时/UI** | 实际进程和可观察行为 | 正式外部集成 |
| **L4 用户验收** | 目标和边界获得确认 | 未包含范围自动完成 |

每层独立验证，上层通过不自动推断下层。

### 轻量验证（≤ 3 tasks, ≤ 4 files）

6 项检查：
1. tasks.md 全部 `[x]`
2. 改动文件与 tasks.md 描述一致（`git diff --stat` 对照）
3. 编译通过（执行项目构建命令）
4. 相关测试通过
5. 无明显安全问题
6. 代码审查（若审查模式非 `off`，加载 `requesting-code-review`）

通过标准：6 项全部 OK，无 CRITICAL 问题。

### 完整验证（超出轻量阈值）

加载 `openspec-verify-change` 技能。检查项：
1. tasks.md 全部完成
2. 实现符合 design.md 高层设计
3. 实现符合 Design Doc
4. 能力规格场景全部通过
5. proposal.md 目标已满足
6. delta spec 与 design doc 无矛盾
7. Design Doc 可定位

**Spec 漂移处理**（阻塞点）：若 delta spec 有内容但 design doc 未体现，暂停让用户选择：
- A: 在 design doc 追加 "Implementation Divergence" 节
- B: 回到 build 补充设计
- C: 确认偏差可接受

### 公司规则硬门禁（两种验证模式都必须运行）

**必须运行** `company-rules-check.py`：

```bash
python ~/.claude/skills/comet-flash/company-rules-check.py --format text
```

- 退出码 0 → 全部通过
- 退出码 1 → 有 block 违规 → **必须作为验证失败处理，进入 Step 3**
- 退出码 2 → 脚本出错 → 记录后继续

如果有 WARN 级别违规，记录在验证报告中说明接受理由。Block 违规在修复前不得通过验证。

---

## Step 3: 验证失败处理（阻塞点）

验证不通过时暂停展示：

```
失败项:
- [CRITICAL] <描述> — 必须修复
- [WARNING]  <描述> — 可接受偏差

选项:
- 「全部修复」→ 回到 build 阶段修复后重新验证
- 「逐项处理」→ CRITICAL 必须修，WARNING 可选择接受
```

**不确定严重程度时降级处理**：SUGGESTION < WARNING < CRITICAL。仅构建失败、测试失败、安全问题使用 CRITICAL。

---

## Step 4: 用户验收确认 L4（阻塞点）

L1/L2/L3 通过后（light 模式 L3 可跳过），展示验收摘要：

```
DEV 完成清单:
  DEV-001  [x] 完成  [x] 测试  [x] 非目标遵守
  DEV-002  [x] 完成  [x] 测试  [x] 非目标遵守

剩余风险和待确认项: <列出>
验证报告: docs/superpowers/reports/YYYY-MM-DD-<name>-verify.md

选项:
- 「确认通过，进入归档」
- 「指定修复项」→ 回到 build
- 「接受偏差并冻结」→ 记录偏差后继续
```

---

## Step 5: 分支处理（阻塞点）

加载 Superpowers `finishing-a-development-branch` 技能。

选项：
- 本地合并到主分支
- 推送并创建 PR
- 保持分支（稍后处理）

**等待用户选择后执行。**

---

## Step 6: 写入验证报告

**必须使用 Write 工具**创建 `docs/superpowers/reports/YYYY-MM-DD-<name>-verify.md`，内容覆盖：检查项结果、失败项、偏差记录、验收结论。文件写入磁盘后，**必须运行校验脚本**：

```bash
bash ~/.claude/skills/comet-flash/comet-flash-check.sh <name> verify
```

- 退出码 0 → 验证报告存在 → 输出完成信息
- 退出码 1 → 有 FAIL → 补写文件，**不得输出完成**

---

## 完成

```
Verify 完成 — 结论: pass / fail。

产物:
  docs/superpowers/reports/YYYY-MM-DD-<name>-verify.md

下一步（pass）:
  /comet-flash-archive <name>  归档

下一步（fail）:
  /comet-flash-build <name>  修复后重新验证
```
