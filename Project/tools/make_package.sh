#!/bin/bash
# Build Project/submission/MES306TC_Project.zip from the committed files.
# Usage: bash Project/tools/make_package.sh [commit, default HEAD]
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
commit=$(git rev-parse "${1:-HEAD}")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tools=Project/tools
git archive "$commit" Project/code Project/data Project/figures/study Project/report \
  "$tools"/{run_study,check_study,check_convergence,compare_baseline}.py "$tools/study.gp" \
  Project/submission/README.md | tar -x -C "$tmp"
mv "$tmp/Project/submission/README.md" "$tmp/Project/README.md"
rmdir "$tmp/Project/submission"
out="$PWD/Project/submission/MES306TC_Project.zip"
python3 - "$tmp" "$out" <<'PY'
import os, sys, zipfile
root, out = sys.argv[1:]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for folder, dirs, files in os.walk(root):
        dirs.sort()
        for name in sorted(files):
            path = os.path.join(folder, name)
            z.write(path, os.path.relpath(path, root))
PY
echo "$out from $commit"
sha256sum "$out"
