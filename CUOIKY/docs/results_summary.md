# Tổng hợp kết quả DT013

Mọi số dưới đây lấy từ file trong thư mục `results` và `results\rerun`, chạy lại được bằng `scripts\run_all.bat`, `scripts\bench_pep_variants.bat`, `scripts\cost_snapshot.bat`. Môi trường: Windows, Docker 29.8.2, OPA 1.21.2 (xem `results\env_lock.txt`), DVR commit d32d0997.

**Điều cần nói thẳng khi báo cáo:** bài báo nền không có số liệu thực nghiệm nên không có gì để so sánh trực tiếp. Mọi kịch bản do cùng nhóm viết, nên "0 lỗi" cho biết bộ máy chạy đúng, chưa chứng minh luật tổng quát.

## 1. Độ đúng của luật

Lỗi = cho phép nhầm (FA) và từ chối nhầm (FD). Ba tập đầu viết theo thứ tự thời gian; tập M viết sau khi kiểm tra đột biến cho thấy lỗ hổng, nên không tính là tập giữ kín.

| Tập kịch bản | Số ca | Baseline RBAC | ABAC gốc | Biến thể ngữ cảnh |
|---|---|---|---|---|
| Phát triển (S01–S08, E01–E14) | 22 (8 lõi có baseline) | FA 2 trên 8 ca lõi | FA 0, FD 0 | FA 0, FD 0 |
| Giữ kín (H01–H33), viết sau khi luật đóng băng | 33 | chưa mô hình hóa | FA 0, FD 0 | FA 0, FD 0 |
| Ngữ cảnh (C01–C12) | 12 | chưa mô hình hóa | **FA 7**, FD 0 | FA 0, FD 0 |
| Bổ sung sau đột biến (M01–M14) | 14 | chưa mô hình hóa | FA 0, FD 0 | FA 0, FD 0 |

Không có kịch bản trùng nhau trong từng tập và giữa các tập (kiểm tra bằng `leakage` trong `metrics_report.json`). ABAC gốc để lọt 7 ca ngữ cảnh vì nó không có thuộc tính ngữ cảnh; kỳ vọng của tập C dựa trên chính sách giả định do nhóm đặt ra.

## 2. Chạy thật trên DVR qua PEP

13 kịch bản (K1, K2, K2c, K3, K4, K4c, K7, M, K5c, K5, K6c, K6, K6p), seed 13.

| Cách gọi | Cho phép nhầm | Từ chối nhầm |
|---|---|---|
| Gọi thẳng DVR | 7 (K1, K2, K3, K4, K5, K6, K6p) | 0 |
| Qua PEP | **0** | **0** |

Kết quả này lặp lại ở cả 3 lần chạy của mỗi cấu hình trong 4 cấu hình (`live_k567_run*`, `rerun\live_run*`, `rerun\orig_run*`, `rerun\fast_ttl5_run*`, `rerun\fast_ttl0_run*`). K7 do DVR tự chặn Customer nên gọi thẳng cũng bị từ chối.

## 3. Độ trễ

p50 / p95 tính bằng mili giây, ba lần chạy xen kẽ, n = 200 mỗi đường, seed 13.

### 3.1 Xem đơn (đường nặng nhất)

| Cấu hình | p50 qua PEP | p95 qua PEP | PEP thêm p50 | PEP thêm p95 |
|---|---|---|---|---|
| `pep.py` gốc | 17,45 / 16,94 / 17,42 | 20,10 / 21,26 / 20,12 | 11,9 | 13,7 |
| `pep_fast`, chỉ giữ kết nối | 16,06 / 14,92 / 14,13 | 23,19 / 19,66 / 16,53 | 9,5 | 12,0 |
| `pep_fast`, giữ kết nối + cache 5 giây | **8,21 / 7,13 / 7,39** | **12,21 / 9,22 / 10,44** | **1,7** | **2,6** |

Gọi thẳng DVR cùng lúc: p50 5,3 đến 6,6; p95 6,5 đến 9,2. Một lần chạy riêng khi đo chi phí (`rerun\cost_run.json`, cache 5 giây) cho p50 7,30 và p95 10,07.

### 3.2 Xem thực đơn

| Cấu hình | p50 qua PEP | p95 qua PEP | PEP thêm p50 |
|---|---|---|---|
| `pep.py` gốc | 6,97 / 7,00 / 7,23 | 8,21 / 8,67 / 8,50 | 3,1 |
| chỉ giữ kết nối | 6,07 / 5,90 / 5,71 | 9,62 / 8,33 / 6,48 | 1,7 |
| giữ kết nối + cache 5 giây | 6,83 / 5,76 / 6,18 | 9,57 / 7,55 / 8,70 | 1,9 |

### 3.3 Riêng thời gian OPA

| Cách đo | Luật gốc | Biến thể ngữ cảnh |
|---|---|---|
| `opa bench`, median (3 lần đo) | 10,4 đến 11,0 µs | 43 đến 50 µs |
| `opa bench`, p95 | 18 đến 28 µs | 97 đến 133 µs |
| Cuộc gọi từ PEP đến OPA (qua HTTP), p50 | 1,5 đến 1,8 ms (kết nối mới) | 0,8 đến 0,9 ms (giữ kết nối) |

### 3.4 Đọc kết quả

- Phần lớn độ trễ của bản PEP gốc không nằm ở OPA mà ở hai yêu cầu phụ gửi lên DVR (`/profile` và `/orders?limit=1000`) mỗi lần xem đơn. Log của DVR xác nhận mỗi lần xem đơn qua PEP làm DVR nhận 3 yêu cầu.
- Bộ nhớ đệm giảm khoảng 58% p50 của đường xem đơn. Giữ kết nối riêng lẻ chỉ giảm khoảng 20%.
- Ngưỡng p95 ≤ 10 ms do nhóm tự đề xuất: bản có cache cho p95 từ 9,2 đến 12,2 ms, chưa đạt chắc chắn. Chính DVR gọi thẳng đã có p95 6,5 đến 9,2 ms, nên so sánh theo "PEP thêm 2 đến 3 ms" là công bằng hơn.
- Đánh đổi của cache: dữ liệu vai trò và danh sách đơn có thể cũ tối đa 5 giây nếu bị đổi bằng đường không qua PEP. Mọi yêu cầu ghi đi qua PEP đều xóa cache ngay. Việc xóa cache đã thử trên DVR giả, chưa thử trên DVR thật.
- Số liệu đo trên một máy, Docker Desktop, không phải môi trường sản xuất.

## 4. Độ phủ (coverage)

| Cách đo | Kết quả |
|---|---|
| Luật được kịch bản chạm tới, chỉ tập phát triển | 8 trên 12 (67%); thiếu D1, D2, D3, D4 |
| Luật được kịch bản chạm tới, gộp mọi tập | **12 trên 12 (100%)** |
| Cặp (tài nguyên, hành động) được chạm tới, tập phát triển / gộp | 9 trên 10 (90%) / 10 trên 10 (100%) |
| Độ phủ dòng của `opa test` (chỉ tính từ 23 test) | `authz.rego` 92,5%; `authz_ctx.rego` 48,4% |

## 5. Xung đột chính sách (biến thể có luật cấm)

Xung đột = ít nhất một luật cho phép và ít nhất một luật cấm cùng khớp một yêu cầu. Cách giải: cấm thắng. Đo trên lưới 960 yêu cầu tổng hợp (3 vai trò, 10 cặp tài nguyên và hành động, chủ sở hữu hoặc không, 16 tổ hợp cờ ngữ cảnh).

| Chỉ số | Giá trị |
|---|---|
| Yêu cầu có ít nhất một luật cho phép | 608 trên 960 |
| Số xung đột | 356 (37,1% lưới; 58,6% số yêu cầu có luật cho phép) |
| Theo luật cấm | D1 khóa tài khoản 304; D2 xóa hàng loạt 32; D3 mạng lạ 32; D4 token chưa xác thực 56 |
| Xung đột khi ngữ cảnh bình thường | **0** |
| Tất cả xung đột được giải bằng "cấm thắng" | Có |
| Biến thể cho phép mà ABAC gốc từ chối | 0 (biến thể không bao giờ dễ dãi hơn) |

Cảnh báo: lưới trộn đều các cờ ngữ cảnh nên 37% là mức căng nhất, không phải tần suất thực tế. ABAC gốc không có luật cấm nên xung đột bằng 0 do cấu trúc.

## 6. Ablation: bỏ từng luật của biến thể

| Luật bỏ | Cho phép nhầm | Từ chối nhầm | Kịch bản đổi kết quả |
|---|---|---|---|
| D1 khóa tài khoản | 3 | 0 | C08, C09, C10 |
| D2 xóa hàng loạt | 1 | 0 | C07 |
| D3 mạng lạ | 1 | 0 | C02 |
| D4 token chưa xác thực | 2 | 0 | C03, C04 |
| P01 xem thực đơn | 0 | 3 | C12, H03, S01 |
| P02 sửa thực đơn (nhân viên) | 0 | 5 | C06, H02, S02, S03, S07 |
| P03 xem đơn của mình | 0 | 3 | C11, H07, S05 |
| P04 đổi vai trò (Chef) | 0 | 3 | C01, E01, H14 |
| P05 sửa hồ sơ của mình | 0 | 4 | C05, E04, H18, H20 |
| P06 mã giới thiệu | 0 | 2 | E07, H23 |
| P07 đặt lại mật khẩu | 0 | 2 | E10, H27 |
| P08 thống kê quản trị | 0 | 2 | E12, H32 |

Kết luận: mỗi luật đều cần thiết cho ít nhất 2 kịch bản, không có luật thừa. Giới hạn: phép này bỏ cả luật, chưa kiểm từng điều kiện trong luật (xem mục 7).

## 7. Chất lượng bộ kịch bản (đột biến)

Đột biến: xóa một điều kiện trong luật hoặc đổi phép so sánh sát biên (39 đột biến hợp lệ; 1 đột biến lỗi cú pháp bị bỏ). Đột biến "bị bắt" nếu ít nhất một kịch bản cho kết quả sai.

| Dùng những tập nào | Bắt được | Tỉ lệ |
|---|---|---|
| Chỉ tập phát triển (S, E) | 19 | 48,7% |
| Chỉ tập giữ kín (H) | 20 | 51,3% |
| Phát triển + giữ kín | 23 | 59,0% |
| Tất cả (thêm C và M) | 38 | **97,4%** |

Đột biến sống sót duy nhất: bỏ điều kiện `resource.type == "menu"` ở luật D2. Có vẻ là đột biến tương đương vì hành động xóa chỉ được phép trên thực đơn, nên đổi điều kiện này không làm đổi kết quả của yêu cầu nào. Kịch bản M được viết sau khi thấy các đột biến sống sót (từ 64,1% trước khi thêm M), nên 97,4% không phải số đo độc lập.

## 8. Chi phí

| Hạng mục | Giá trị |
|---|---|
| Container thêm | 2 (OPA và PEP) |
| Bộ nhớ lúc nghỉ | PEP 14,9 MiB; OPA 14,8 MiB; (DVR web 133,8 MiB để so) |
| Khi chạy `run_live`, một lần lấy mẫu | PEP 2,7% CPU, 15,3 MiB; OPA 6,5% CPU, 16,4 MiB; DVR web 71% CPU |
| Số dòng luật (đã đếm) | `authz.rego` 66; `authz_ctx.rego` 109; `baseline_rbac.rego` 28 |
| Số dòng mã PEP | `pep.py` 207; `pep_fast.py` 293 |
| Độ trễ thêm trên đường xem đơn | 1,7 ms (cache) đến 11,9 ms (bản gốc) |
| Chi phí tiền | Không đo; mọi thứ chạy cục bộ |

Chỉ có một lần lấy mẫu CPU và bộ nhớ khi chịu tải, nên chỉ là số tham khảo cho thấy PEP và OPA rất nhẹ so với DVR.

## 9. Ánh xạ kết quả với bài báo

Bài báo không có số liệu thực nghiệm, nên không có kết quả nào để so sánh. Phần ánh xạ nằm ở mức phương pháp: xem `docs\scp_mapping.md`.

## 10. Giới hạn

- Kịch bản do cùng nhóm viết; tập giữ kín chưa độc lập, tập C có kỳ vọng theo chính sách giả định, tập M viết sau khi thấy lỗ hổng.
- Chỉ một API cố tình có lỗ hổng; chưa kiểm tra trên API thật.
- DVR không kiểm tra chữ ký JWT nên thuộc tính người gọi lấy từ token chưa đáng tin; luật D4 mới ở mức luật, chưa nằm trong PEP.
- PEP chưa phủ hết các route; bộ đếm K5 và K6 nằm trong bộ nhớ, mất khi khởi động lại, chưa đếm theo IP.
- Luật cấm theo ngữ cảnh (D1 đến D4) chưa được PEP cung cấp thuộc tính ngữ cảnh.
- Chưa chạy level 4 và 5 của repo (cần máy ảo); ABAC không chặn được chèn lệnh qua tham số (K7).
- Chưa tái lập PRISMA; chưa đo tính dễ dùng; mọi số đo trên một máy.
