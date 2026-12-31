#!/usr/bin/env bash
# Starts Claude Code on a case. Usage: bash acfc/start.sh [case name]. With no name it opens the practice case.
# Safe to run again: it never replaces work you have already done.
here="$(cd "$(dirname "$0")" && pwd)"
git -C "$here" pull -q --ff-only 2>/dev/null
export PATH="$HOME/.local/bin:$PATH"
if ! command -v claude >/dev/null; then
  echo "Setting up Claude Code. This takes about a minute."
  curl -fsSL https://claude.ai/install.sh | bash >/tmp/acfc-install.log 2>&1
fi
if ! command -v claude >/dev/null; then
  echo "The setup did not finish. Paste the same command again. If it fails twice, send Professor Wells this message:"
  tail -5 /tmp/acfc-install.log
  exit 1
fi
name="$(printf '%s' "${1:-narmada}" | tr '[:upper:] ' '[:lower:]-' | tr -cd 'a-z0-9-')"
name="${name:-narmada}"
work="$HOME/cases/$name"
if [ ! -d "$work" ]; then
  mkdir -p "$HOME/cases"
  if [ "$name" = narmada ]; then cp -r "$here/narmada-start" "$work"; else cp -r "$here/new-case" "$work"; fi
fi
cd "$work" || exit 1
echo "Opening your case: $name"
exec claude
