@echo off
rem So sanh do tre 3 bien the PEP, moi bien the chay 3 lan, seed 13, xen ke de cong bang:
rem   pep.py goc | pep_fast.py cache 5 giay | pep_fast.py chi giu ket noi (cache 0)
rem Chay SAU KHI scripts\run_all.bat da in XONG. Ket qua vao results\rerun\orig_run*.json, fast_ttl5_run*.json, fast_ttl0_run*.json
setlocal
cd /d "%~dp0.."
set NET=damn-vulnerable-restaurant-api-game_default
set OPAIMG=openpolicyagent/opa:1.21.2
set PYIMG=python:3.12-slim
set ENVS=-e UPSTREAM=http://web:8091 -e OPA=http://opa-pdp:8181/v1/data/dvr/authz/allow
if not exist results\rerun mkdir results\rerun

curl.exe -s http://127.0.0.1:8091/healthcheck | findstr /c:"ok" >nul
if errorlevel 1 (
  echo DVR chua chay. Chay scripts\prepare_data.bat truoc.
  exit /b 1
)

docker rm -f pep pepfast pepfast0 opa-pdp >nul 2>&1
docker run -d --name opa-pdp --network %NET% -v "%cd%\policies:/policies:ro" %OPAIMG% run --server --addr :8181 /policies
docker run -d --name pep --network %NET% %ENVS% -v "%cd%\pep:/app:ro" %PYIMG% python /app/pep.py
docker run -d --name pepfast --network %NET% %ENVS% -e CACHE_TTL=5 -v "%cd%\pep:/app:ro" %PYIMG% python /app/pep_fast.py
docker run -d --name pepfast0 --network %NET% %ENVS% -e CACHE_TTL=0 -v "%cd%\pep:/app:ro" %PYIMG% python /app/pep_fast.py
timeout /t 3 >nul

for %%R in (1 2 3) do (
  echo --- lan %%R: pep.py goc
  docker run --rm --network %NET% -v "%cd%:/work" %PYIMG% python /work/pep/run_live.py --n 200 --seed 13 --pep http://pep:8092 --out /work/results/rerun/orig_run%%R.json
  echo --- lan %%R: pep_fast cache 5 giay
  docker run --rm --network %NET% -v "%cd%:/work" %PYIMG% python /work/pep/run_live.py --n 200 --seed 13 --pep http://pepfast:8092 --out /work/results/rerun/fast_ttl5_run%%R.json
  echo --- lan %%R: pep_fast chi giu ket noi
  docker run --rm --network %NET% -v "%cd%:/work" %PYIMG% python /work/pep/run_live.py --n 200 --seed 13 --pep http://pepfast0:8092 --out /work/results/rerun/fast_ttl0_run%%R.json
)

docker rm -f pep pepfast pepfast0 opa-pdp
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\make_manifest.ps1
echo XONG. Dung dong summary va pep_order p50/p95 cua tung bien the de so sanh.
endlocal
