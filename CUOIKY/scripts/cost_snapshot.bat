@echo off
rem Do CPU va bo nho cua OPA, PEP (pep_fast) va DVR khi PEP dang chiu tai (run_live n=200). Ket qua: results\cost_snapshot.txt
rem Dieu kien: DVR dang chay. Mat khoang 2 phut.
setlocal
cd /d "%~dp0.."
set NET=damn-vulnerable-restaurant-api-game_default
set OUT=results\cost_snapshot.txt
if not exist results\rerun mkdir results\rerun
del results\rerun\cost_run.done >nul 2>&1
docker rm -f pepfast opa-pdp >nul 2>&1
docker run -d --name opa-pdp --network %NET% -v "%cd%\policies:/policies:ro" openpolicyagent/opa:1.21.2 run --server --addr :8181 /policies
docker run -d --name pepfast --network %NET% -e UPSTREAM=http://web:8091 -e OPA=http://opa-pdp:8181/v1/data/dvr/authz/allow -e CACHE_TTL=5 -v "%cd%\pep:/app:ro" python:3.12-slim python /app/pep_fast.py
timeout /t 3 >nul
echo === Chi phi tai nguyen khi chiu tai (moi dong la mot lan lay mau) > %OUT%
echo Dau tien la luc nghi, sau do la khi run_live dang chay >> %OUT%
docker stats --no-stream --format "nghi  {{.Name}}  cpu {{.CPUPerc}}  bo nho {{.MemUsage}}" pepfast opa-pdp damn-vulnerable-restaurant-api-game-web-1 >> %OUT%
start "" /b scripts\_load.bat
set /a N=0
:sample
timeout /t 6 >nul
if exist results\rerun\cost_run.done goto finished
docker stats --no-stream --format "tai   {{.Name}}  cpu {{.CPUPerc}}  bo nho {{.MemUsage}}" pepfast opa-pdp damn-vulnerable-restaurant-api-game-web-1 >> %OUT%
set /a N+=1
if %N% GEQ 30 goto finished
goto sample
:finished
docker rm -f pepfast opa-pdp
type %OUT%
echo XONG.
endlocal
