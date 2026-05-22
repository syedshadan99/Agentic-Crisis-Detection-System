@echo off
echo ╔══════════════════════════════════════════════════════════╗
echo ║  CIRO Backend Server — Crisis Intelligence ^& Response   ║
echo ║  Starting FastAPI Mock Signal Server on port 8000...    ║
echo ╚══════════════════════════════════════════════════════════╝
echo.

cd /d "%~dp0"

:: Check if Python is available
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python is not installed or not in PATH.
    echo Install Python 3.11+ from https://python.org
    pause
    exit /b 1
)

:: Kill any existing process on port 8000
echo [1/3] Freeing port 8000 if in use...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr :8000 ^| findstr LISTENING 2^>nul') do (
    taskkill /PID %%a /F >nul 2>&1
)
timeout /t 1 /nobreak >nul

:: Install dependencies if needed
echo [2/3] Checking dependencies...
pip install -q -r requirements.txt 2>nul

:: Start the server
echo [3/3] Starting uvicorn server...
echo.
echo ════════════════════════════════════════════════════════════
echo   Backend API:    http://localhost:8000
echo   Swagger Docs:   http://localhost:8000/docs
echo   Scenarios:      http://localhost:8000/api/simulation/scenarios
echo   Signals:        http://localhost:8000/api/signals/all
echo   Units:          http://localhost:8000/api/units/available
echo ════════════════════════════════════════════════════════════
echo.
echo Press Ctrl+C to stop the server.
echo.

python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload

pause
