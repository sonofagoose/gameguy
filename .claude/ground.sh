#!/usr/bin/env bash
# Printed into every new session, and again after a conversation is compacted, so that a session
# starts holding the whole game (ROADMAP.md, rule 11). The SessionStart hook in settings.json calls
# it. It only reads.
cd "$(dirname "$(readlink -f "$0")")/.." || exit 0
cat design/in-one-page.md
echo
echo "# Where the road stands (PROGRESS.md, \"Now\")"
echo
awk '/^## Now/{on=1; next} on && /^## /{exit} on' PROGRESS.md | sed '/^$/N;/^\n$/D' | head -n 60
echo
echo "# The repository now"
echo
git status -sb 2>/dev/null | head -n 8
git log --oneline -n 5 2>/dev/null
