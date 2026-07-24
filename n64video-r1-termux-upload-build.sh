#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

ZIP="${1:-/storage/emulated/0/Download/n64video-r1-source.zip}"
WORK="$HOME/n64video-r1"
REPO_NAME="n64-video-player"
WORKFLOW="build.yml"

pkg install -y git gh unzip >/dev/null

gh auth status >/dev/null 2>&1 || gh auth login
LOGIN="$(gh api user -q .login)"

rm -rf "$WORK"

if gh repo view "$LOGIN/$REPO_NAME" >/dev/null 2>&1; then
    gh repo clone "$LOGIN/$REPO_NAME" "$WORK"
    unzip -qo "$ZIP" -d "$WORK"
    cd "$WORK"
else
    mkdir -p "$WORK"
    unzip -q "$ZIP" -d "$WORK"
    cd "$WORK"
    git init -b main
fi

git config user.name "platynumx"
git config user.email "platynumx@users.noreply.github.com"
git add .
if ! git diff --cached --quiet; then
    git commit -m "N64Video r1 SummerCart streaming player"
fi

if git remote get-url origin >/dev/null 2>&1; then
    git push -u origin HEAD:main
else
    gh repo create "$REPO_NAME" --public --source=. --remote=origin --push
fi

# A changed push triggers the workflow. If this exact revision was already
# present, explicitly dispatch a build instead.
RUN_ID=""
for _ in $(seq 1 15); do
    RUN_ID="$(gh run list --repo "$LOGIN/$REPO_NAME" --workflow "$WORKFLOW" --limit 1 --json databaseId,status -q '.[0].databaseId' 2>/dev/null || true)"
    if [ -n "$RUN_ID" ] && [ "$RUN_ID" != "null" ]; then
        break
    fi
    sleep 2
done

if [ -z "$RUN_ID" ] || [ "$RUN_ID" = "null" ]; then
    gh workflow run "$WORKFLOW" --repo "$LOGIN/$REPO_NAME"
    for _ in $(seq 1 30); do
        RUN_ID="$(gh run list --repo "$LOGIN/$REPO_NAME" --workflow "$WORKFLOW" --limit 1 --json databaseId -q '.[0].databaseId' 2>/dev/null || true)"
        if [ -n "$RUN_ID" ] && [ "$RUN_ID" != "null" ]; then
            break
        fi
        sleep 2
    done
fi

if [ -z "$RUN_ID" ] || [ "$RUN_ID" = "null" ]; then
    echo "ERROR: GitHub did not expose a build run." >&2
    exit 1
fi

gh run watch "$RUN_ID" --repo "$LOGIN/$REPO_NAME" --exit-status || true
OUT="/storage/emulated/0/Download/n64video-r1-run-$RUN_ID"
rm -rf "$OUT"
mkdir -p "$OUT"
gh run download "$RUN_ID" --repo "$LOGIN/$REPO_NAME" --dir "$OUT" || true

echo
echo "Artifacts downloaded to: $OUT"
find "$OUT" -maxdepth 3 -type f -print
