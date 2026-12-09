#!/usr/bin/env bash
# Cài skill của bộ chuẩn vào ~/.claude/skills (dùng được ở mọi dự án trên máy này).
# Thay {{STANDARDS_DIR}} bằng đường dẫn tuyệt đối tới repo này, để skill đọc được core/, stacks/...
# Chạy lại sau khi cập nhật repo hoặc khi di chuyển repo. Dùng: ./scripts/install-skills.sh [thư-mục-skills]
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && { pwd -W 2>/dev/null || pwd; })"
dest="${1:-$HOME/.claude/skills}"
mkdir -p "$dest"

for skill in "$root"/skills/*/; do
  name="$(basename "$skill")"
  rm -rf "${dest:?}/$name"
  cp -R "$skill" "$dest/$name"
  while IFS= read -r -d '' f; do
    sed -i.bak "s|{{STANDARDS_DIR}}|$root|g" "$f" && rm -f "$f.bak"
  done < <(find "$dest/$name" -type f -name '*.md' -print0)
  echo "✅ $dest/$name"
done
echo "Standards root: $root"
