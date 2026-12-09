#!/usr/bin/env bash
# Cài bộ cấu hình AI mẫu vào một dự án. Không ghi đè file đã tồn tại.
#
# Dùng: ./scripts/setup-ai.sh <project-dir> [--stack react,nextjs,...] [--tooling] [--pm pnpm|npm|yarn]
#   --stack    nhúng bản "luật cứng" (RULES.md) của core + các stack vào AGENTS.md.
#              Stack phụ thuộc được thêm tự động (react → javascript, typescript, react).
#   --tooling  copy ESLint/Prettier/tsconfig/commitlint/husky mẫu (templates/tooling/)
#   --pm       package manager cho quyền trong settings.json (mặc định pnpm)
set -euo pipefail

usage() { echo "Usage: $0 <project-dir> [--stack a,b] [--tooling] [--pm pnpm|npm|yarn]" >&2; exit 1; }
[[ $# -ge 1 ]] || usage

project="$1"; shift
pm="pnpm"; stacks_arg=""; tooling=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --pm) pm="${2:-}"; shift 2 || usage ;;
    --stack) stacks_arg="${2:-}"; shift 2 || usage ;;
    --tooling) tooling=1; shift ;;
    *) usage ;;
  esac
done
[[ "$pm" =~ ^(pnpm|npm|yarn)$ ]] || { echo "Error: --pm must be pnpm, npm or yarn" >&2; exit 1; }

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && { pwd -W 2>/dev/null || pwd; })"
src="$root/templates/claude-setup/dot-claude"
target="$(cd "$project" && pwd)"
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

# Danh sách stack đã mở rộng phụ thuộc, không trùng, đúng thứ tự đọc
expand_stacks() {
  local seen=" " out=() s d
  for s in ${1//,/ }; do
    case "$s" in
      react) set -- javascript typescript react ;;
      nextjs) set -- javascript typescript react nextjs ;;
      nodejs) set -- javascript typescript nodejs ;;
      typescript) set -- javascript typescript ;;
      *) set -- "$s" ;;
    esac
    for d in "$@"; do
      [[ "$seen" == *" $d "* ]] && continue
      [[ -f "$root/stacks/$d/RULES.md" ]] || { echo "Error: stacks/$d/RULES.md not found" >&2; exit 1; }
      seen+="$d "; out+=("$d")
    done
  done
  echo "${out[*]:-}"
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
  # bỏ khối comment hướng dẫn đầu file, đổi tiêu đề
  sed -e '3,/-->/d' -e '1s/^# CLAUDE.md/# AGENTS.md/' "$root/templates/CLAUDE.template.md" > "$target/AGENTS.md"

  # nhúng luật cứng: core + stack
  digest="$(mktemp)"
  stack_list=""
  if [[ -n "$stacks_arg" ]]; then stack_list="$(expand_stacks "$stacks_arg")"; fi
  {
    if [[ -n "$stack_list" ]]; then
      for f in "core/RULES.md" $(for s in $stack_list; do echo "stacks/$s/RULES.md"; done); do
        sed -e 's/^## /#### /' -e 's/^# /### /' -e "s|{{STANDARDS_DIR}}|$root|g" "$root/$f"
        echo
      done
    fi
  } > "$digest"
  awk -v digest="$digest" '
    /STANDARDS-DIGEST-BEGIN/ { next }
    /STANDARDS-DIGEST-END/ { while ((getline line < digest) > 0) print line; next }
    { print }
  ' "$target/AGENTS.md" > "$target/AGENTS.md.tmp" && mv "$target/AGENTS.md.tmp" "$target/AGENTS.md"
  sed -i.bak "s|{{STANDARDS_DIR}}|$root|g" "$target/AGENTS.md" && rm -f "$target/AGENTS.md.bak"
  rm -f "$digest"

  cat > "$target/CLAUDE.md" <<'EOF'
@AGENTS.md

## Claude Code specifics

- Subagents: `code-reviewer` (use before opening a PR), `test-writer`.
- Hooks in `.claude/settings.json`: format + lint after edits, block dangerous files/commands, quick check before stopping.
- Path-scoped rules: `.claude/rules/` (api, migrations, tests, components).
EOF
  created+=("AGENTS.md${stack_list:+ (luật cứng: core $stack_list)}" "CLAUDE.md")
else
  skipped+=("AGENTS.md/CLAUDE.md (đã có, xem ai/instruction-files.md để đồng bộ)")
fi

# 3. Tooling mẫu (ESLint, Prettier, tsconfig, commitlint, husky)
if [[ $tooling -eq 1 ]]; then
  while IFS= read -r -d '' file; do
    rel="${file#"$root/templates/tooling"/}"
    [[ "$rel" == "README.md" ]] && continue
    copy_if_absent "$file" "$target/$rel"
  done < <(find "$root/templates/tooling" -type f -print0)
  chmod +x "$target"/.husky/* 2>/dev/null || true
fi

# 4. Không commit file cá nhân
if [[ -f "$target/.gitignore" ]] && ! grep -q 'CLAUDE.local.md' "$target/.gitignore"; then
  printf '\n# Claude Code (cá nhân)\nCLAUDE.local.md\n.claude/settings.local.json\n' >> "$target/.gitignore"
  created+=(".gitignore (thêm CLAUDE.local.md, .claude/settings.local.json)")
fi

echo "✅ Đã tạo:"; printf '   %s\n' "${created[@]:-(không có)}"
echo "⏭  Bỏ qua (đã tồn tại):"; printf '   %s\n' "${skipped[@]:-(không có)}"
cat <<EOF

Tiếp theo:
  1. Điền AGENTS.md (xoá phần ví dụ, giữ ≤ 200 dòng).
  2. Thêm script "verify" và "verify:quick" vào package.json (xem templates/tooling/README.md).
  3. Sửa đường dẫn trong .claude/rules/*.md và danh sách file bảo vệ trong .claude/hooks/protect-files.sh cho khớp dự án.
  4. Cần jq trên máy để hook chạy (brew install jq / apt-get install jq / winget install jqlang.jq).
  5. Nếu dùng --tooling: cài package ở templates/tooling/README.md rồi chạy: $pm exec husky init
  6. Commit .claude/, AGENTS.md, CLAUDE.md.
EOF
