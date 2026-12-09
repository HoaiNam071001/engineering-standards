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

**Cách khuyến nghị (dùng một mình, nhiều dự án)**: chạy một lần

```bash
./scripts/install-skills.sh      # cài vào ~/.claude/skills, tự điền đường dẫn tuyệt đối tới repo này
```

Skill tham chiếu tới `core/...`, `stacks/...` qua `{{STANDARDS_DIR}}`; script thay placeholder bằng đường dẫn thật. Chạy lại sau khi `git pull` hoặc di chuyển repo. Dùng skill ngay trong repo này thì không cần cài.

Cách thủ công (copy như trên) chỉ chạy được nếu bạn tự thay `{{STANDARDS_DIR}}` hoặc clone repo cạnh dự án.

Skill chỉ nạp `core/RULES.md` + `stacks/<stack>/RULES.md` (ngắn), còn file dài chỉ đọc khi cần. Nếu `AGENTS.md` của dự án đã nhúng sẵn luật cứng (`setup-ai.sh --stack ...`), skill bỏ qua bước này.

**Claude.ai**: nén folder `engineering-standards/` thành file `.zip` rồi tải lên mục Skills (nếu tổ chức của bạn cho phép).

## Thêm skill mới

Tạo `skills/<tên-skill>/SKILL.md` với frontmatter `name` + `description`. Mô tả ngắn gọn **khi nào** dùng skill.
Skill riêng cho một dự án đặt trong dự án đó: `.claude/skills/<tên>/SKILL.md`.

## Cách viết skill cho dự án

Mẫu sẵn: [templates/project-skill/SKILL.md](../templates/project-skill/SKILL.md).

### 1. Chia skill theo vòng đời công việc

Với thứ được tạo đi tạo lại trong dự án (module, trang, báo cáo, bài viết...), tách skill theo giai đoạn thay vì một skill làm tất cả:

```
/new-<x>       dựng khung: folder, file bắt buộc, metadata. KHÔNG viết nội dung bịa
/update-<x>    thêm hoặc sắp xếp lại nội dung, giữ nguyên nội dung cũ
/complete-<x>  kiểm tra đã đủ chưa, rồi chốt trạng thái + tóm tắt trong MỘT lần sửa
```

Mỗi skill chỉ làm phần của mình, và **chỉ đúng một skill được đổi trạng thái** (ví dụ chỉ `/complete-<x>` được đặt `status: "completed"`). Nhờ vậy không có thứ nào ở trạng thái "nửa xong".

### 2. Cấu trúc một SKILL.md

| Mục | Nội dung |
|---|---|
| Frontmatter `description` | **Khi nào** dùng, kèm ví dụ câu lệnh thật của người dùng (cả tiếng Việt) |
| Đọc trước | Trỏ tới `CLAUDE.md` / file hợp đồng (type, schema), không chép lại nội dung |
| Skill này làm gì | 1–3 việc, ghi rõ điều kiện "xong" |
| **Không phải việc của skill này** | Việc gì thì chuyển sang skill nào |
| Các bước | Đánh số; bước nào cần hỏi người dùng thì ghi rõ khi nào hỏi, khi nào tự suy ra |
| Kiểm tra trước khi chốt | Dấu hiệu chưa xong: nội dung trống, `TODO`, mô tả hứa nhiều hơn thực có → dừng và báo |
| Tiêu chuẩn chất lượng | Tiêu chí cụ thể cho output (ví dụ "mọi so sánh X vs Y phải có minh hoạ") |
| Ràng buộc | Những file không được sửa, những việc không được làm |
| Báo cáo | Báo lại gì cho người dùng: file đã sửa, đường dẫn để kiểm tra |

### 3. Nguyên tắc

- **Không bịa nội dung.** Skill dựng cấu trúc; nội dung nghiệp vụ hay kiến thức do người dùng cung cấp. Yêu cầu mơ hồ thì hỏi lại.
- **Đọc hết trước khi sửa** những gì sẽ bị ảnh hưởng (với skill sửa/chốt).
- **Không làm mất nội dung** khi sắp xếp lại; muốn xoá thì hỏi trước.
- **Dừng và báo** khi yêu cầu không khớp thiết kế dự án (ví dụ phải sửa file "không được sửa"), thay vì cố làm cho bằng được.
- Giữ SKILL.md ≤ ~200 dòng; chi tiết dài tách ra file tham chiếu trong cùng folder.

Ví dụ thực tế: bộ `/new-widget`, `/update-widget`, `/complete-widget` trong repo [knowledge-lab](https://github.com/HoaiNam071001/knowledge-lab/tree/main/.claude/skills).
