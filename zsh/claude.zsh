# Claude Code in the terminal uses ~/.claude-wslfx instead of the default ~/.claude, because each
# Claude account on this machine has its own config dir. A value that is already set wins, so
# sessions started by another account's desktop app keep their own.
# Another account in a terminal: CLAUDE_CONFIG_DIR=~/.claude-<account> claude
export CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude-wslfx}"
