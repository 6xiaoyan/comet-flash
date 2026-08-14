#!/usr/bin/env bash
# =============================================================================
# comet-flash-check.sh — Lightweight traceability artifact checker
# =============================================================================
# Usage:
#   bash comet-flash-check.sh <change-name> open
#   bash comet-flash-check.sh <change-name> design
#   bash comet-flash-check.sh <change-name> spec-pack
#   bash comet-flash-check.sh <change-name> build
#   bash comet-flash-check.sh <change-name> verify
#   bash comet-flash-check.sh <change-name> archive
#
# Exit code: 0 = all REQUIRED artifacts present, 1 = one or more FAIL
# =============================================================================

set -euo pipefail

CHANGE_NAME="${1:?Usage: comet-flash-check.sh <change-name> <phase>}"
PHASE="${2:?Usage: comet-flash-check.sh <change-name> <phase>}"

CHANGE_DIR="openspec/changes/${CHANGE_NAME}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

FAIL=0

required() {
    local path="$1"
    local label="$2"
    if [ -f "$path" ]; then
        echo -e "  ${GREEN}[OK]${NC} $label"
    else
        echo -e "  ${RED}[FAIL]${NC} $label — REQUIRED (expected: $path)"
        FAIL=1
    fi
}

recommended() {
    local path="$1"
    local label="$2"
    if [ -f "$path" ]; then
        echo -e "  ${GREEN}[OK]${NC} $label"
    else
        echo -e "  ${YELLOW}[WARN]${NC} $label — recommended but missing ($path)"
    fi
}

glob_exists() {
    local pattern="$1"
    local label="$2"
    # Use ls for portability (works in bash, Git Bash, zsh)
    local files
    files=$(ls $pattern 2>/dev/null || true)
    if [ -n "$files" ]; then
        echo -e "  ${GREEN}[OK]${NC} $label"
    else
        echo -e "  ${RED}[FAIL]${NC} $label — REQUIRED (no files matching: $pattern)"
        FAIL=1
    fi
}

echo ""
echo "=== Comet Flash Traceability Check ==="
echo "Change: $CHANGE_NAME"
echo "Phase:  $PHASE"
echo ""

case "$PHASE" in

open)
    echo "--- Open 阶段产物 ---"
    required   "$CHANGE_DIR/proposal.md"              "proposal.md"
    recommended "$CHANGE_DIR/prd.md"                   "prd.md (产品需求)"
    recommended "$CHANGE_DIR/requirements-mapping.md"  "requirements-mapping.md (需求→功能点映射)"
    ;;

design)
    echo "--- Design 阶段产物 ---"
    required   "$CHANGE_DIR/design.md"                 "design.md (高层设计摘要)"
    required   "$CHANGE_DIR/.comet/handoff/brainstorm-summary.md" "brainstorm-summary.md (检查点)"
    glob_exists "docs/superpowers/specs/"????-??-??"-*-design.md" "Design Doc (完整技术设计)"
    # delta spec is optional but noted
    recommended "$CHANGE_DIR/specs"                    "specs/ 目录 (delta spec，如有)"
    ;;

spec-pack)
    echo "--- Spec-Pack 阶段产物 ---"
    glob_exists "$CHANGE_DIR/specs/fsp-"*".md"         "FSP 功能规格包 (specs/fsp-*.md)"
    glob_exists "$CHANGE_DIR/devs/dev-"*"任务书.md"     "DEV 开发任务书 (devs/dev-*-任务书.md)"
    required   "$CHANGE_DIR/tasks.md"                  "tasks.md (DEV 执行索引)"
    ;;

build)
    echo "--- Build 阶段产物 ---"
    # Plan file (in docs/superpowers/plans/)
    glob_exists "docs/superpowers/plans/"????-??-??"-"*".md" "Plan 实施计划"
    # tasks.md 全部勾选
    if [ -f "$CHANGE_DIR/tasks.md" ]; then
        remaining=$(grep -c '\- \[ \]' "$CHANGE_DIR/tasks.md" 2>/dev/null || echo "0")
        if [ "$remaining" -eq 0 ]; then
            echo -e "  ${GREEN}[OK]${NC} tasks.md — 全部任务已完成 [x]"
        else
            echo -e "  ${RED}[FAIL]${NC} tasks.md — $remaining 个任务未完成"
            FAIL=1
        fi
    else
        echo -e "  ${YELLOW}[WARN]${NC} tasks.md 不存在 (无 DEV 索引，无法验证任务完成)"
    fi
    # 代码已提交
    if git diff --quiet 2>/dev/null && git diff --cached --quiet 2>/dev/null; then
        echo -e "  ${GREEN}[OK]${NC} 工作区干净（无未提交改动）"
    else
        echo -e "  ${RED}[FAIL]${NC} 存在未提交改动 — 请先提交"
        FAIL=1
    fi
    ;;

verify)
    echo "--- Verify 阶段产物 ---"
    glob_exists "docs/superpowers/reports/"????-??-??"-"*"-verify.md" "验证报告 (verify.md)"
    # dev 任务书的完成定义检查
    if ls "$CHANGE_DIR/devs/dev-"*"任务书.md" > /dev/null 2>&1; then
        echo -e "  ${GREEN}[OK]${NC} DEV 任务书: $(ls "$CHANGE_DIR/devs/dev-"*"任务书.md" 2>/dev/null | wc -l) 个"
    else
        echo -e "  ${YELLOW}[WARN]${NC} 无 DEV 任务书 (旧 change 兼容)"
    fi
    ;;

archive)
    echo "--- Archive 阶段产物 ---"
    if [ -d "openspec/changes/archive" ]; then
        archived=$(find "openspec/changes/archive" -maxdepth 1 -name "*${CHANGE_NAME}*" -type d 2>/dev/null | head -1)
        if [ -n "$archived" ]; then
            echo -e "  ${GREEN}[OK]${NC} 归档目录: $archived"
        else
            echo -e "  ${RED}[FAIL]${NC} 归档目录不存在 — 请先执行归档"
            FAIL=1
        fi
    else
        echo -e "  ${RED}[FAIL]${NC} openspec/changes/archive/ 目录不存在"
        FAIL=1
    fi
    ;;

*)
    echo "Unknown phase: $PHASE"
    echo "Valid phases: open | design | spec-pack | build | verify | archive"
    exit 2
    ;;

esac

echo ""
if [ "$FAIL" -eq 0 ]; then
    echo -e "${GREEN}ALL REQUIRED CHECKS PASSED${NC}"
    echo ""
    exit 0
else
    echo -e "${RED}ONE OR MORE CHECKS FAILED${NC}"
    echo "Fix the FAIL items above before proceeding to the next phase."
    echo ""
    exit 1
fi
