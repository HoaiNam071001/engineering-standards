# Onboarding thành viên mới

Mục tiêu: **tạo PR đầu tiên được merge trong tuần đầu**.

## Ngày 1: Môi trường

- [ ] Có quyền truy cập: GitHub org/team, Slack/kênh chat, Jira/Linear, Figma, Sentry, môi trường staging
- [ ] Cài: Node.js LTS (qua `nvm`/`fnm`), pnpm (`corepack enable`), Docker, Git, VS Code + extension khuyến nghị (`.vscode/extensions.json`)
- [ ] Cấu hình Git: tên, email công ty, SSH key / commit signing
- [ ] Clone dự án, chạy được local theo `README.md` (nếu README sai/thiếu → sửa luôn, đây là PR đầu tiên tốt)
- [ ] Chạy được test và lint

## Ngày 1–2: Đọc bộ chuẩn (theo thứ tự)

1. [ ] [README.md](../README.md): tổng quan bộ chuẩn
2. [ ] [core/principles.md](../core/principles.md), [naming.md](../core/naming.md), [code-organization.md](../core/code-organization.md)
3. [ ] [core/git.md](../core/git.md), [code-review.md](../core/code-review.md), [definition-of-done.md](definition-of-done.md)
4. [ ] Stack của dự án trong [stacks/](../stacks/) (ví dụ javascript → typescript → react → nextjs)
5. [ ] [architecture/](../architecture/): phần FE hoặc BE tuỳ vai trò, [api-design.md](../architecture/api-design.md)
6. [ ] ADR của dự án (`docs/adr/`) để hiểu vì sao hệ thống như hiện tại
7. [ ] [core/ai-assisted-coding.md](../core/ai-assisted-coding.md) + [ai/workflow.md](../ai/workflow.md) nếu dùng công cụ AI
8. [ ] Các file còn lại trong `core/` đọc khi gặp việc liên quan (i18n, ngày giờ & tiền, a11y...)

## Tuần 1: Hiểu sản phẩm & code

- [ ] Buổi giới thiệu sản phẩm với PM: người dùng là ai, luồng chính
- [ ] Buổi giới thiệu kiến trúc với tech lead (30–60 phút)
- [ ] Đọc lướt cấu trúc thư mục, chạy thử luồng chính trên local
- [ ] Nhận một ticket nhỏ có nhãn `good-first-issue`
- [ ] Tạo PR đầu tiên, nhận review, merge
- [ ] Theo dõi (shadow) một buổi review PR và một lần deploy

## Tuần 2–4

- [ ] Làm ticket tính năng nhỏ end-to-end (FE + BE nếu có)
- [ ] Review PR của người khác
- [ ] Tham gia trực sự cố (on-call) dạng quan sát, nếu team có

## Người hướng dẫn (buddy)

Mỗi người mới có một buddy:
- Trả lời câu hỏi, không để người mới bị chặn quá 30 phút.
- Pair programming ít nhất 2 buổi trong tuần đầu.
- Cuối tháng đầu: hỏi người mới góp ý về tài liệu và quy trình onboarding, rồi cập nhật file này.
