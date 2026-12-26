# DT013 - Bộ máy chính sách ABAC cho API nội bộ

Bài cuối kỳ môn An toàn và Bảo mật Hệ thống Thông tin, Trường Đại học Tài nguyên và Môi trường TP.HCM.
Sinh viên: Ma Thị Thu Ánh, MSSV 1150070001, lớp 11_ĐH_TMDT. Giảng viên: ThS. Phạm Trọng Huynh.

## Đề tài làm gì

Đặt một lớp kiểm soát truy cập theo thuộc tính (ABAC) đứng trước một API có lỗ hổng, không sửa mã của API.
Lớp này gồm một điểm thực thi chính sách (PEP, proxy viết bằng Python, cổng 8092) và một điểm quyết định chính sách (PDP, Open Policy Agent chạy luật Rego, cổng 8181).
API đích là Damn Vulnerable RESTaurant (DVR, cổng 8091). Phương pháp lấy từ bài báo Miao và cộng sự, *Situational crime prevention for securing business processes: challenges and opportunities*, Journal of Cybersecurity 12(1), 2026, DOI 10.1093/cybsec/tyag018.

```
Client  ->  PEP (pep/pep.py, :8092)  ->  OPA (policies/*.rego, :8181)
                      |
                      +-- cho phép --> DVR (:8091)
```

## Cấu trúc thư mục

| Thư mục / file | Nội dung |
|---|---|
| `policies/` | Luật Rego: `authz.rego` (luật cho phép P01-P08), `authz_ctx.rego` (thêm luật cấm D1-D4), `baseline_rbac.rego`, `compare.rego`, `metrics.rego` và các file test |
| `pep/` | `pep.py` (proxy PEP), `pep_fast.py` (biến thể có bộ nhớ đệm), `run_live.py` (chạy 13 tình huống thật qua PEP) |
| `data/` | Bộ kịch bản mức luật: `scenarios.json`, `scenarios_ctx.json`, `scenarios_heldout.json`, `scenarios_mutation.json` |
| `scripts/` | Script chạy trên Windows: `prepare_data.bat`, `collect_env.bat`, `run_all.bat`, `bench_pep_variants.bat`, `cost_snapshot.bat`, `make_manifest.ps1`, `mutation_test.py` |
| `results/` | Kết quả đã chạy (JSON, txt), thư mục `results/rerun/` là lần chạy lại |
| `docs/` | `scp_mapping.md` (ánh xạ bài báo vào đề tài), `results_summary.md` (tổng hợp kết quả), `bang_bieu.md` (bản chữ các bảng trong báo cáo) |
| `images/` | Hình dùng trong báo cáo, đặt tên theo số hình |
| `evidence/` | `compose.diff` (chỗ sửa duy nhất trong docker-compose của DVR) và `openapi.json` |
| `manifest.csv` | SHA-256 của các file luật, dữ liệu, kết quả, mã và script |

Mã nguồn của DVR không nằm trong repo này, vì đó là dự án của người khác (giấy phép GPL-3.0). Lấy tại https://github.com/theowni/Damn-Vulnerable-RESTaurant-API-Game, commit `d32d09972aec7830f5f1d4a5d274cac7aae7eb82`.

## Môi trường đã dùng

- Windows (build 10.0.26200), Docker Desktop, Git
- OPA 1.21.2 (image `openpolicyagent/opa:1.21.2`, Rego v1)
- PEP chạy trong container `python:3.12-slim`
- Phiên bản và digest các image ghi trong `results/env_lock.txt`

## Cách chạy lại

Đặt thư mục chứa `policies`, `pep`, `scripts`... cạnh thư mục DVR (ví dụ `D:\dt013\abac-project` và `D:\dt013\Damn-Vulnerable-RESTaurant-API-Game`), vì các script tìm DVR ở thư mục cha.

1. `scripts\prepare_data.bat`: lấy DVR đúng commit, bật DVR, kiểm tra SHA-256 của `openapi.json`. Lần đầu cần sửa `docker-compose.yml` của DVR để cổng web chỉ mở ở `127.0.0.1:8091` (xem `evidence/compose.diff`).
2. `scripts\collect_env.bat`: ghi phiên bản Docker, OPA và digest các image vào `results\env_lock.txt`.
3. `scripts\run_all.bat`: chạy 7 bước (kiểm tra DVR, test luật, so sánh với baseline, báo cáo đo lường, đo trễ OPA, PEP chạy thật 3 lần với seed 13, tạo lại manifest). Kết quả vào `results\rerun`, không ghi đè kết quả cũ. Mất khoảng 10 đến 15 phút.

Chỉ chạy test luật:

```
docker run --rm -v "%cd%:/work" openpolicyagent/opa:1.21.2 test /work/policies
```

## Kết quả chính (lần chạy lại)

- Test luật Rego: đạt 23 trên 23 ca.
- 13 tình huống chạy thật, 3 lần, seed 13: gọi thẳng DVR để lọt 7 tấn công; qua PEP lọt 0 và không chặn nhầm yêu cầu hợp lệ.
- Cấu hình chỉ theo vai trò (RBAC) để lọt 2 trong 8 tình huống ở bộ so sánh; ABAC lọt 0.
- Độ trễ PEP thêm khoảng 3 ms (xem thực đơn) và khoảng 12 ms (xem đơn hàng) ở p50.

Số liệu chi tiết và giới hạn của kết quả nằm trong báo cáo cuối kỳ và `docs/results_summary.md`. Kết quả chỉ đúng trên bộ kịch bản do tác giả soạn, một API và một máy.

## An toàn

Chỉ chạy trên máy cục bộ và container do tác giả sở hữu. Không quét hay tấn công mục tiêu thật. Tài khoản và dữ liệu trong repo là dữ liệu giả, không có mật khẩu, khóa API hay token thật.
