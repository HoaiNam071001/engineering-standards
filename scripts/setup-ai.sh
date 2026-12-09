#!/usr/bin/env bash
# Cài bộ cấu hình AI mẫu vào một dự án. Không ghi đè file đã tồn tại.
# Dùng: ./scripts/setup-ai.sh /path/to/project [--pm pnpm|npm|yarn]
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <project-dir> [--pm pnpm|npm|yarn]" >&2
  exit 1
fi

pm="pnpm"
if [[ "${2:-}" == "--pm" ]]; then
  pm="${3:-}"
  if [[ ! "$pm" =~ ^(pnpm|npm|yarn)$ ]]; then
    echo "Error: --pm must be pnpm, npm or yarn" >&2
    exit 1
  fi
fi

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$root/templates/claude-setup/dot-claude"
target="$(cd "$1" && pwd)"
created=()
skipped=()

copy_if_absent() { # $1 = nguồn, $2 = đích
  if [[ -e "$2" ]]; then
    skipped+=("${2#"$target"/}")
  else
    mkdir -p "$(dirname "$2")"
    cp "$1" "$2"
    created+=("${2#"$target"/}")
  fi
}

# 1. .claude/ (settings, hooks, agents, rules)
while IFS= read -r -d '' file; do
  rel="${file#"$src"/}"
  copy_if_absent "$file" "$target/.claude/$rel"
done < <(find "$src" -type f -print0)
chmod +x "$target"/.claude/hooks/*.sh 2>/dev/null || true

# Đổi pnpm → package manager đã chọn, chỉ với settings.json do script này vừa tạo
if [[ "$pm" != "pnpm" && " ${created[*]:-} " == *" .claude/settings.json "* ]]; then
  sed -i.bak "s/Bash(pnpm /Bash($pm /g" "$target/.claude/settings.json" && rm -f "$target/.claude/settings.json.bak"
fi

# 2. File hướng dẫn: AGENTS.md là nguồn chính, CLAUDE.md import nó
if [[ ! -e "$target/AGENTS.md" && ! -e "$target/CLAUDE.md" ]]; then
  cp "$root/templates/CLAUDE.template.md" "$target/AGENTS.md"
  sed -i.bak -e '1s/^# CLAUDE.md/# AGENTS.md/' -e '/^File mẫu cố ý KHÔNG tên CLAUDE.md/d' "$target/AGENTS.md" \
    && rm -f "$target/AGENTS.md.bak"
  cat > "$target/CLAUDE.md" <<'EOF'
@AGENTS.md

## Riêng cho Claude Code

- Subagent: `code-reviewer` (dùng trước khi mở PR), `test-writer`.
- Hook trong `.claude/settings.json`: format + lint sau khi sửa file, chặn file/lệnh nguy hiểm, kiểm tra nhanh trước khi dừng.
- Rule theo đường dẫn: `.claude/rules/` (api, migrations, tests, components).
EOF
  created+=("AGENTS.md" "CLAUDE.md")
else
  skipped+=("AGENTS.md/CLAUDE.md (đã có, xem ai/instruction-files.md để đồng bộ)")
fi

# 3. Không commit file cá nhân
if [[ -f "$target/.gitignore" ]] && ! grep -q 'CLAUDE.local.md' "$target/.gitignore"; then
  printf '\n# Claude Code (cá nhân)\nCLAUDE.local.md\n.claude/settings.local.json\n' >> "$target/.gitignore"
  created+=(".gitignore (thêm CLAUDE.local.md, .claude/settings.local.json)")
fi

echo "✅ Đã tạo:"; printf '   %s\n' "${created[@]:-(không có)}"
echo "⏭  Bỏ qua (đã tồn tại):"; printf '   %s\n' "${skipped[@]:-(không có)}"
cat <<'EOF'

Tiếp theo:
  1. Điền AGENTS.md (xoá phần ví dụ, giữ ≤ 200 dòng).
  2. Thêm script "verify" và "verify:quick" vào package.json (stacks/javascript/project-structure.md).
  3. Sửa đường dẫn trong .claude/rules/*.md và danh sách file bảo vệ trong .claude/hooks/protect-files.sh cho khớp dự án.
  4. Cần jq trên máy để hook chạy (brew install jq / apt-get install jq).
  5. Commit .claude/, AGENTS.md, CLAUDE.md.
EOF
