#!/usr/bin/env bash
# Tạo folder stack mới từ stacks/_template.
# Dùng: ./scripts/new-stack.sh <tên-stack> ["Mô tả ngắn"]
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <stack-name> [\"short description\"]" >&2
  exit 1
fi

name="$1"
desc="${2:-_Mô tả_}"

if [[ ! "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "Error: stack name must be kebab-case (e.g. react-native)" >&2
  exit 1
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="$root/stacks/$name"

if [[ -e "$target" ]]; then
  echo "Error: stacks/$name already exists" >&2
  exit 1
fi

cp -R "$root/stacks/_template" "$target"

for f in "$target"/*.md; do
  sed -i.bak "s/{{STACK}}/$name/g" "$f" && rm -f "$f.bak"
done

# Thêm dòng vào bảng "Danh sách stack" trong README (ngay trước marker)
ROW="| [$name](stacks/$name/) | $desc | _nguồn tham khảo_ |" \
  perl -0pi -e 's/\n\n<!-- STACK-LIST-END -->/\n$ENV{ROW}\n\n<!-- STACK-LIST-END -->/' "$root/README.md"

echo "✅ Created stacks/$name"
echo "   Next: fill in stacks/$name/{README,coding-style,project-structure,tooling}.md"
