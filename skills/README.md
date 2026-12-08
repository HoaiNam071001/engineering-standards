# Skills

Skill giúp Claude (hoặc AI agent khác) tự áp dụng bộ chuẩn khi viết code, review, refactor.

| Skill | Mô tả |
|---|---|
| [engineering-standards](engineering-standards/SKILL.md) | Đọc đúng file chuẩn theo stack của dự án và áp dụng khi viết / review / debug / scaffold code |
| [learn-from-repo](learn-from-repo/SKILL.md) | Học quy chuẩn từ repo bên ngoài (style guide, boilerplate, bộ skill) và đưa vào bộ chuẩn này |

Repo tham khảo theo loại dự án (kể cả bộ skill của bên thứ ba như `obra/superpowers`, `vercel-labs/agent-skills`): [references/external-repos.md](../references/external-repos.md).

## Cách dùng

**Claude Code**: copy (hoặc symlink) folder skill vào dự án hoặc thư mục user:

```bash
# cho một dự án
mkdir -p .claude/skills && cp -R path/to/engineering-standards/skills/engineering-standards .claude/skills/
# cho mọi dự án của bạn
mkdir -p ~/.claude/skills && cp -R path/to/engineering-standards/skills/engineering-standards ~/.claude/skills/
```

Skill tham chiếu tới các file như `core/...`, `stacks/...`. Để Claude đọc được, hãy làm một trong hai cách:
- clone repo `engineering-standards` cạnh dự án (hoặc thêm làm git submodule tại `docs/standards/`), **hoặc**
- dùng skill ngay trong repo này (khi làm việc tại đây).

**Claude.ai**: nén folder `engineering-standards/` thành file `.zip` rồi tải lên mục Skills (nếu tổ chức của bạn cho phép).

## Thêm skill mới

Tạo `skills/<tên-skill>/SKILL.md` với frontmatter `name` + `description`. Mô tả ngắn gọn **khi nào** dùng skill.
