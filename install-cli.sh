#!/bin/bash
# =============================================================================
# install-cli.sh
# 安裝 Node.js、Claude Code、Codex CLI、Bun
#
# 使用方式：
#   chmod +x install-cli.sh
#   ./install-cli.sh
#
# 支援平台：macOS (Intel / Apple Silicon)、Windows (Git Bash)
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALLERS_DIR="$SCRIPT_DIR/installers"
NODE_VERSION="22.22.2"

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

# ── 偵測作業系統與架構 ────────────────────────────────────────────
detect_platform() {
    OS="$(uname -s)"
    ARCH="$(uname -m)"

    case "$OS" in
        Darwin)
            PLATFORM="mac"
            # macOS 提供單一通用 pkg（同時支援 Intel 和 Apple Silicon）
            NODE_FILE="node-v${NODE_VERSION}.pkg"
            ;;
        MINGW*|MSYS*|CYGWIN*)
            PLATFORM="windows"
            if [ "$ARCH" = "arm64" ]; then
                NODE_FILE="node-v${NODE_VERSION}-arm64.msi"
            else
                NODE_FILE="node-v${NODE_VERSION}-x64.msi"
            fi
            ;;
        *)
            error "不支援的作業系統：$OS"
            ;;
    esac

    NODE_URL="https://nodejs.org/dist/v${NODE_VERSION}/${NODE_FILE}"
    INSTALLER_PATH="$INSTALLERS_DIR/$NODE_FILE"
}

# ── 印出標題 ──────────────────────────────────────────────────────
print_header() {
    echo ""
    echo "=============================================="
    echo "  CLI Tools Installer"
    echo "  Node.js v${NODE_VERSION} + Claude Code + Codex"
    echo "=============================================="
    echo "  Platform : $OS ($ARCH)"
    echo "  Installer: $NODE_FILE"
    echo "=============================================="
    echo ""
}

# ── 下載 Node.js 安裝包 ───────────────────────────────────────────
download_nodejs() {
    mkdir -p "$INSTALLERS_DIR"

    if [ -f "$INSTALLER_PATH" ]; then
        success "Node.js 安裝包已存在：$NODE_FILE（跳過下載）"
        return
    fi

    info "下載 Node.js v${NODE_VERSION}..."
    info "來源：$NODE_URL"

    if command -v curl &>/dev/null; then
        curl -L --progress-bar -o "$INSTALLER_PATH" "$NODE_URL"
    elif command -v wget &>/dev/null; then
        wget -q --show-progress -O "$INSTALLER_PATH" "$NODE_URL"
    else
        error "找不到 curl 或 wget，無法下載。請手動下載安裝包至：$INSTALLERS_DIR/"
    fi

    success "下載完成：$NODE_FILE"
}

# ── 安裝 Node.js ──────────────────────────────────────────────────
install_nodejs() {
    # 檢查是否已安裝且版本 >= 18
    if command -v node &>/dev/null; then
        CURRENT=$(node -v)
        MAJOR=$(echo "$CURRENT" | sed 's/v\([0-9]*\).*/\1/')
        if [ "$MAJOR" -ge 18 ]; then
            success "Node.js 已安裝：$CURRENT（版本符合，跳過）"
            return
        else
            warn "Node.js 版本過舊（$CURRENT），將升級..."
        fi
    fi

    info "安裝 Node.js v${NODE_VERSION}..."

    case "$PLATFORM" in
        mac)
            sudo installer -pkg "$INSTALLER_PATH" -target /
            ;;
        windows)
            WIN_PATH="$(cygpath -w "$INSTALLER_PATH")"
            msiexec //i "$WIN_PATH" //qn //norestart
            warn "Windows 安裝後請重新開啟終端機，讓 PATH 生效"
            ;;
    esac

    success "Node.js 安裝完成"
}

# ── 安裝 Bun ──────────────────────────────────────────────────────
install_bun() {
    if command -v bun &>/dev/null; then
        success "Bun 已安裝：$(bun -v)"
        return
    fi

    info "安裝 Bun（gstack 需要）..."

    case "$PLATFORM" in
        mac)
            curl -fsSL https://bun.sh/install | bash
            # 將 bun 加入當前 session 的 PATH
            export PATH="$HOME/.bun/bin:$PATH"
            ;;
        windows)
            # Windows 上使用 npm 安裝 bun
            npm install -g bun
            ;;
    esac

    if command -v bun &>/dev/null; then
        success "Bun 安裝完成：$(bun -v)"
    else
        warn "Bun 安裝後需重新開啟終端機才能使用"
    fi
}

# ── 安裝 Claude Code ──────────────────────────────────────────────
install_claude() {
    if command -v claude &>/dev/null; then
        success "Claude Code 已安裝：$(claude --version 2>/dev/null || echo '已安裝')"
        return
    fi

    info "安裝 Claude Code..."
    npm install -g @anthropic-ai/claude-code
    success "Claude Code 安裝完成"
}

# ── 安裝 Codex CLI ────────────────────────────────────────────────
install_codex() {
    if command -v codex &>/dev/null; then
        success "Codex CLI 已安裝"
        return
    fi

    info "安裝 Codex CLI..."
    npm install -g @openai/codex
    success "Codex CLI 安裝完成"
}

# ── 安裝後提示 ────────────────────────────────────────────────────
print_next_steps() {
    echo ""
    echo "=============================================="
    echo -e "  ${GREEN}安裝完成！${NC}"
    echo "=============================================="
    echo ""
    echo "接下來需要手動登入（互動式，無法自動化）："
    echo ""
    echo "  步驟 1：登入 Claude Code"
    echo "  ─────────────────────────"
    echo "    claude"
    echo "    （依照提示在瀏覽器完成 Anthropic 帳號驗證）"
    echo ""
    echo "  步驟 2：登入 Codex"
    echo "  ─────────────────────────"
    echo "    codex login"
    echo "    （依照提示在瀏覽器完成 OpenAI 帳號驗證）"
    echo ""
    echo "  步驟 3：登入完成後，執行："
    echo "  ─────────────────────────"
    echo "    ./install-skills.sh"
    echo ""
    echo "=============================================="
    echo ""
}

# ── 主流程 ────────────────────────────────────────────────────────
main() {
    detect_platform
    print_header

    download_nodejs
    install_nodejs
    install_bun
    install_claude
    install_codex

    print_next_steps
}

main
