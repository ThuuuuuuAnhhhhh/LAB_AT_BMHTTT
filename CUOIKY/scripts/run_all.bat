@echo off
rem Chay lai toan bo thuc nghiem tu dau. Ket qua ghi vao results\rerun (khong ghi de bang chung cu).
rem Dieu kien: Docker Desktop dang chay, DVR dang chay o 127.0.0.1:8091 (xem scripts\prepare_data.bat)
rem Chay: scripts\run_all.bat
setlocal
cd /d "%~dp0.."
set NET=damn-vulnerable-restaurant-api-game_default
set OPA=openpolicyagent/opa:1.21.2
if not exist results\rerun mkdir results\rerun

echo [1/7] Kiem tra DVR
curl.exe -s http://127.0.0.1:8091/healthcheck | findstr /c:"ok" >nul
if errorlevel 1 (
  echo DVR chua chay. Chay scripts\prepare_data.bat truoc.
  exit /b 1
)

echo [2/7] Test luat (mong doi PASS: 23/23)
docker run --rm -v "%cd%:/work" %OPA% test /work/policies
if errorlevel 1 exit /b 1

echo [3/7] So sanh ABAC voi baseline va tap ext
docker run --rm -v "%cd%:/work" %OPA% eval -d /work/policies -d /work/data "data.dvr.compare.summary" -f json > results\rerun\compare_summary.json
docker run --rm -v "%cd%:/work" %OPA% eval -d /work/policies -d /work/data "data.dvr.compare.ext_summary" -f json > results\rerun\ext_summary.json

echo [4/7] Bao cao do luong: tap giu kin, coverage, conflict
docker run --rm -v "%cd%:/work" %OPA% eval -d /work/policies -d /work/data "data.dvr.metrics.report" -f json > results\rerun\metrics_report.json

echo [5/7] Do tre OPA (3 lan do, khong dung 1000)
docker run --rm -v "%cd%:/work" %OPA% bench -d /work/policies -i /work/results/bench_input.json "data.dvr.authz.allow" --count 3 > results\rerun\bench_authz.txt
docker run --rm -v "%cd%:/work" %OPA% bench -d /work/policies -i /work/results/bench_input_ctx.json "data.dvr.authz_ctx.decision" --count 3 > results\rerun\bench_authz_ctx.txt

echo [6/7] PEP chay that tren DVR, 3 lan, seed 13 (mat vai phut moi lan)
docker rm -f pep opa-pdp >nul 2>&1
docker run -d --name opa-pdp --network %NET% -v "%cd%\policies:/policies:ro" %OPA% run --server --addr :8181 /policies
docker run -d --name pep --network %NET% -p 127.0.0.1:8092:8092 -e UPSTREAM=http://web:8091 -e OPA=http://opa-pdp:8181/v1/data/dvr/authz/allow -v "%cd%\pep:/app:ro" python:3.12-slim python /app/pep.py
timeout /t 3 >nul
for %%R in (1 2 3) do (
  echo --- lan %%R
  docker run --rm --network %NET% -v "%cd%:/work" python:3.12-slim python /work/pep/run_live.py --n 200 --seed 13 --out /work/results/rerun/live_run%%R.json
)
docker rm -f pep opa-pdp

echo [7/7] Tao lai manifest
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\make_manifest.ps1

echo.
echo XONG. Ket qua trong results\rerun. So sanh voi bang chung cu trong results.
endlocal
