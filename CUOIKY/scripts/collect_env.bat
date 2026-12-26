@echo off
rem Ghi phien ban cong cu va image vao results\env_lock.txt (khoa moi truong)
setlocal
cd /d "%~dp0.."
if not exist results mkdir results
set OUT=results\env_lock.txt
echo === Moi truong da dung > %OUT%
date /t >> %OUT%
time /t >> %OUT%
ver >> %OUT%
docker version --format "Docker client {{.Client.Version}}, server {{.Server.Version}}" >> %OUT% 2>&1
git --version >> %OUT% 2>&1
docker run --rm openpolicyagent/opa:1.21.2 version >> %OUT% 2>&1
docker image inspect openpolicyagent/opa:1.21.2 --format "opa image: {{index .RepoDigests 0}}" >> %OUT% 2>&1
docker image inspect python:3.12-slim --format "python image: {{index .RepoDigests 0}}" >> %OUT% 2>&1
docker image inspect postgres:15.4-alpine --format "postgres image: {{index .RepoDigests 0}}" >> %OUT% 2>&1
echo DVR commit: >> %OUT%
git -C "..\Damn-Vulnerable-RESTaurant-API-Game" rev-parse HEAD >> %OUT% 2>&1
echo PEP chi dung thu vien chuan cua Python, khong co requirements.txt ngoai image python:3.12-slim >> %OUT%
type %OUT%
endlocal
