# Feature flag

Feature flag cho phép merge code chưa hoàn thiện vào `main` (trunk-based), bật dần cho một nhóm người dùng, và tắt nhanh khi có sự cố mà không cần deploy lại.

## 1. Loại flag

| Loại | Mục đích | Tuổi thọ |
|---|---|---|
| **Release** | Ẩn tính năng đang làm dở / bật dần | Ngắn: **xoá trong ≤ 2 sprint** sau khi bật 100% |
| **Experiment** | A/B test | Đến khi có kết quả |
| **Ops / kill switch** | Tắt nhanh chức năng nặng hoặc phụ thuộc bên ngoài khi có sự cố | Lâu dài |
| **Permission** | Tính năng theo gói / khách hàng | Lâu dài (thực chất là phân quyền) |

## 2. Đặt tên

`<loại>.<feature>.<mô-tả>`, `kebab-case`, khai báo tập trung:

```ts
// src/constants/feature-flags.ts
export const FEATURE_FLAGS = {
  newCheckout: 'release.checkout.new-flow',
  voucherV2: 'release.voucher.v2',
  disableRecommendations: 'ops.recommendations.kill-switch',
} as const;
```

## 3. Công cụ

| Quy mô | Công cụ |
|---|---|
| Nhỏ | Biến môi trường + config (`FEATURE_NEW_CHECKOUT=true`), cần deploy để đổi |
| Vừa/lớn | Dịch vụ flag: Unleash, GrowthBook, LaunchDarkly, PostHog, Flagsmith: đổi không cần deploy, bật theo % / nhóm user |

Bọc sau một interface duy nhất để đổi công cụ không phải sửa code nghiệp vụ:
```ts
export interface FeatureFlagService {
  isEnabled(flag: FeatureFlag, context?: { userId?: string; tenantId?: string }): boolean;
}
```

## 4. Quy tắc dùng

- **Kiểm tra flag ở một chỗ cao nhất có thể** (route, entry của feature), không rải `if (flag)` khắp nơi.
  ```tsx
  // ✅ một chỗ
  export function CheckoutPage() {
    return isEnabled(FEATURE_FLAGS.newCheckout) ? <NewCheckout /> : <LegacyCheckout />;
  }
  ```
- Flag ảnh hưởng **cả FE và BE** → BE là nơi quyết định; FE đọc trạng thái từ BE.
- Kill switch có **giá trị mặc định an toàn** khi dịch vụ flag không phản hồi.
- **Test cả hai nhánh** (bật và tắt) cho release flag.
- Không dùng flag để giấu lỗ hổng bảo mật hay thay cho phân quyền thật.

## 5. Dọn flag (quan trọng nhất)

Flag cũ là nợ kỹ thuật: code hai nhánh, khó đọc, khó test.

- Khi tạo release flag → **tạo luôn ticket xoá flag**, gắn hạn.
- Bật 100% ổn định ≥ 1 tuần → xoá flag + nhánh code cũ trong một PR.
- Mỗi sprint rà danh sách flag; flag quá hạn được đưa vào [tech-debt](../process/tech-debt.md).
