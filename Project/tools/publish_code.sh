#!/bin/bash
# Update the public code repository from the committed files of this one.
# Usage: bash Project/tools/publish_code.sh [commit, default HEAD]
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
url=https://github.com/12sqawdwq/MES306-Graphene-Transport-Code.git
commit=$(git rev-parse "${1:-HEAD}")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone -q "$url" "$tmp/repo"
git -C "$tmp/repo" rm -rq --ignore-unmatch .
tools=Project/tools
git archive "$commit" Project/code Project/data \
  "$tools"/{run_study,check_study,check_convergence,compare_baseline}.py "$tools/study.gp" \
  Project/submission/CODE_README.md | tar -x -C "$tmp/repo" --strip-components=1
mv "$tmp/repo/submission/CODE_README.md" "$tmp/repo/README.md"
rmdir "$tmp/repo/submission"
printf '%s\n' /code/tb_transport /runs/ /figures/ __pycache__/ '*.mod' '*.log' > "$tmp/repo/.gitignore"
cd "$tmp/repo"
git add -A
git diff --cached --quiet && { echo "Already up to date"; exit; }
git commit -qm "Update code from the project at ${commit:0:7}"
git push -q origin HEAD:main
git log --oneline -1
