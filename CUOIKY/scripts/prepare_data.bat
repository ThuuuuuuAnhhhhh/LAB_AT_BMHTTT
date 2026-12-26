@echo off
rem Buoc 1: chuan bi du lieu (DVR dung phien ban) va kiem tra checksum openapi
rem Chay: scripts\prepare_data.bat   (Docker Desktop phai dang chay)
setlocal
for %%I in ("%~dp0..\..") do set BASE=%%~fI
set DVR=%BASE%\Damn-Vulnerable-RESTaurant-API-Game
set COMMIT=d32d09972aec7830f5f1d4a5d274cac7aae7eb82
set EXPECT=97AD8622BAE2A589C0384617CCD19ED46BD996FA06FF4CEB4AF096637909442B

if not exist "%DVR%" (
  echo Chua co DVR, dang clone...
  git clone https://github.com/theowni/Damn-Vulnerable-RESTaurant-API-Game "%DVR%"
  echo LUU Y: sua docker-compose.yml de cong web chi mo o 127.0.0.1:8091:8091 truoc khi chay tiep
)
git -C "%DVR%" checkout %COMMIT%
echo Commit hien tai:
git -C "%DVR%" rev-parse HEAD
echo Commit mong doi: %COMMIT%

pushd "%DVR%"
docker compose up -d
popd

set /a N=0
:wait
curl.exe -s http://127.0.0.1:8091/healthcheck | findstr /c:"ok" >nul && goto up
set /a N+=1
if %N% GEQ 30 (
  echo DVR khong len sau 60 giay
  exit /b 1
)
timeout /t 2 >nul
goto wait
:up
echo DVR da chay.

if not exist "%~dp0..\results\rerun" mkdir "%~dp0..\results\rerun"
curl.exe -s http://127.0.0.1:8091/openapi.json -o "%~dp0..\results\rerun\openapi.json"
echo SHA256 openapi.json hien tai:
powershell -NoProfile -Command "(Get-FileHash '%~dp0..\results\rerun\openapi.json' -Algorithm SHA256).Hash"
echo Gia tri da ghi khi nop: %EXPECT%
echo Neu khac nhau, kiem tra cach luu file (xuong dong) truoc khi ket luan DVR bi doi.
endlocal
