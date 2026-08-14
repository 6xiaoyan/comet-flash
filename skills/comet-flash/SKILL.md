---
name: comet-flash
description: 轻量 Comet 路由器 — 扫描产物，打印状态表，建议下一步。不做自动推进。
---

# Comet Flash — 路由器

文件系统即状态。本 skill 只做诊断，不自动推进、不写状态文件、不调用下一阶段。

## 执行：扫描当前项目

### Step 1: 获取活跃 change

运行 `openspec list --json`。若失败，提示用户运行 `openspec init`。

### Step 2: 对每个 change 扫描产物

检查以下文件是否存在，打印状态表：

```
change: <name>

  需求层:
  [x] proposal.md               — open 完成
  [x] prd.md                    — PRD 已冻结（如有）
  [x] requirements-mapping.md   — 需求映射完成（如有）

  设计层:
  [x] design.md                 — 高层设计摘要
  [x] Spec Design Doc           — 完整技术设计
  [x] brainstorm-summary.md     — brainstorming 检查点

  规格层:
  [x] specs/fsp-001-xxx.md      — FSP 功能规格包（N 个）
  [x] devs/dev-001-任务书.md    — DEV 开发任务书（M 个）
  [x] tasks.md                  — DEV 执行索引

  验证层:
  [x] verify-report.md          — 验证报告

  → 建议: /comet-flash-design <name>
```

### Step 3: 按缺失的第一个产物推荐

```
缺失 proposal → /comet-flash-open
有 proposal, 缺失 Design Doc → /comet-flash-design
有 Design Doc, 缺失 FSP → /comet-flash-spec-pack
有 tasks.md, 有未完成任务 → /comet-flash-build
全部完成, 未验证 → /comet-flash-verify
验证通过, 未归档 → /comet-flash-archive

无活跃 change → /comet-flash-open
```

## 路由表

| 用户意图 | 路由到 |
|---------|--------|
| 新需求 / 需求澄清 | `/comet-flash-open` |
| 技术设计 / 方案对比 | `/comet-flash-design` |
| FSP 归并 / DEV 拆分 | `/comet-flash-spec-pack` |
| 写代码 / 实现 | `/comet-flash-build` |
| 验证 / 质量检查 | `/comet-flash-verify` |
| 归档 | `/comet-flash-archive` |
| 修 Bug | `/comet-flash-hotfix` |
| 小改动 / 文案 | `/comet-flash-tweak` |

## 核心原则

1. **文件系统即状态** — 不写 `.comet.yaml`，不记录 phase
2. **只诊断不推动** — 输出建议，等用户指令
3. **不支持默认创建** — 缺失产物时不自动补
4. **不拦截** — 用户跳阶段时提醒但不阻止
