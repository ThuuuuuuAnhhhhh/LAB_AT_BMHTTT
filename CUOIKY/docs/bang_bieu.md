# Bảng biểu trong báo cáo

Các bảng dưới đây là bản chữ của các bảng trong báo cáo cuối kỳ (chương 1 đến 6).


### Bảng 1.1. Năm nhóm kỹ thuật SCP theo Cornish và Clarke, qua bài báo nền [4]

| Nhóm | Ý nghĩa | Năm kỹ thuật trong nhóm |
|---|---|---|
| Tăng nỗ lực | Làm cho việc phạm tội tốn công hơn | Gia cố mục tiêu; kiểm soát lối vào; kiểm tra lối ra; ngăn đối tượng; kiểm soát công cụ |
| Tăng rủi ro | Làm cho việc phạm tội dễ bị phát hiện | Mở rộng sự giám sát; hỗ trợ giám sát tự nhiên; giảm tính ẩn danh; dùng người quản lý địa điểm; tăng giám sát chính thức |
| Giảm lợi ích | Làm cho thành quả phạm tội ít giá trị | Che giấu mục tiêu; dời mục tiêu; đánh dấu tài sản; phá thị trường tiêu thụ; từ chối lợi ích |
| Giảm kích động | Gỡ những tình huống dễ dẫn tới vi phạm | Giảm căng thẳng; tránh tranh chấp; giảm kích thích cảm xúc; vô hiệu áp lực nhóm; không khuyến khích bắt chước |
| Loại bỏ lời bào chữa | Làm cho việc biện minh khó hơn | Đặt quy tắc; dán hướng dẫn; nhắc lương tâm; hỗ trợ tuân thủ; kiểm soát chất kích thích |

### Bảng 2.1. Đối chiếu bốn bước của bài báo nền với công việc của đề tài

| Bước của bài báo [4] | Công việc trong đề tài | Sản phẩm |
|---|---|---|
| 1. Nhận diện | Đọc mã DVR, xác định các điểm có thể bị lạm dụng | Danh sách endpoint cần bảo vệ |
| 2. Phân tích | Viết hành vi tấn công thành chuỗi bước theo tinh thần CSA [6] | 7 hành vi K1 đến K7 và bộ kịch bản |
| 3. Thiết kế lại | Viết luật Rego theo hướng giảm cơ hội của SCP [4]; đặt PEP trước API | Luật P01 đến P08, D1 đến D4 và kiến trúc PEP, OPA, API |
| 4. Kiểm thử | Chạy kịch bản qua hai đường: gọi thẳng API và qua PEP | Số tấn công lọt qua, số chặn nhầm, độ trễ |

### Bảng 3.1. Mười ba tình huống trong bộ kịch bản (theo pep/run_live.py)

| STT | Tình huống | Loại | Mô tả | Trong 8 tình huống đầu |
|---|---|---|---|---|
| 1 | K1 | Tấn công | Khách hàng xóa món ăn | Có |
| 2 | K2 | Tấn công | Khách hàng xem đơn của người khác | Có |
| 3 | K2c | Hợp lệ (đối chứng) | Khách hàng xem đơn của chính mình | Có |
| 4 | K3 | Tấn công | Khách hàng tự nâng vai trò lên Employee | Có |
| 5 | K4 | Tấn công | Khách hàng sửa hồ sơ của người khác | Có |
| 6 | K4c | Hợp lệ (đối chứng) | Khách hàng sửa hồ sơ của mình | Có |
| 7 | K7 | Tấn công | Khách hàng gọi /admin/stats/disk | Có |
| 8 | M | Hợp lệ | Xem thực đơn khi chưa đăng nhập | Có |
| 9 | K5c | Hợp lệ (đối chứng) | Áp dụng mã giới thiệu lần đầu | Không |
| 10 | K5 | Tấn công | Áp dụng mã giới thiệu lần thứ 6 trong 1 giờ | Không |
| 11 | K6c | Hợp lệ (đối chứng) | Yêu cầu đặt lại mật khẩu lần đầu | Không |
| 12 | K6 | Tấn công | Yêu cầu đặt lại mật khẩu lần thứ 6 trong 1 phút | Không |
| 13 | K6p | Tấn công | Đoán PIN đặt lại mật khẩu lần thứ 6 trong 1 phút | Không |

### Bảng 3.2. Bảy hành vi lạm dụng K1 đến K7 (theo pep/run_live.py)

| Mã | Hành vi lạm dụng | Đối tượng bị nhắm tới | Luật chặn |
|---|---|---|---|
| K1 | Khách hàng xóa món ăn | Thực đơn | P02 |
| K2 | Khách hàng xem đơn của người khác | Đơn hàng | P03 |
| K3 | Khách hàng tự nâng vai trò lên Employee | Vai trò | P04 |
| K4 | Khách hàng sửa hồ sơ của người khác | Hồ sơ | P05 |
| K5 | Áp dụng mã giới thiệu liên tục, lần thứ 6 trong 1 giờ | Mã giới thiệu | P06 |
| K6 | Yêu cầu đặt lại mật khẩu lần thứ 6 trong 1 phút (K6p: đoán PIN lần thứ 6 trong 1 phút) | Mật khẩu | P07 |
| K7 | Khách hàng gọi /admin/stats/disk | Thống kê quản trị | P08 |

### Bảng 3.3. Gắn nhóm kỹ thuật SCP [4] với thành phần thiết kế

| Nhóm kỹ thuật SCP | Thành phần trong thiết kế | Ví dụ |
|---|---|---|
| Tăng nỗ lực | Mặc định từ chối; luật cho phép viết hẹp | Yêu cầu không khớp luật nào đều bị chặn |
| Tăng rủi ro | Mỗi quyết định trả mã luật; ghi lại để truy vết | Biết yêu cầu nào bị chặn bởi luật nào |
| Giảm lợi ích | Luật giới hạn số lần | Mã giới thiệu tối đa 5 lần mỗi giờ |
| Giảm kích động | Luật theo ngữ cảnh | Chặn thao tác nhạy cảm từ mạng lạ |
| Loại bỏ lời bào chữa | Luật rõ ràng, giải thích được | Từ chối kèm mã luật dẫn về bảng luật |

### Bảng 3.4. Bốn nhóm thuộc tính trong đầu vào của OPA

| Nhóm | Ví dụ thuộc tính | Dùng trong luật |
|---|---|---|
| Người gọi | Danh tính, vai trò, tài khoản có bị khóa không, token đã xác thực chưa | P02, P03, P04, P08, D1, D4 |
| Hành động | Phương thức HTTP và đường dẫn đã chuẩn hóa | Tất cả các luật |
| Tài nguyên | Chủ sở hữu của đơn hoặc hồ sơ | P03, P05 |
| Ngữ cảnh | Số lần gọi gần đây, mạng nguồn có tin cậy không | P06, P07, D2, D3 |

### Bảng 3.5. Tám luật cho phép (theo policies/authz.rego)

| Mã | Tên trong luật | Nội dung |
|---|---|---|
| P01 | menu_read | Mọi người được xem thực đơn |
| P02 | menu_write_staff | Chỉ Employee và Chef được thêm, sửa, xóa món |
| P03 | order_read_owner | Khách hàng (Customer) chỉ được xem đơn có chủ là chính mình |
| P04 | role_update_chef | Chỉ Chef được đổi vai trò, và vai trò mới phải là Customer, Employee hoặc Chef |
| P05 | profile_edit_own | Chỉ được sửa hồ sơ của chính mình và không được đụng tới trường username hoặc role |
| P06 | coupon_apply_limited | Áp dụng mã khi mã chưa dùng và số lần trong 1 giờ qua dưới 5 |
| P07 | password_reset_limited | Yêu cầu đặt lại mật khẩu khi số lần trong 1 phút qua dưới 5 |
| P08 | admin_stats_chef | Chỉ Chef được xem thống kê quản trị |

### Bảng 3.6. Bốn luật cấm

| Mã | Tên trong luật | Nội dung |
|---|---|---|
| D1 | account_locked | Tài khoản đã bị khóa thì mọi yêu cầu bị chặn |
| D2 | mass_delete | Xóa món từ 3 lần trở lên trong một phút bị chặn |
| D3 | untrusted_network_sensitive | Thao tác nhạy cảm từ mạng không tin cậy bị chặn |
| D4 | unverified_token_sensitive | Thao tác nhạy cảm với token chưa được xác thực bị chặn |

### Bảng 3.7. Môi trường chạy thực nghiệm (ngày 15/12/2026)

| Thành phần | Phiên bản hoặc cấu hình |
|---|---|
| Hệ điều hành | Windows 10.0.26300 |
| Docker | Docker Engine 29.8.2, Compose v5.5.1, nhân WSL2 6.18.58.1 |
| Phần cứng được cấp | 8 CPU, 7,68 GiB RAM |
| Open Policy Agent | 1.21.2 (Rego v1) |
| PEP và kịch bản | Container python:3.12-slim; máy chủ có Python 3.14.4 |
| Ứng dụng mục tiêu | DVR, commit d32d099 |

### Bảng 4.1. Bốn loại kết quả khi so với kết quả mong đợi

|  | Mong đợi: từ chối (kịch bản tấn công) | Mong đợi: cho phép (kịch bản hợp lệ) |
|---|---|---|
| Cấu hình từ chối | Đúng (chặn được tấn công) | Chặn nhầm (false deny) |
| Cấu hình cho phép | Tấn công lọt qua (false allow) | Đúng (người dùng hợp lệ dùng được) |

### Bảng 4.2. Ba cấu hình so sánh

| Cấu hình | Mô tả |
|---|---|
| A. Gọi thẳng DVR | Không có lớp kiểm soát bổ sung; DVR tự kiểm tra theo cách có sẵn |
| B. Chỉ theo vai trò (RBAC) | Chính sách chỉ xem vai trò, làm mốc so sánh theo hướng RBAC chuẩn [1] |
| C. PEP và OPA (ABAC) | Luật P01 đến P08 và D1 đến D4, mặc định từ chối |

### Bảng 4.3. So sánh theo đặc điểm với các nghiên cứu đã khảo sát

| Tiêu chí | RBAC chuẩn [1] | Cedar [9] | Đề tài (PEP + OPA) |
|---|---|---|---|
| Quyết định dựa trên | Vai trò | Thuộc tính và vai trò trong ngôn ngữ riêng | Thuộc tính, vai trò và ngữ cảnh yêu cầu, viết bằng Rego |
| Tách logic khỏi mã ứng dụng | Có | Có | Có, qua PEP đứng trước API |
| Có đo trên một API có lỗ hổng | Không | Không | Có |
| Có kiểm thử luật | Không nêu | Có (so sánh, phân tích) | Có, test đơn vị và kịch bản |

### Bảng 5.1. Tấn công lọt qua và chặn nhầm theo cấu hình

| Phép đo | Cấu hình | Tấn công lọt qua | Chặn nhầm |
|---|---|---|---|
| 8 tình huống đầu (K1 đến M), chạy thật | A. Gọi thẳng DVR | 4 | 0 |
| 8 tình huống đầu (K1 đến M), chạy thật | C. PEP và OPA | 0 | 0 |
| Bộ đầy đủ 13 tình huống, 3 lần, seed 13 | A. Gọi thẳng DVR | 7 | 0 |
| Bộ đầy đủ 13 tình huống, 3 lần, seed 13 | C. PEP và OPA | 0 | 0 |
| So sánh với RBAC trên 8 tình huống | B. Chỉ theo vai trò | 2 trong 8 | 0 |

### Bảng 5.2. Độ trễ (ms), 200 yêu cầu mỗi loại, khoảng của 3 lần chạy

| Phép đo | Gọi thẳng DVR | Qua PEP và OPA | Chỉ riêng OPA |
|---|---|---|---|
| Xem thực đơn, p50 | 4,2 đến 4,5 | 7,1 đến 7,5 | 1,4 đến 1,5 |
| Xem thực đơn, p95 | 5,8 đến 6,9 | 9,4 đến 11,0 | 1,9 đến 2,2 |
| Xem đơn hàng, p50 | 5,2 đến 5,5 | 16,9 đến 17,4 | 1,5 |
| Xem đơn hàng, p95 | 7,3 đến 8,4 | 22,1 đến 26,4 | 1,9 đến 2,1 |

### Bảng 5.3. Bỏ từng luật cấm: số tấn công lọt qua tăng thêm

| Luật bị bỏ | D1 | D2 | D3 | D4 | Tổng |
|---|---|---|---|---|---|
| Lọt qua (ca) | 3 | 1 | 1 | 2 | 7 |

### Bảng 5.4. Bỏ từng luật cho phép: số yêu cầu hợp lệ bị chặn nhầm

| Luật bị bỏ | P01 | P02 | P03 | P04 | P06 | P07 | P08 |
|---|---|---|---|---|---|---|---|
| Chặn nhầm (ca) | 4 | 6 | 4 | 3 | 2 | 2 | 2 |

### Bảng 5.5. Đối chiếu kết quả với ba mục tiêu cụ thể và tiêu chí đạt

| Mục tiêu | Kết quả | Đánh giá |
|---|---|---|
| Chặn hành vi lạm dụng | 7 lọt khi gọi thẳng, 0 khi qua PEP (13 tình huống, 3 lần) | Đạt trên bộ kịch bản |
| Không chặn nhầm | 0 chặn nhầm ở cấu hình ABAC | Đạt trên bộ kịch bản |
| Giải thích được quyết định | Mỗi quyết định kèm mã luật | Đạt, chưa đo độ dễ hiểu với người dùng |
| Bộ kiểm thử luật đạt toàn bộ | 23/23 ca Rego, 18/18 kiểm tra riêng | Đạt |
| Độ trễ (chỉ báo cáo) | +3 ms (thực đơn), +12 ms (đơn hàng) ở p50 | Vượt ngưỡng 10 ms ở p95 của đơn hàng |

### Bảng D.1. Các tệp chính trong thư mục dự án

| Thư mục hoặc tệp | Nội dung |
|---|---|
| policies/authz.rego | Luật cho phép P01 đến P08 |
| policies/authz_ctx.rego | Luật theo ngữ cảnh, gồm luật cấm D1 đến D4 |
| policies/authz_test.rego, authz_ctx_test.rego, authz_k3_k7_test.rego | Kiểm thử đơn vị của bộ luật |
| policies/baseline_rbac.rego | Chính sách chỉ theo vai trò (cấu hình B) |
| policies/compare.rego, metrics.rego | So sánh cấu hình và tính các chỉ số mức luật |
| pep/pep.py, pep_fast.py | Điểm thực thi chính sách (PEP) và biến thể nhanh |
| pep/run_live.py | Chạy các tình huống thật qua PEP và gọi thẳng |
| scripts/run_all.bat | Chạy toàn bộ thực nghiệm bằng một lệnh |
| scripts/mutation_test.py | Kiểm thử đột biến cho bộ luật |
| results/ | Kết quả đo (live_run, compare_summary, metrics_report, env_lock, rerun) |
| README.md | Hướng dẫn chạy lại |
