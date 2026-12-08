#!/usr/bin/env bash
# Rebuilds the public GitHub snapshot from the current `origin` (Gitea)
# `main` branch and force-pushes it as a single commit to `github`.
#
# This repo and the GitHub one are two UNRELATED git histories on purpose:
# the public copy never carries CLAUDE.md/openspec (SDD/AI workflow) or
# .gitea (CI workflow, which leaks internal infra — registry host, secrets
# refs — and wouldn't run on GitHub anyway). Every run of this script
# throws away the previous GitHub snapshot and replaces it with a fresh
# one; GitHub shows "latest state", not incremental history. Chosen
# deliberately over a persistent incremental clone (see session discussion
# 2026-12-02) for minimal upkeep.
#
# Requires: the `github` remote already configured (see `git remote -v`).
# Requires manual auth — this script does NOT push for you; it leaves the
# export ready in $EXPORT_DIR and prints the push command to run yourself.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXPORT_DIR="${1:-/tmp/open-music-player-github}"
GITHUB_REMOTE_URL="$(git -C "$REPO_ROOT" remote get-url github 2>/dev/null || true)"

if [[ -z "$GITHUB_REMOTE_URL" ]]; then
  echo "error: no 'github' remote configured on $REPO_ROOT" >&2
  echo "  run: git remote add github <url>" >&2
  exit 1
fi

rm -rf "$EXPORT_DIR"
mkdir -p "$EXPORT_DIR"

git -C "$REPO_ROOT" archive origin/main | tar -x -C "$EXPORT_DIR"

# Strip AI/SDD workflow + internal CI (never meant to be public).
rm -rf "$EXPORT_DIR/CLAUDE.md" "$EXPORT_DIR/openspec" "$EXPORT_DIR/.gitea"

# Public-facing README/LICENSE, maintained separately (not derived
# automatically — update scripts/github-export/README.md by hand when
# features change).
cp "$REPO_ROOT/scripts/github-export/README.md" "$EXPORT_DIR/README.md"
cp "$REPO_ROOT/scripts/github-export/LICENSE" "$EXPORT_DIR/LICENSE"

(
  cd "$EXPORT_DIR"
  git init -q
  git checkout -q -b main
  git add -A
  git -c user.name="yistux" -c user.email="38431594+yistux@users.noreply.github.com" \
    commit -q -m "feat: sync $(date -u +%Y-%m-%d)"
  git remote add github "$GITHUB_REMOTE_URL"
)

echo "Export ready at $EXPORT_DIR"
echo "Review it, then push:"
echo "  cd $EXPORT_DIR && git push --force -u github main"
