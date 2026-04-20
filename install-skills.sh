#!/bin/bash
# =============================================================================
# install-skills.sh
# 安裝 Claude Code Skills & Commands
#
# 前置條件：
#   1. 已執行 install-cli.sh
#   2. 已執行 `claude` 完成登入
#   3. 已執行 `codex login` 完成登入
#
# 使用方式：
#   chmod +x install-skills.sh
#   ./install-skills.sh
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── 顏色輸出 ──────────────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC}  $1"; }
success() { echo -e "${GREEN}[OK]${NC}    $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# ── 前置條件檢查 ──────────────────────────────────────────────────
check_prerequisites() {
    info "檢查前置條件..."

    command -v node &>/dev/null  || error "找不到 Node.js，請先執行 install-cli.sh"
    command -v npm  &>/dev/null  || error "找不到 npm，請先執行 install-cli.sh"
    command -v claude &>/dev/null || error "找不到 Claude Code，請先執行 install-cli.sh"
    command -v git &>/dev/null   || error "找不到 Git，請安裝 Git 後再試"

    success "前置條件檢查通過"
}

# ── 印出標題 ──────────────────────────────────────────────────────
print_header() {
    echo ""
    echo "=============================================="
    echo "  Skills & Commands Installer"
    echo "=============================================="
    echo "  來源目錄：$SCRIPT_DIR"
    echo "  目標目錄：~/.claude/"
    echo "=============================================="
    echo ""
}

# ── Step 1：複製自訂 Commands ─────────────────────────────────────
install_custom_commands() {
    echo ""
    info "[1/3] 安裝自訂 Commands..."

    mkdir -p ~/.claude/commands

    # last-word（context 收尾工具，最重要）
    if [ -f "$SCRIPT_DIR/claude/commands/last-word.md" ]; then
        cp "$SCRIPT_DIR/claude/commands/last-word.md" ~/.claude/commands/
        success "  /last-word 安裝完成"
    else
        warn "  找不到 last-word.md，跳過"
    fi

    # codex（呼叫 Codex CLI 的 Claude command）
    if [ -f "$SCRIPT_DIR/codex/codex.md" ]; then
        cp "$SCRIPT_DIR/codex/codex.md" ~/.claude/commands/
        success "  /codex command 安裝完成"
    else
        warn "  找不到 codex.md，跳過"
    fi
}

# ── Step 2：安裝 gstack ───────────────────────────────────────────
install_gstack() {
    echo ""
    info "[2/3] 安裝 gstack..."

    GSTACK_DIR="$HOME/.claude/skills/gstack"

    if [ -d "$GSTACK_DIR/.git" ]; then
        info "  gstack 已存在，更新至最新版..."
        git -C "$GSTACK_DIR" pull --ff-only 2>/dev/null || warn "  更新失敗，使用現有版本"
    else
        # 若目錄已存在但不是 git repo，先備份
        if [ -d "$GSTACK_DIR" ]; then
            warn "  發現非 git 的 gstack 目錄，備份至 gstack.bak..."
            mv "$GSTACK_DIR" "${GSTACK_DIR}.bak"
        fi

        info "  clone gstack..."
        git clone https://github.com/garrytan/gstack.git "$GSTACK_DIR"
    fi

    # 執行 setup（編譯二進位工具）
    info "  執行 gstack setup..."
    if [ -f "$GSTACK_DIR/setup" ]; then
        chmod +x "$GSTACK_DIR/setup"
        cd "$GSTACK_DIR" && ./setup
        cd "$SCRIPT_DIR"
        success "  gstack 安裝完成（27 個 skills）"
    else
        error "  找不到 gstack setup 腳本，安裝失敗"
    fi
}

# ── Step 3：安裝 everything-claude-code plugin ────────────────────
install_everything_cc() {
    echo ""
    info "[3/3] 安裝 everything-claude-code plugin..."

    # 嘗試用 plugin 系統安裝
    if claude plugin install everything-claude-code 2>/dev/null; then
        success "  everything-claude-code 安裝完成（22 個 commands + 18 個 skills）"
        return
    fi

    # Fallback：若 plugin 指令失敗，從備份複製
    warn "  plugin install 失敗，改用備份檔案安裝..."
    install_everything_cc_from_backup
}

install_everything_cc_from_backup() {
    CC_COMMANDS_SRC="$SCRIPT_DIR/claude/skills-everything-cc/commands"
    CC_SKILLS_SRC="$SCRIPT_DIR/claude/skills-everything-cc/skills"

    if [ ! -d "$CC_COMMANDS_SRC" ]; then
        warn "  備份目錄不存在：$CC_COMMANDS_SRC，跳過"
        return
    fi

    mkdir -p ~/.claude/commands

    # 複製 commands
    COPIED_CMD=0
    for f in "$CC_COMMANDS_SRC"/*.md; do
        [ -f "$f" ] || continue
        cp "$f" ~/.claude/commands/
        COPIED_CMD=$((COPIED_CMD + 1))
    done

    # 複製 skills
    COPIED_SKILL=0
    if [ -d "$CC_SKILLS_SRC" ]; then
        for f in "$CC_SKILLS_SRC"/*.md; do
            [ -f "$f" ] || continue
            skill_name="$(basename "$f" .md)"
            mkdir -p ~/.claude/skills/"$skill_name"
            cp "$f" ~/.claude/skills/"$skill_name"/SKILL.md
            COPIED_SKILL=$((COPIED_SKILL + 1))
        done
    fi

    success "  從備份安裝完成：$COPIED_CMD commands + $COPIED_SKILL skills"
    warn "  注意：此方式缺少 plugin 的自動更新功能，建議日後重新執行 claude plugin install everything-claude-code"
}

# ── 安裝結果摘要 ──────────────────────────────────────────────────
print_summary() {
    echo ""
    echo "=============================================="
    echo -e "  ${GREEN}Skills 安裝完成！${NC}"
    echo "=============================================="
    echo ""
    echo "  已安裝的 Commands："
    echo "    /last-word     — context 收尾工具"
    echo "    /codex         — Codex CLI wrapper"
    echo "    /review        — Code review（gstack）"
    echo "    /qa            — QA 測試（gstack）"
    echo "    /investigate   — Debug 根因分析（gstack）"
    echo "    /plan          — 實作計畫（everything-cc）"
    echo "    /tdd           — TDD 工作流程（everything-cc）"
    echo "    /e2e           — E2E 測試（everything-cc）"
    echo "    ... 以及 60+ 個其他指令"
    echo ""
    echo "  在 Claude Code 輸入 / 可查看所有可用指令"
    echo ""
    echo "=============================================="
    echo ""
}

# ── 主流程 ────────────────────────────────────────────────────────
main() {
    check_prerequisites
    print_header
    install_custom_commands
    install_gstack
    install_everything_cc
    print_summary
}

main
