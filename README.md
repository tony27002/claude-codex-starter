# claude-codex-starter

個人 Claude Code + Codex CLI 啟動套件，用於快速在新電腦重建 AI 開發環境。

包含：安裝腳本、自訂 commands、skills 備份。

---

## 快速開始

### Mac（全自動）

```bash
# 1. clone 專案（git 內建，直接執行）
git clone https://github.com/tonyli922/claude-codex-starter.git
cd claude-codex-starter

# 2. 安裝 CLI 工具
chmod +x install-cli.sh
./install-cli.sh

# 3. 登入（互動式，必須手動）
claude          # Anthropic 帳號
codex login     # OpenAI 帳號

# 4. 安裝 skills & commands
chmod +x install-skills.sh
./install-skills.sh
```

### Windows（需先裝 Git）

Windows 新機需要先安裝 Git，才能 clone 和執行腳本：

**Step 1：安裝 Git for Windows**
下載：https://git-scm.com/download/win
安裝完成後開啟 **Git Bash**

**Step 2：後續步驟與 Mac 相同**

```bash
git clone https://github.com/tonyli922/claude-codex-starter.git
cd claude-codex-starter
./install-cli.sh

# 登入
claude
codex login

./install-skills.sh
```

---

## 腳本說明

### `install-cli.sh`
- 自動偵測平台（macOS / Windows）和架構（x64 / arm64）
- 下載 Node.js 22 LTS 安裝包（若 `installers/` 已有則直接用）
- 安裝 Node.js → Bun → Claude Code → Codex CLI

### `install-skills.sh`
- 複製自訂 commands（`last-word`、`codex`）至 `~/.claude/commands/`
- `git clone` gstack + 執行 `./setup`
- 安裝 `everything-claude-code` plugin
- 若 plugin 安裝失敗，自動 fallback 從備份複製

---

## `installers/` 資料夾

本機保留 Node.js 安裝包，不上傳至 git（見 `.gitignore`）。

| 檔案 | 說明 |
|------|------|
| `node-v22.22.2.pkg` | macOS 通用（Intel + Apple Silicon） |
| `node-v22.22.2-x64.msi` | Windows x64 |
| `node-v22.22.2-arm64.msi` | Windows ARM64 |

沒有安裝包時，`install-cli.sh` 會自動從 nodejs.org 下載。

---

## 資料夾結構

```
claude-codex-starter/
├── install-cli.sh              ← Step 1：安裝 CLI 工具
├── install-skills.sh           ← Step 2：安裝 skills & commands
├── installers/                 ← Node.js 安裝包（本機保留，不上傳）
├── claude/
│   ├── commands/
│   │   └── last-word.md        ← /last-word（最重要，手工製作）
│   ├── skills-gstack/          ← 26 個 gstack skills 備份
│   └── skills-everything-cc/
│       ├── commands/           ← 23 個 everything-cc commands 備份
│       └── skills/             ← 22 個 everything-cc skills 備份
└── codex/
    ├── codex.md                ← /codex command
    └── codex-skill.md          ← gstack codex skill
```

---

## 可用 Commands 總覽

### 自訂（手工製作）
| 指令 | 說明 |
|------|------|
| `/last-word` | context 清空前完整收尾：回顧、更新 memory、輸出摘要 |
| `/codex` | 呼叫 Codex CLI（review / challenge / consult 三種模式） |

### gstack（26 個）
| 指令 | 說明 |
|------|------|
| `/review` | PR 落地前 code review |
| `/qa` | 系統性 QA 測試並修復 bug |
| `/investigate` | Debug 根因分析（四階段） |
| `/ship` | Ship workflow：測試、review、部署 |
| `/plan-ceo-review` | CEO 視角審查計畫 |
| `/plan-eng-review` | 工程 Manager 視角審查計畫 |
| `/plan-design-review` | 設計師視角審查計畫 |
| `/retro` | 週工程回顧 |
| `/cso` | Chief Security Officer 安全稽核 |
| `/browse` | 無頭瀏覽器 QA 測試 |
| 以及 16 個其他指令... | `/autoplan` `/benchmark` `/canary` `/careful` `/design-consultation` `/design-review` `/document-release` `/freeze` `/guard` `/gstack-upgrade` `/land-and-deploy` `/office-hours` `/qa-only` `/setup-browser-cookies` `/setup-deploy` `/unfreeze` |

### everything-claude-code（23 個）
| 指令 | 說明 |
|------|------|
| `/plan` | 實作計畫（需求分析 + 風險評估） |
| `/tdd` | TDD 工作流程 |
| `/e2e` | Playwright E2E 測試 |
| `/code-review` | Code review |
| `/go-review` | Go code review |
| `/go-test` | Go TDD |
| `/skill-create` | 從 git history 生成 skill |
| 以及 16 個其他指令... | `/build-fix` `/checkpoint` `/eval` `/evolve` `/go-build` `/instinct-export` `/instinct-import` `/instinct-status` `/learn` `/orchestrate` `/refactor-clean` `/setup-pm` `/test-coverage` `/tdd` `/update-codemaps` `/update-docs` `/verify` |

---

*最後更新：2026-04-20*
