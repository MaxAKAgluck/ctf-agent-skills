#!/usr/bin/env bash
# Install ctf-agent-skills for opencode / claude-code / generic agents.
# Copies each skill folder into the skills directories that already have a
# parent config dir, or all of them with --all.
set -euo pipefail

SKILLS_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../skills" && pwd)"
ALL=0
FORCE=0
for arg in "$@"; do
    case "$arg" in
        --all) ALL=1 ;;
        --force) FORCE=1 ;;
        *) echo "usage: install.sh [--all] [--force]"; exit 1 ;;
    esac
done

targets=()
if [ "$ALL" = 1 ]; then
    targets=("$HOME/.config/opencode/skills" "$HOME/.claude/skills" "$HOME/.agents/skills")
else
    for c in "$HOME/.config/opencode/skills" "$HOME/.claude/skills" "$HOME/.agents/skills"; do
        [ -d "$(dirname "$c")" ] && targets+=("$c")
    done
    if [ "${#targets[@]}" -eq 0 ]; then
        echo "No existing agent config found. Installing for opencode."
        targets=("$HOME/.config/opencode/skills")
    fi
fi

for target in "${targets[@]}"; do
    mkdir -p "$target"
    for skill in "$SKILLS_SRC"/*/; do
        name="$(basename "$skill")"
        dest="$target/$name"
        if [ -e "$dest" ] && [ "$FORCE" != 1 ]; then
            echo "skip (exists, use --force): $dest"
            continue
        fi
        rm -rf "$dest"
        cp -r "$skill" "$dest"
        echo "installed: $dest"
    done
done

echo "Done. Restart your agent to pick up new skills."
