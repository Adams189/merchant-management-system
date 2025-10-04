@echo off
title Start Merchant Management System

echo Starting Merchant Management System...
echo.

docker ps | find "merchant_backend" >nul 2>&1
if errorlevel 1 (
    echo Starting manually...
    echo.
    echo Please run these commands in separate terminals:
    echo.
    echo 1. Backend:
    echo    cd backend ^&^& venv\Scripts\activate ^&^& python manage.py runserver
    echo.
    echo 2. Frontend:
    echo    cd frontend ^&^& npm run dev
) else (
    echo Starting with Docker...
    docker-compose start
    echo.
    echo [OK] Application started!
    echo Frontend: http://localhost:3000
    echo Backend: http://localhost:8000
)

pause