# Git: Branch, Commit, Pull Request

## Branching

Mô hình **trunk-based** (đơn giản, phù hợp đa số team):

- `main`: luôn deploy được, được bảo vệ (bắt buộc PR + CI xanh + ≥1 approve).
- Branch ngắn hạn tách từ `main`, sống **dưới vài ngày**, merge lại qua PR.

Đặt tên branch: `<type>/<mã-ticket>-<mô-tả-ngắn>`

```
feat/SHOP-123-checkout-voucher
fix/SHOP-456-wrong-total-price
chore/upgrade-node-22
```

## Commit: Conventional Commits

Theo [conventionalcommits.org](https://www.conventionalcommits.org/):

```
<type>(<scope>): <mô tả ngắn, thể mệnh lệnh, không viết hoa đầu, không dấu chấm cuối>

[body: giải thích VÌ SAO, nếu cần]

[footer: BREAKING CHANGE: ..., Refs: SHOP-123]
```

| Type | Dùng khi |
|---|---|
| `feat` | Thêm tính năng |
| `fix` | Sửa bug |
| `refactor` | Đổi cấu trúc code, không đổi hành vi |
| `perf` | Cải thiện hiệu năng |
| `test` | Thêm/sửa test |
| `docs` | Tài liệu |
| `style` | Format, khoảng trắng (không đổi logic) |
| `build` | Build system, dependency |
| `ci` | Cấu hình CI |
| `chore` | Việc vặt khác |
| `revert` | Revert commit trước |

Ví dụ:
```
feat(cart): add voucher input to checkout
fix(auth): refresh token before it expires
refactor(order)!: rename status PENDING to AWAITING_PAYMENT

BREAKING CHANGE: clients must use the new status value.
```

Ép bằng tool: `commitlint` + `husky` (cấu hình tại [stacks/javascript/tooling.md](../stacks/javascript/tooling.md)).

## Quy tắc commit

- Mỗi commit là một thay đổi logic hoàn chỉnh, build được.
- Không commit: secret, file build, `node_modules`, file cấu hình IDE cá nhân.
- Ưu tiên **squash merge** vào `main` để lịch sử gọn; tiêu đề squash theo Conventional Commits.

## Pull Request template

Đặt tại `.github/pull_request_template.md` trong mỗi dự án:

```markdown
## Mô tả
<!-- Thay đổi gì và VÌ SAO -->

## Ticket
Refs: SHOP-___

## Loại thay đổi
- [ ] feat  - [ ] fix  - [ ] refactor  - [ ] khác: ___

## Cách test
<!-- Các bước để reviewer kiểm tra -->

## Ảnh chụp / video (nếu có UI)

## Checklist
- [ ] Đã tự review diff
- [ ] Đã thêm/cập nhật test
- [ ] Đã cập nhật tài liệu / .env.example (nếu cần)
- [ ] Không có breaking change (hoặc đã ghi rõ)
```
