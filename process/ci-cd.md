# CI/CD

## 1. Pipeline chuẩn

```
PR mở / cập nhật
 ├─ install (frozen lockfile, cache)
 ├─ song song: format:check · lint · typecheck · test (unit + integration) · build
 ├─ size-limit / Lighthouse CI (FE)          ← performance budget
 ├─ audit dependency + secret scan
 ├─ preview deploy (FE)  → link gắn vào PR
 └─ E2E trên preview (luồng chính)

Merge vào main
 ├─ chạy lại toàn bộ check
 ├─ build artifact / Docker image (tag = commit SHA)
 ├─ deploy staging + migration DB
 ├─ smoke test staging
 └─ deploy production (tự động hoặc bấm duyệt)
       ├─ migration DB
       ├─ rollout dần (canary / rolling)
       └─ theo dõi error rate, latency 15–30 phút
```

Cấu hình workflow cơ bản: [stacks/javascript/tooling.md](../stacks/javascript/tooling.md#ci-githubworkflowsciyml).

## 2. Check bắt buộc trước khi merge

Cấu hình trong **branch protection** của `main` ([code-ownership.md](code-ownership.md#3-branch-protection)):

| Check | Bắt buộc |
|---|---|
| format, lint, typecheck | ✅ |
| test | ✅ |
| build | ✅ |
| ≥ 1 approve (+ CODEOWNERS) | ✅ |
| E2E luồng chính | ✅ với app có UI |
| size-limit / Lighthouse | ✅ khi đã có ngân sách |
| Conventional Commit cho tiêu đề PR | ✅ (squash merge dùng tiêu đề PR) |
| Lint `Dockerfile` (hadolint) | ✅ khi repo có Dockerfile |
| Lint `.env.example` (dotenv-linter) | ✅ khi repo có `.env.example` |

## 3. Quy tắc

- **CI phải nhanh**: mục tiêu < 10 phút. Dùng cache, chạy song song, Turborepo chỉ chạy phần bị ảnh hưởng.
- **CI đỏ trên `main` là ưu tiên số 1**: người gây ra sửa ngay hoặc revert.
- **Test flaky** → đánh dấu, tạo ticket, sửa trong tuần; không bấm "re-run" mãi.
- Secret chỉ để trong secret store của CI (GitHub Secrets/Environments), không in ra log.
- Build **một lần**, deploy cùng artifact lên staging rồi production (không build lại cho từng môi trường).
- Cấu hình khác nhau giữa môi trường chỉ qua biến môi trường.

Ví dụ job lint cho file hạ tầng:

```yaml
  infra-lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hadolint/hadolint-action@v3.1.0     # bắt: không pin version, chạy root, apt không dọn cache...
        with: { dockerfile: Dockerfile }
      - uses: dotenv-linter/action-dotenv-linter@v2  # bắt: key trùng, sai format, thiếu thứ tự
        with: { dotenv_linter_flags: --skip UnorderedKey }
```

> Kiểm tra phiên bản mới nhất của các action khi áp dụng.

## 4. Preview deploy

- Mỗi PR có môi trường preview (Vercel/Netlify/Cloudflare cho FE; môi trường tạm cho BE nếu khả thi).
- Link preview tự gắn vào PR; reviewer/QA/PM kiểm tra trực tiếp.
- Preview dùng dữ liệu giả hoặc staging, **không** trỏ vào production DB.

## 5. Deploy production

- Deploy trong giờ làm việc, tránh chiều thứ Sáu và trước ngày nghỉ (trừ hotfix).
- Tính năng chưa sẵn sàng → ẩn bằng [feature flag](../core/feature-flags.md), không giữ branch dài.
- Migration tương thích ngược ([architecture/database.md](../architecture/database.md#6-migration-an-toàn-không-downtime)) để có thể rollback code.

## 6. Rollback

- **Rollback code** phải làm được trong < 5 phút: redeploy artifact trước đó (Vercel "Promote", Kubernetes rollout undo, tag image cũ).
- Sự cố do tính năng mới có flag → **tắt flag trước**, rollback sau.
- Không rollback migration đã xoá dữ liệu; vì vậy xoá dữ liệu/cột chỉ làm ở bước "contract" khi đã chắc chắn.
- Sau rollback → ghi nhận theo [incidents.md](incidents.md).
