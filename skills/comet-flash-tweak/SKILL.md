---
name: comet-flash-tweak
description: 轻量 Tweak — 文案/配置/文档小改。跳过 design、spec-pack 和完整 plan。open → build → verify → archive。
---

# Comet Flash — Tweak（微调）

## 适用条件（全部满足）

1. 不新增 capability
2. 不改变架构
3. 不涉及接口变化
4. 建议 ≤ 5 个文件

## 流程

```
open（精简版）→ build（轻量）→ verify（轻量）→ archive
```

---

## Step 1: 精简 Open

- 一句话描述改动
- **Change 名称确认**：展示推荐的 kebab-case 名称，等待用户确认。

用户确认名称后，**必须使用 Write 工具**创建以下文件：
- `openspec/changes/<name>/proposal.md` — 精简格式
- `openspec/changes/<name>/design.md` — 简短说明（无需方案对比）
- `openspec/changes/<name>/tasks.md` — ≤ 3 个任务

**三个文件全部写入磁盘后，必须用 Glob 验证**：

```
Glob: openspec/changes/<name>/proposal.md
Glob: openspec/changes/<name>/design.md
Glob: openspec/changes/<name>/tasks.md
```

三个文件全部存在后，进入 Step 2。缺失任一回到写文件步骤补写。

---

## Step 2: Lightweight Build

默认 `direct` 模式。

按 tasks.md 逐任务执行：
- 修改目标文件
- 运行测试确认
- 更新 tasks.md `[x]`
- `git commit`：`chore: <描述>` 或 `docs: <描述>`

**异常调试**：出现失败必须加载 `systematic-debugging` 技能。

---

## Step 3: Lightweight Verify

加载 `comet-flash-verify` 技能。必须保持轻量验证条件（≤ 3 tasks, ≤ 4 files, 无 delta spec, 无新 capability）。超过条件 → 升级。

---

## Step 4: Archive

加载 `comet-flash-archive` 技能。归档前确认。

---

## 升级条件（满足任一 → 升级为完整流程）

| 条件 | 说明 |
|------|------|
| 改动涉及 5+ 文件 | 超出小改动范围 |
| 多模块协调修改 | 跨组件协调 |
| 需要新增测试 5+ | 复杂度上升 |
| 配置项新增或删除 | 非值修改 |
| 需要新增 capability | 超出局部优化 |
| 需要 delta spec | 影响已有规格 |

触发升级条件时**暂停等待用户确认**。不强制——用户决定。

如果升级：按完整流程补充 Design Doc（`/comet-flash-design` → 继续 build）。
