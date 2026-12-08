# Sự cố (Incident) & Postmortem

## 1. Mức độ

| Mức | Định nghĩa | Phản hồi |
|---|---|---|
| **SEV1** | Hệ thống chính ngừng hoạt động, mất/lộ dữ liệu, không thanh toán được | Ngay lập tức, mọi người liên quan, thông báo lãnh đạo |
| **SEV2** | Tính năng quan trọng lỗi với nhiều người dùng, có cách vòng tạm | Trong vòng 1 giờ |
| **SEV3** | Lỗi ảnh hưởng ít người dùng / tính năng phụ | Trong giờ làm việc, xử lý như bug ưu tiên |

## 2. Khi xảy ra sự cố

1. **Xác nhận & khai báo**: mở kênh riêng (ví dụ `#incident-2026-12-08-checkout`), ghi mức độ.
2. **Phân vai**: một người **chỉ huy** (điều phối, quyết định), một người **xử lý kỹ thuật**, một người **liên lạc** (cập nhật cho bên liên quan/khách hàng).
3. **Giảm thiểu trước, tìm nguyên nhân sau**: tắt feature flag, rollback ([ci-cd.md](ci-cd.md#6-rollback)), scale tạm, chuyển sang chế độ bảo trì.
4. **Ghi lại dòng thời gian** trong kênh: mỗi hành động kèm giờ.
5. **Cập nhật định kỳ** (SEV1: mỗi 30 phút) kể cả khi chưa có tiến triển.
6. **Đóng sự cố** khi hệ thống ổn định và được theo dõi đủ lâu.

## 3. Postmortem

Bắt buộc với SEV1 và SEV2, viết trong vòng **5 ngày làm việc**. Lưu tại `docs/postmortems/YYYY-MM-DD-<tên>.md`.

### Nguyên tắc: không đổ lỗi (blameless)

- Tập trung vào **hệ thống và quy trình** đã cho phép lỗi xảy ra, không vào cá nhân.
- "Tại sao hệ thống cho phép một lệnh xoá nhầm chạy trên production?" thay vì "Ai đã chạy lệnh đó?"
- Người trong cuộc được khuyến khích kể đầy đủ; không ai bị phạt vì trung thực.

### Mẫu

```markdown
# Postmortem: <tiêu đề ngắn>

- **Ngày**: YYYY-MM-DD · **Mức độ**: SEV1/2 · **Thời gian ảnh hưởng**: HH:MM–HH:MM (x phút)
- **Người viết**: ... · **Người xử lý**: ...

## Tóm tắt
2–3 câu: chuyện gì xảy ra, ảnh hưởng thế nào, đã khắc phục ra sao.

## Ảnh hưởng
Số người dùng/đơn hàng/doanh thu bị ảnh hưởng; dữ liệu có bị mất/lộ không.

## Dòng thời gian
| Giờ | Sự kiện |
|---|---|
| 14:02 | Deploy v2.4.0 |
| 14:10 | Alert error rate checkout > 5% |
| 14:15 | Khai báo SEV1, tắt flag `release.checkout.new-flow` |
| 14:18 | Error rate trở lại bình thường |

## Nguyên nhân gốc
Dùng "5 Whys" để đi tới nguyên nhân hệ thống, không dừng ở "lỗi code".

## Điều gì làm tốt / chưa tốt
- Tốt: alert bắn sau 8 phút, flag tắt được ngay
- Chưa tốt: không có test cho trường hợp voucher hết hạn; dashboard thiếu metric checkout

## Hành động khắc phục
| Hành động | Loại | Người phụ trách | Ticket | Hạn |
|---|---|---|---|---|
| Thêm test cho voucher hết hạn | Ngăn ngừa | @... | SHOP-1001 | ... |
| Thêm metric + alert tỉ lệ checkout thành công | Phát hiện | @... | SHOP-1002 | ... |
```

## 4. Biến bài học thành quy tắc

Mỗi postmortem trả lời: **cần thay đổi gì để lỗi này không lặp lại, hoặc được phát hiện sớm hơn?** Thường là:
- Thêm **test** tái hiện, **alert**, hoặc **validate**.
- Thêm **rule lint / check CI** để chặn tự động.
- Cập nhật **bộ chuẩn này** (mở PR vào `engineering-standards`) nếu lỗi đến từ một thực hành chưa được quy định.

Hành động khắc phục được theo dõi như ticket bình thường, ưu tiên cao.

## 5. Runbook

Mỗi service production có **runbook**: tài liệu ngắn để người trực (kể cả người không viết service đó) xử lý được sự cố thường gặp lúc 3 giờ sáng. Đặt ở `docs/runbook.md` trong repo service, link từ mỗi alert.

```markdown
# Runbook: orders-api

## Thông tin nhanh
- Dashboard: <link>   - Log: <link>   - Owner: @team-orders
- Phụ thuộc: PostgreSQL (orders-db), Redis, payment-gateway
- RPO/RTO: 5 phút / 1 giờ (xem architecture/database.md#11-backup--khôi-phục)

## Alert: tỉ lệ lỗi 5xx > 2%
1. Triệu chứng: ...
2. Kiểm tra: deploy gần nhất? (`<lệnh/link>`), log lỗi nhiều nhất (`<query>`), DB có chậm không (`<dashboard>`)
3. Xử lý: nếu do deploy → rollback (`<lệnh>`); nếu DB quá tải → ...
4. Leo thang: sau 15 phút chưa rõ → gọi <người/kênh>

## Alert: hàng đợi tồn > 10.000 message
...

## Thao tác thường dùng
- Khởi động lại: `<lệnh>`
- Khôi phục DB về thời điểm: `<các bước>`
```

Quy tắc:
- **Mỗi alert phải trỏ tới một mục trong runbook.** Alert không có hướng xử lý là alert gây nhiễu.
- Lệnh trong runbook **chạy được nguyên văn** (copy-paste), không phải mô tả chung chung.
- Sau mỗi sự cố: cập nhật runbook là một hành động khắc phục mặc định trong postmortem.
- Diễn tập (game day) định kỳ: một người làm theo runbook trên staging để tìm bước sai hoặc thiếu.
