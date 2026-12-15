# Order Management - bản portable Windows

Bản portable chạy không cần Docker. Gói phát hành chứa PHP, MariaDB, mã nguồn và launcher `OrderManagement.exe`.

Tạo gói bằng PowerShell tại thư mục gốc:

```powershell
powershell -ExecutionPolicy Bypass -File .\portable\build-portable.ps1
```

Kết quả nằm trong `portable\dist\OrderManagement`. Chép nguyên thư mục đó sang máy Windows khác và chạy `OrderManagement.exe`; website mở tại `http://127.0.0.1:8088`.

Dữ liệu nằm ở `data\mysql`, không xóa thư mục này nếu muốn giữ dữ liệu.

## Build trên GitHub

Workflow `.github/workflows/build-portable.yml` sẽ build trên Windows runner và tạo `OrderManagement-Windows.zip`. Sau khi push code, vào tab **Actions**, chạy workflow **Build Windows portable package**, rồi tải artifact ZIP. Nếu push một tag dạng `v1.0.0`, workflow cũng tự chạy để bạn dùng gói đó tạo GitHub Release.
