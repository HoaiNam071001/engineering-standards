# Release & Versioning

## 1. Semantic Versioning (SemVer)

`MAJOR.MINOR.PATCH`, ví dụ `2.4.1`

| Tăng | Khi nào | Commit tương ứng |
|---|---|---|
| **MAJOR** | Thay đổi phá vỡ tương thích (API, hành vi) | `feat!:` / `BREAKING CHANGE:` |
| **MINOR** | Thêm tính năng, tương thích ngược | `feat:` |
| **PATCH** | Sửa lỗi, tương thích ngược | `fix:`, `perf:` |

Áp dụng cho: package dùng chung, thư viện, API public, app mobile.
Web app deploy liên tục có thể không cần version cho người dùng, nhưng vẫn tag release để truy vết.

## 2. Tự động hoá từ Conventional Commits

Vì commit đã theo [Conventional Commits](../core/git.md#commit-conventional-commits), version và CHANGELOG được sinh tự động:

| Trường hợp | Công cụ |
|---|---|
| App / repo đơn | **release-please** (GitHub Action): tự mở PR release gồm version + CHANGELOG, merge PR đó là release |
| Monorepo nhiều package | **Changesets**: mỗi PR thêm file mô tả thay đổi, gom lại khi release |
| Thư viện publish npm tự động | semantic-release |

CHANGELOG nhóm theo: Features, Bug Fixes, Performance, Breaking Changes, kèm link PR/commit.

## 3. Quy trình release thường

1. Code đã merge vào `main`, CI xanh, đã kiểm tra trên staging.
2. Merge PR release (release-please) → tạo tag `vX.Y.Z` + GitHub Release.
3. Pipeline deploy production từ tag ([ci-cd.md](ci-cd.md)).
4. Theo dõi metric/lỗi sau deploy.
5. Thông báo release (kênh team, release notes cho khách hàng nếu cần).

## 4. Hotfix

Lỗi nghiêm trọng trên production cần sửa ngay:

1. Tạo branch `fix/<ticket>-<mô-tả>` **từ `main`** (trunk-based: `main` luôn deploy được).
2. Sửa tối thiểu + test tái hiện lỗi; không gộp thay đổi khác.
3. PR → review nhanh (vẫn bắt buộc 1 approve) → merge → release PATCH → deploy.
4. Nếu `main` đang có thay đổi chưa sẵn sàng phát hành: tạo branch từ **tag đang chạy production**, release PATCH từ đó, rồi cherry-pick/merge fix về `main`.
5. Ghi nhận sự cố theo [incidents.md](incidents.md).

## 5. Mobile app

- Version hiển thị (`1.4.0`) theo SemVer; build number tăng mỗi lần build.
- Cập nhật nội dung (JS bundle) qua OTA (EAS Update) chỉ cho thay đổi không đụng native code.
- Có cơ chế bắt buộc cập nhật (force update) khi API cũ ngừng hỗ trợ.
