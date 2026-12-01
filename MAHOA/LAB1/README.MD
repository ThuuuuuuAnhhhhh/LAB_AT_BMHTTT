# LAB 1 – Mã hóa đối xứng cổ điển

Sinh viên: Ma Thị Thu Ánh – MSSV 115007001 – Lớp 11_ĐH_TMDT
Công nghệ: Java 17, Swing (NetBeans 25), Maven, SQL Server Express

## Chương trình làm gì?

Mã hóa và giải mã văn bản bằng 6 thuật toán cổ điển, lưu lịch sử vào SQL Server, và có phần thử "tấn công" mật mã.

| Thuật toán | Khóa mẫu | HELLO → kết quả |
|---|---|---|
| Caesar | 3 | KHOOR |
| Vigenère | KEY | RIJVS |
| Rail Fence | 3 | (HELLO WORLD → HOREL OLLWD) |
| Playfair | KEYWORD | (HELLOWORLD → GYIZSCOKCFBU) |
| Transposition | 2,3,1 | (BAOMAT → AAOTBM) |
| Autokey | KEY | RIJSS |

 Các form chính

- frm_Menu: menu chính, bấm nút để mở từng form. Chạy file này đầu tiên.
- frm_Caesar, frm_Vigenere, frm_RailFence, frm_Playfair, frm_Transposition, frm_Autokey: mỗi form một thuật toán (Encrypt, Decrypt, mở/lưu file).
- frm_TongHop: chọn thuật toán bằng ô combo, lưu lịch sử vào SQL Server.
- frm_KetNoiSQL / frm_LichSu: kết nối database và xem bảng lịch sử.
- frm_TanCong: 3 kiểu tấn công – vét cạn Caesar, thống kê tần suất, biết trước bản rõ (Vigenère).

 Cách chạy

1. Mở NetBeans → File → Open Project → chọn thư mục `C:\BaoMat\LAB1_MaHoaCoDien`.
2. Chuột phải project → Clean and Build (phải ra BUILD SUCCESS).
3. Mở `frm_Menu.java` → Run Fil (Shift+F6).

 Kết nối SQL Server (chỉ cần khi dùng lịch sử)

| Mục | Giá trị |
|---|---|
| Server | 127.0.0.1 |
| Port | 14333 |
| Database | LAB1_MaHoaCoDien |
| User | lab1_user |
| Password | nhập mật khẩu đã tạo (chương trình không lưu, mỗi lần chạy phải nhập lại) |

Cách dùng: mở frm_TongHop → bấm Kết nối SQL Server → nhập mật khẩu → Test Connection → mã hóa → bấm Xem lịch sử.
Lịch sử nằm trong bảng `dbo.history`. Xem bằng SSMS: `SELECT * FROM dbo.history;`

 Cấu trúc code (package `week_01`)

- `Cipher.java`: thuật toán của từng loại mật mã.
- `CipherTongHop.java`: gọi đúng thuật toán theo tên.
- `AttackDemos.java`: 3 hàm tấn công.
- `DbConfig.java`, `HistoryDao.java`: kết nối và ghi/đọc lịch sử SQL Server (dùng PreparedStatement).
- `FileTextIO.java`: đọc/ghi file văn bản.

Lưu ý

- Chỉ nhập chữ A–Z không dấu cho Vigenère, Playfair, Autokey.
- Mật mã cổ điển dễ bị phá, chỉ dùng để học, không dùng bảo vệ dữ liệu thật.
- Nếu không kết nối được SQL Server: kiểm tra dịch vụ SQL Server (SQLEXPRESS) đang Running.
