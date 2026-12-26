Lab 6 - An toàn mạng và giám sát hệ thống

Họ và tên: MA THỊ THU ÁNH
MSSV: 1150070001
Lớp: 11_ĐH_TMĐT
Học phần: Thực hành Bảo mật thông tin nâng cao

 1. Giới thiệu

Bài thực hành dùng Python để:

- Xây dựng web server đơn giản và quan sát mã HTTP 200, 404.
- Tìm hiểu giao thức ARP, TCP, ICMP bằng Scapy.
- Kiểm tra trạng thái cổng mạng.
- Giám sát CPU, RAM, ổ đĩa, mạng và gửi thông báo qua Telegram.

Toàn bộ mã nguồn do em tự gõ lại theo tài liệu hướng dẫn. Em chỉ thực hành trên 127.0.0.1 và mạng Wi-Fi riêng của mình.

 2. Môi trường

- Windows 10/11
- Python 3.12
- Visual Studio Code
- Npcap (cần cho các bài dùng Scapy)
- Thư viện: scapy, requests, psutil, python-telegram-bot (ghi trong requirements.txt)

3. Cài đặt

Mở thư mục Lab06 bằng VS Code, mở Terminal (PowerShell) rồi chạy:


py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m pip check


Kiểm tra môi trường:


.\.venv\Scripts\python.exe .\kiem_tra_moi_truong.py


 4. Cấu trúc thư mục


Lab06/
  requirements.txt
  hello.py                    chương trình đầu tiên
  python_co_ban.py            biến, điều kiện, vòng lặp, hàm, từ điển, try/except
  kiem_tra_moi_truong.py      kiểm tra Python, thư viện và Npcap
  webserver/                  Bài 01
    webserver_b1.py           bậc 1: trả văn bản
    webserver.py              bậc 2: phân nhánh đường dẫn, mã 200/404
    webserver-html.py         bậc 3: trả trang HTML
    index.html
    admin.html
  netscanner/                 Bài 02
    network_scanner.py        ARP hỏi MAC của gateway
  netcapture/                 Bài 03
    network_capture.py        bắt gói TCP trên loopback
  portscanner/                Bài 04
    port_scanner.py           kiểm tra cổng 80, 443, 8080
  icmp/                       Bài 05
    icmp_listen.py            bắt gói ping (Type 8, Type 0)
    icmp_change.py            sửa payload trên bản sao ICMP
  monitor/                    Bài 06
    monitor_b1.py             đo CPU, RAM
    monitor.py                ghi 3 mẫu vào system_monitor.log
    get_chat_id.py            lấy Chat ID Telegram
    send_test.py              gửi tin thử
    monitor-bot.py            gửi 3 mẫu CPU/RAM qua Telegram
  mo_rong/                    phần mở rộng
    port_gui.py               giao diện Tkinter kiểm tra cổng


5. Cách chạy

Tất cả lệnh chạy từ thư mục Lab06, dùng Python trong .venv.

Bài 01:


.\.venv\Scripts\python.exe .\webserver\webserver.py
.\.venv\Scripts\python.exe .\webserver\webserver-html.py


Mở http://127.0.0.1:8080/ , /admin, /missing để xem kết quả. Nhấn Ctrl+C để dừng server.

Bài 02 (cần Npcap):


.\.venv\Scripts\python.exe .\netscanner\network_scanner.py

Bài 03: chạy webserver-html.py ở Terminal A, sau đó ở Terminal B:


.\.venv\Scripts\python.exe .\netcapture\network_capture.py


Trong 30 giây, mở http://127.0.0.1:8080/admin trên trình duyệt.

Bài 04:


.\.venv\Scripts\python.exe .\portscanner\port_scanner.py


Chạy hai lần: khi server đang chạy và sau khi đã dừng server.

Bài 05: chạy chương trình nghe trước, rồi ping trong 30 giây.


.\.venv\Scripts\python.exe .\icmp\icmp_listen.py
ping -n 4 127.0.0.1
.\.venv\Scripts\python.exe .\icmp\icmp_change.py


Bài 06:


.\.venv\Scripts\python.exe .\monitor\monitor_b1.py
.\.venv\Scripts\python.exe .\monitor\monitor.py
.\.venv\Scripts\python.exe .\monitor\get_chat_id.py
.\.venv\Scripts\python.exe .\monitor\send_test.py
.\.venv\Scripts\python.exe .\monitor\monitor-bot.py


Phần mở rộng:


.\.venv\Scripts\python.exe .\mo_rong\port_gui.py


6. Lưu ý

- Port mặc định của web server là 8080. Nếu bị chiếm, đặt biến môi trường LAB6_PORT sang cổng khác (ví dụ 18080) trước khi chạy.
- Token bot và Chat ID Telegram không ghi trong mã nguồn. Chương trình hỏi khi chạy (token nhập ẩn), nên không có thông tin đăng nhập nào trong file nộp.
- icmp_change.py chỉ sửa gói trong bộ nhớ và lưu ra file icmp_modified.pcap, không gửi gói đã sửa lên mạng.
- Các file .pcap và system_monitor.log được tạo ra khi chạy chương trình, không đưa vào file ZIP nộp bài.
- Bài 02 chỉ gửi một yêu cầu ARP tới gateway của mạng Wi-Fi riêng của em.
