#!/usr/bin/env bash
# Install ctf-agent-skills for opencode / claude-code / codex / generic agents.
#   install.sh                        -> global, auto-detects configured agents
#   install.sh --all                  -> global, installs for every agent
#   install.sh --project /path/to/dir -> project-scoped: copies into
#                                        <dir>/.agents/skills and
#                                        <dir>/.claude/skills
#   --force overwrites existing installs.
set -euo pipefail

SKILLS_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../skills" && pwd)"
ALL=0
FORCE=0
PROJECT=""
while [ $# -gt 0 ]; do
    case "$1" in
        --all) ALL=1; shift ;;
        --force) FORCE=1; shift ;;
        --project)
            [ $# -ge 2 ] || { echo "--project requires a path"; exit 1; }
            PROJECT="$2"; shift 2 ;;
        *) echo "usage: install.sh [--all] [--force] [--project <path>]"; exit 1 ;;
    esac
done

targets=()
if [ -n "$PROJECT" ]; then
    [ -d "$PROJECT" ] || { echo "Project path not found: $PROJECT"; exit 1; }
    targets=("$PROJECT/.agents/skills" "$PROJECT/.claude/skills")
elif [ "$ALL" = 1 ]; then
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
