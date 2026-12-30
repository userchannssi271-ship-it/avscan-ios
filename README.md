# AVScan iOS App

Ứng dụng iOS gọn nhẹ chỉ mở và khóa cố định tại `https://avscan.cc/`, tự động bắt mã phim sau khi scan ảnh và mở tìm kiếm ngay mã đó trên **Cốc Cốc**.

## Trình tự hoạt động
1. Mở app → giao diện `https://avscan.cc/` đã tải sẵn ngay trên màn hình (khóa tên miền, chặn pop-up/trang lạ).
2. Tải ảnh lên để scan tìm mã phim.
3. App tự động quét và nhận diện mã phim hiển thị trên kết quả (nếu ra nhiều mã sẽ hiện dãy thẻ chọn nhanh ngay trên thanh dưới; hoặc bạn chỉ cần bấm nút Copy / bôi đen mã nào trên web là app tự chọn đúng mã đó).
4. Bấm nút xanh **`Cốc Cốc: <MÃ PHIM>`** → lập tức chuyển sang trình duyệt **Cốc Cốc** và tìm kiếm đúng mã phim đó (`https://coccoc.com/search?query=<MÃ PHIM>`, có thể đổi sang tìm bằng Google trong nút bút chì nếu muốn).

## Cách build file `.ipa` miễn phí (không cần máy Mac)
1. Đẩy toàn bộ thư mục này lên 1 repository GitHub (nhánh `main`).
2. Vào tab **Actions** → chạy workflow **Build iOS IPA**.
3. Sau 2–3 phút, tải artifact **AVScan-iOS-IPA** (`AVScan.ipa`).
4. Cài file `AVScan.ipa` lên iPhone bằng **Sideloadly**, **AltStore**, hoặc **SideStore**.

## Cài đặt khuyến nghị trên iPhone
Vào **Cài đặt → Ứng dụng → Cốc Cốc → Ứng dụng trình duyệt mặc định → chọn Cốc Cốc** để nút **Mở Cốc Cốc** luôn mở thẳng vào ứng dụng Cốc Cốc 100%.
