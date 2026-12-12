# Claude Code in the terminal uses the Weasel & Fox account's config dir. Since 2026-12-12 each
# Claude account has its own Claude Desktop copy and config dir, and ~/.claude belongs to neither
# (wslfx mind palace, memory/claude-desktop-two-accounts.md). A value that is already set wins, so
# sessions started from a Desktop copy (Claude Luscii sets ~/.claude-omron) keep their own.
# Luscii in a terminal: CLAUDE_CONFIG_DIR=~/.claude-omron claude
export CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude-wslfx}"
