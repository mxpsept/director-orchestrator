#!/usr/bin/env bash
set -euo pipefail

# One-click installer for the director-orchestrator Antigravity plugin.
# Usage:
#   ./install.sh            # Install (symlink) plugin & helper scripts + health check
#   ./install.sh --check    # Only run environment health check
#   ./install.sh --uninstall # Remove symlinks cleanly

PLUGIN_NAME="director-orchestrator"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DEST="$HOME/.gemini/config/plugins/$PLUGIN_NAME"
BIN_DEST="$HOME/.local/bin"
ORCH_SCRIPTS=(claude-ask codex-worker codex-review opencode-worker orca-dispatch auto-dev-loop)
FEISHU_SCRIPTS=(setup-feishu-mcp git-pulse)

check_env() {
  echo "=== 环境体检 ==="
  for cmd in claude codex opencode orca git; do
    if command -v "$cmd" >/dev/null 2>&1; then
      ver=$("$cmd" --version 2>/dev/null | head -n 1 || true)
      echo "  [OK] $cmd -> $(command -v "$cmd") ${ver:+($ver)}"
    else
      echo "  [未安装] ${cmd}（缺失时对应派活会自动降级由 Antigravity 自行完成）"
    fi
  done

  if [[ ":$PATH:" == *":$BIN_DEST:"* ]]; then
    echo "  [OK] $BIN_DEST 已在 PATH 中"
  else
    echo "  [提示] $BIN_DEST 不在当前 PATH 中，建议在 ~/.zshrc 末尾添加："
    echo "         export PATH=\"\$HOME/.local/bin:\$PATH\""
  fi
}

do_uninstall() {
  echo "正在卸载 $PLUGIN_NAME ..."
  if [[ -L "$PLUGIN_DEST" ]]; then
    rm "$PLUGIN_DEST"
    echo "  已移除插件软链: $PLUGIN_DEST"
  fi
  for s in "${ORCH_SCRIPTS[@]}" "${FEISHU_SCRIPTS[@]}"; do
    if [[ -L "$BIN_DEST/$s" ]]; then
      rm "$BIN_DEST/$s"
      echo "  已移除命令软链: $BIN_DEST/$s"
    fi
  done
  echo "卸载完成（源码目录未删除：${SCRIPT_DIR}）。"
}

do_install() {
  mkdir -p "$HOME/.gemini/config/plugins" "$BIN_DEST"

  # Ensure helper scripts are executable
  for s in "${ORCH_SCRIPTS[@]}"; do
    chmod +x "$SCRIPT_DIR/skills/multi-agent-orchestrator/scripts/$s"
  done
  for s in "${FEISHU_SCRIPTS[@]}"; do
    chmod +x "$SCRIPT_DIR/skills/feishu-project-sync/scripts/$s"
  done

  # Symlink plugin directory
  if [[ -e "$PLUGIN_DEST" && ! -L "$PLUGIN_DEST" ]]; then
    echo "[错误] 目标路径已存在且非软链: $PLUGIN_DEST" >&2
    echo "       请先备份或手动移走后再运行 ./install.sh" >&2
    exit 1
  fi
  ln -sfn "$SCRIPT_DIR" "$PLUGIN_DEST"
  echo "  [OK] 插件已链接: $PLUGIN_DEST -> $SCRIPT_DIR"

  # Symlink helper scripts to ~/.local/bin
  for s in "${ORCH_SCRIPTS[@]}"; do
    src="$SCRIPT_DIR/skills/multi-agent-orchestrator/scripts/$s"
    ln -sfn "$src" "$BIN_DEST/$s"
    echo "  [OK] 命令已链接: $BIN_DEST/$s"
  done
  for s in "${FEISHU_SCRIPTS[@]}"; do
    src="$SCRIPT_DIR/skills/feishu-project-sync/scripts/$s"
    ln -sfn "$src" "$BIN_DEST/$s"
    echo "  [OK] 命令已链接: $BIN_DEST/$s"
  done

  echo ""
  check_env
  echo ""
  echo "安装完成！重开或新建 Antigravity 对话即可自动生效。"
}

case "${1:-install}" in
  --check)
    check_env
    ;;
  --uninstall)
    do_uninstall
    ;;
  install|--install)
    do_install
    ;;
  -h|--help)
    echo "Usage: $0 [--check | --uninstall]"
    ;;
  *)
    echo "Unknown option: $1" >&2
    echo "Usage: $0 [--check | --uninstall]" >&2
    exit 2
    ;;
esac
