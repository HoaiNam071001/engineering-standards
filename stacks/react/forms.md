# react: Form & thông báo lỗi

Công cụ: **React Hook Form + Zod** (schema dùng chung với BE nếu có `packages/contracts`).

## 1. Cấu trúc một form

```tsx
export function CreateAddressForm({ onSuccess }: CreateAddressFormProps) {
  const form = useForm<CreateAddressInput>({
    resolver: zodResolver(createAddressSchema),
    defaultValues: EMPTY_ADDRESS,         // luôn có defaultValues
    mode: 'onTouched',                    // validate sau khi rời field lần đầu
  });
  const { mutate, isPending } = useCreateAddress();

  const handleSubmit = form.handleSubmit((values) =>
    mutate(values, {
      onSuccess,
      onError: (error) => applyServerErrors(form, error), // map lỗi server vào field
    }),
  );

  return (
    <form onSubmit={handleSubmit} noValidate>
      <FormField control={form.control} name="fullName" label={t('address.fullName')} />
      <FormField control={form.control} name="phone" label={t('address.phone')} />
      <FormRootError form={form} />
      <Button type="submit" isLoading={isPending} disabled={isPending}>{t('common.save')}</Button>
    </form>
  );
}
```

## 2. Thời điểm validate

| Thời điểm | Quy tắc |
|---|---|
| Đang gõ lần đầu | **Không** báo lỗi (gây khó chịu) |
| Rời khỏi field (blur) | Báo lỗi field đó (`mode: 'onTouched'`) |
| Sau khi đã báo lỗi | Validate lại khi gõ để lỗi biến mất ngay khi sửa đúng |
| Submit | Validate toàn bộ, **focus vào field lỗi đầu tiên** (RHF làm sẵn) |
| Server trả lỗi | Hiển thị đúng field theo `details[].field`; lỗi chung hiển thị trên đầu form |

## 3. Hiển thị lỗi

- Lỗi nằm **ngay dưới field**, màu đỏ + icon (không chỉ dựa vào màu), gắn `aria-invalid` và `aria-describedby`.
- Field bắt buộc có dấu `*` và chú thích một lần ở đầu form.
- Lỗi chung (mất mạng, lỗi server) hiển thị ở đầu form hoặc toast, **giữ nguyên dữ liệu đã nhập**.
- Form dài: có tóm tắt lỗi ở đầu, link tới từng field.

## 4. Câu chữ thông báo lỗi

| ❌ | ✅ |
|---|---|
| "Invalid input" | "Số điện thoại phải có 10 chữ số, bắt đầu bằng 0" |
| "Error 422" | "Sản phẩm này chỉ còn 2 cái, vui lòng giảm số lượng" |
| "Something went wrong" | "Không lưu được địa chỉ. Kiểm tra kết nối mạng rồi thử lại." |
| "Bạn đã nhập sai!" | "Email chưa đúng định dạng, ví dụ: ten@congty.vn" |

Nguyên tắc: nói **chuyện gì xảy ra** + **người dùng cần làm gì**; giọng trung tính, không đổ lỗi; không lộ thông tin kỹ thuật.
Message lấy từ i18n theo `error.code` từ server ([core/i18n.md](../../core/i18n.md)), không dùng `error.message` kỹ thuật.

## 5. Trạng thái submit

- Nút submit: disable + spinner khi đang gửi ([async-data.md](async-data.md#3-chống-gửi-2-lần-double-submit)).
- Thành công: toast/redirect rõ ràng; reset form nếu ở lại trang.
- Rời trang khi có thay đổi chưa lưu (form dài) → hỏi xác nhận (`formState.isDirty`).
- Không disable nút submit chỉ vì form chưa hợp lệ, vì người dùng sẽ không biết tại sao. Cho bấm và hiển thị lỗi.

## 6. Quy tắc khác

- Schema validate là **nguồn duy nhất**; không validate thủ công trong handler.
- Input đúng loại: `type="email"`, `inputMode="numeric"`, `autoComplete="tel"`.
- Mọi input có `<label>` (không dùng placeholder thay label).
- Form tách thành component con khi > ~8 field hoặc có nhiều bước (wizard: mỗi bước một schema).
- Giá trị tiền, ngày: input chuyên dụng, lưu giá trị chuẩn (số nguyên, ISO) chứ không lưu chuỗi đã format ([core/datetime-money.md](../../core/datetime-money.md)).
