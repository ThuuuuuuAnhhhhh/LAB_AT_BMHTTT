@echo off
rem Tao tai cho scripts\cost_snapshot.bat (khong chay tay)
cd /d "%~dp0.."
docker run --rm --network damn-vulnerable-restaurant-api-game_default -v "%cd%:/work" python:3.12-slim python /work/pep/run_live.py --n 200 --seed 13 --pep http://pepfast:8092 --out /work/results/rerun/cost_run.json > results\rerun\cost_run.txt 2>&1
echo done > results\rerun\cost_run.done
