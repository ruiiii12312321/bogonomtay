# Word Macro: Auto áp dụng font Arial Nôm Tày

Mục tiêu: tự động ép font `Arial Nôm Tày` cho mọi nội dung nhập vào Word (gõ mới, dán, chỉnh sửa), chạy offline, không cần thao tác thủ công.

## Cách cài (khuyến nghị: Global Template .dotm)

1. Word → `File` → `Options` → `Trust Center` → `Trust Center Settings…`
2. `Macro Settings` → chọn `Disable all macros with notification` (hoặc mức phù hợp), và bật `Trust access to the VBA project object model`.
3. Word → `Developer` → `Visual Basic`
4. `Normal` (global template) → `Insert`:
   - `Class Module` → import file [clsNomTayEvents.cls](file:///d:/autohotkey/word_addin/clsNomTayEvents.cls)
   - `Module` → import file [modNomTayFont.bas](file:///d:/autohotkey/word_addin/modNomTayFont.bas)
5. Trong `ThisDocument` của `Normal.dotm`, import [ThisDocument.cls](file:///d:/autohotkey/word_addin/ThisDocument.cls)
6. Lưu `Normal.dotm`, đóng Word và mở lại Word.

Khi mở Word, macro sẽ tự chạy và ép font.

## Kiểm tra font có tồn tại

Nếu máy chưa cài font `Arial Nôm Tày`, macro sẽ hiện cảnh báo.

## Phím tắt dán (để đảm bảo dán cũng bị ép font)

- `Ctrl+V` và `Shift+Insert` → gọi macro `PasteNomTay` và ép font cho đoạn vừa dán
- `Ctrl+Shift+V` → dán Text Only rồi ép font (`PasteNomTayKeepTextOnly`)

## Bật/tắt nhanh

Trong cửa sổ VBA (Alt+F11) → chạy macro:
- `StartNomTayEnforcer`
- `StopNomTayEnforcer`

