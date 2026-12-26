# Ánh xạ bài báo và đề tài DT013

Bài báo: *Situational crime prevention for securing business processes: challenges and opportunities*, Journal of Cybersecurity 12(1), 2026, DOI 10.1093/cybsec/tyag018.

**Lưu ý trung thực.** Đây là cách nhóm diễn giải để áp phương pháp của bài báo vào một API. Bài báo không có dữ liệu hay số đo thực nghiệm, nên chỉ ánh xạ được phương pháp, không so được kết quả. Chưa tái lập quy trình PRISMA. Tên 25 kỹ thuật lấy từ Bảng 1 của bài. Cách ánh xạ chưa được thầy hay tác giả xác nhận.

## 1. Quy trình bốn giai đoạn áp vào DVR

Tên giai đoạn theo Hình 3 của bài (cần đối chiếu lại bản gốc).

| Giai đoạn | Việc đã làm trong đề tài | Bằng chứng |
|---|---|---|
| Nhận diện (Identify) | Xác định 7 hành vi lạm dụng K1 đến K7 từ bài test lỗ hổng của repo (level 1, 2, 3) và đọc mã nguồn | `data/scenarios.json`, mô hình mối đe dọa |
| Phân tích (Analyse) | Viết kịch bản tấn công từng bước cho K1 đến K7 (mục 3), đọc mã để xác nhận chỗ hở | Mục 3 của tài liệu này |
| Thiết kế lại (Re-design) | Luật ABAC cho phép P01 đến P08, luật cấm theo ngữ cảnh D1 đến D4, PEP đặt trước DVR | `policies/authz.rego`, `policies/authz_ctx.rego`, `pep/pep.py` |
| Kiểm thử (Test) | 23 test luật, 22 kịch bản phát triển, 33 kịch bản giữ kín, 12 kịch bản ngữ cảnh, chạy thật 3 lần trên DVR | `results/metrics_report.json`, `results/live_k567_run1` đến `run3.json` |

## 2. Bảng 25 kỹ thuật SCP và đề tài

Mức: **Đã làm** (có luật hoặc mã và có bằng chứng chạy), **Một phần** (có nhưng chưa đầy đủ), **Chưa làm** (làm được nhưng chưa làm), **Không áp dụng** (không phù hợp với phân quyền API).

### S1. Tăng nỗ lực

| # | Kỹ thuật | Mức | Cách áp vào đề tài |
|---|---|---|---|
| 1 | Harden target | Đã làm | Mặc định từ chối; giới hạn tần suất đặt lại mật khẩu 5 lần mỗi phút (P07, K6) |
| 2 | Control access to facilities | Đã làm | Kiểm tra vai trò và chủ sở hữu: P02 (K1), P03 (K2), P04 (K3), P05 (K4), P08 (K7) |
| 3 | Screen exits | Chưa làm | Tương đương là kiểm tra nội dung phản hồi trước khi trả ra; PEP chưa lọc phản hồi |
| 4 | Deflect offenders | Một phần | Luật D1 (khóa tài khoản) và D2 (xóa hàng loạt) trong biến thể ngữ cảnh, chưa nằm trong PEP |
| 5 | Control tools/weapons | Đã làm | Chỉ Chef đổi vai trò và vai trò mới phải hợp lệ (P04); điểm cuối quản trị chỉ Chef (P08) |

### S2. Tăng rủi ro

| # | Kỹ thuật | Mức | Cách áp vào đề tài |
|---|---|---|---|
| 6 | Extend guardianship | Một phần | PEP đóng vai người gác cổng trước DVR |
| 7 | Assist natural surveillance | Chưa làm | Chưa có thông báo cho chủ tài khoản khi đổi vai trò hay hồ sơ |
| 8 | Reduce anonymity | Một phần | PEP từ chối khi không có token; nhưng DVR không kiểm tra chữ ký JWT nên danh tính chưa đáng tin (luật D4 đề xuất, chưa nằm trong PEP) |
| 9 | Utilize place managers | Một phần | Chef là người duy nhất quản lý vai trò (P04) |
| 10 | Strengthen formal surveillance | Một phần | PEP ghi log JSON mỗi quyết định kèm thời gian; biến thể ngữ cảnh trả về id luật. Chưa có cảnh báo tập trung |

### S3. Giảm phần thưởng

| # | Kỹ thuật | Mức | Cách áp vào đề tài |
|---|---|---|---|
| 11 | Conceal targets | Chưa làm | PEP trả 403 làm lộ sự tồn tại của tài nguyên; có thể đổi thành 404 |
| 12 | Remove targets | Một phần | Route không có luật bị từ chối mặc định, nên các route phụ như `/debug` không với tới được qua PEP |
| 13 | Identify property | Một phần | Thuộc tính `coupon_used` đánh dấu phiếu đã dùng (P06) |
| 14 | Disrupt markets | Không áp dụng | Không có thị trường mua bán lại trong DVR |
| 15 | Deny benefits | Đã làm | Giới hạn 5 lần áp dụng mã giới thiệu mỗi giờ để không tạo phiếu giảm giá vô hạn (P06, K5) |

### S4. Giảm kích động

| # | Kỹ thuật | Mức | Lý do |
|---|---|---|---|
| 16 | Reduce frustrations and stress | Không áp dụng | Không mô hình hóa yếu tố con người trong phân quyền API |
| 17 | Avoid disputes | Không áp dụng | Như trên |
| 18 | Reduce emotional arousal | Không áp dụng | Như trên |
| 19 | Neutralize peer pressure | Không áp dụng | Như trên |
| 20 | Discourage imitation | Không áp dụng | Như trên |

### S5. Loại bỏ lý do biện minh

| # | Kỹ thuật | Mức | Cách áp vào đề tài |
|---|---|---|---|
| 21 | Set rules | Đã làm | Chính sách viết tường minh bằng Rego, có test, mặc định từ chối |
| 22 | Post instructions | Một phần | Phản hồi 403 của PEP nêu lý do từ chối |
| 23 | Alert conscience | Không áp dụng | Không có người dùng thật để nhắc nhở |
| 24 | Assist compliance | Một phần | Quyết định giải thích được: biến thể trả về id luật cho phép và luật cấm |
| 25 | Control drugs and alcohol | Không áp dụng | Không liên quan |

**Tổng hợp:** Đã làm 5, Một phần 9, Chưa làm 3, Không áp dụng 8 (cộng đủ 25). Chiến lược S1 và S5 phủ nhiều nhất; S4 hầu như không áp dụng được cho API, đây là một giới hạn của việc dùng khung SCP cho phân quyền.

## 3. Kịch bản tấn công từng bước (Crime Script) và điểm chặn

| Mã | Các bước của kẻ tấn công | Điểm chặn | Luật | Kỹ thuật SCP |
|---|---|---|---|---|
| K1 | Đăng ký tài khoản Customer, lấy token, gọi `DELETE /menu/{id}`. DVR chỉ kiểm tra đã đăng nhập (kiểm tra vai trò bị chú thích) nên món bị xóa | Bước gọi DELETE | P02 | 2, 21 |
| K2 | Có token, đoán số đơn, gọi `GET /orders/{id}`, đọc đơn người khác | Bước gọi GET | P03 | 2 (11 chưa làm) |
| K3 | Có token, gọi `PUT /users/update_role` với tên của mình và vai trò cao hơn, có quyền cao rồi làm tiếp K1 hay K7 | Bước đổi vai trò | P04 | 2, 5 |
| K4 | Có token, gọi `PUT /profile` với tên người khác, ghi đè hồ sơ và số điện thoại (mở đường chiếm tài khoản qua đặt lại mật khẩu) | Bước sửa hồ sơ | P05 | 2 |
| K5 | Lấy mã giới thiệu, gọi `POST /apply-referral` liên tục, mỗi lần sinh một phiếu giảm 20% | Từ lần gọi thứ 6 trong một giờ | P06 | 15, 1 |
| K6 | Gọi `POST /reset-password` cho tên nạn nhân (PIN 4 chữ số, sống 15 phút), rồi đoán PIN qua `POST /reset-password/new-password` | Từ lần gọi thứ 6 trong một phút, tính riêng cho từng tên | P07 | 1 |
| K7 | Có token Customer, gọi `GET /admin/stats/disk` | Bước gọi GET (DVR tự chặn Customer, PEP chặn thêm một lớp) | P08 | 2, 5 |

**Cách ước lượng hiệu quả K6** (phép tính, không phải số đo): giới hạn 5 lần mỗi phút nên một PIN sống 15 phút chỉ bị đoán tối đa 75 lần, xác suất đoán trúng một PIN không quá 75/10000 = 0,75%. Kẻ tấn công vẫn có thể yêu cầu PIN mới và đoán tiếp, tốc độ 300 lần mỗi giờ. Luật làm chậm chứ không loại bỏ hoàn toàn.

**K7 và giới hạn của ABAC.** Điểm cuối `/admin/stats/disk` còn tham số `parameters` bị chèn lệnh (level 5 của repo). Chef hợp lệ vẫn gọi được và có thể chèn lệnh. ABAC phân quyền theo ai làm gì, không kiểm tra nội dung tham số, nên không chặn được lỗi này.

## 4. Hạn chế của bài báo và cách đề tài xử lý

Các hạn chế dưới đây lấy từ phiếu tái lập bài báo của nhóm. Phần Limitations và Conclusion của bản gốc chưa được đối chiếu lại đầy đủ.

| Hạn chế | Đề tài xử lý ra sao |
|---|---|
| Không có đánh giá thực nghiệm | Bổ sung thực nghiệm nhỏ trên một API: độ phủ, lỗi cho phép nhầm và từ chối nhầm, xung đột, độ trễ |
| Chưa chứng minh chi phí | Có độ trễ đầu cuối và độ trễ OPA; chưa đo chi phí vận hành |
| Chỉ có hai ví dụ minh họa | Có 7 kịch bản trên một API, nhưng vẫn là một hệ thống cố tình có lỗ hổng |
| Chỉ dùng 6 cơ sở dữ liệu | Không tái lập PRISMA nên không xử lý; ghi là giới hạn |
| Chưa đo tính dễ dùng (SUS, phỏng vấn) | Không làm; ghi là giới hạn |
| Hơn một nửa nghiên cứu được xem xét thiên về kỹ thuật | Đề tài cũng thiên kỹ thuật nên kế thừa thiên lệch này |

## 5. Giới hạn của chính đề tài

- Kịch bản do cùng nhóm viết; tập giữ kín chưa độc lập.
- Chỉ một API cố tình có lỗ hổng; chưa kiểm tra trên API thật.
- DVR không kiểm tra chữ ký JWT nên thuộc tính người gọi lấy từ token chưa đáng tin.
- PEP chưa phủ hết các route; bộ đếm K5 và K6 nằm trong bộ nhớ của PEP.
- Độ trễ đường xem đơn vượt ngưỡng 10 ms nhóm tự đề xuất.
- Chưa chạy level 4 và 5 của repo (cần máy ảo).
