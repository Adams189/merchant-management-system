@echo off
setlocal enabledelayedexpansion

:: Merchant Management System - Windows Deployment Script
color 0A
title Merchant Management System Deployer

echo ========================================
echo   Merchant Management System Deployer
echo ========================================
echo.

:menu
echo.
echo Choose deployment method:
echo   1) Docker (Recommended)
echo   2) Manual Setup
echo   3) Run Tests Only
echo   4) Stop Docker Containers
echo   5) Exit
echo.
set /p choice="Enter choice [1-5]: "

if "%choice%"=="1" goto docker_deploy
if "%choice%"=="2" goto manual_deploy
if "%choice%"=="3" goto run_tests
if "%choice%"=="4" goto stop_docker
if "%choice%"=="5" goto end
goto menu

:docker_deploy
echo.
echo ==== Deploying with Docker ====
echo.

:: Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker is not installed!
    echo Please install Docker Desktop from https://www.docker.com/products/docker-desktop
    pause
    goto menu
)

echo [OK] Docker is installed
echo.

echo Stopping existing containers...
docker-compose down

echo.
echo Building and starting containers...
docker-compose up --build -d

echo.
echo Waiting for database to be ready...
timeout /t 10 /nobreak >nul

echo.
echo Running migrations...
docker-compose exec -T backend python manage.py migrate

echo.
echo [SUCCESS] Docker deployment complete!
echo.
echo Application URLs:
echo   Frontend: http://localhost:3000
echo   Backend API: http://localhost:8000/api/merchants/
echo   Admin Panel: http://localhost:8000/admin
echo.
pause
goto menu

:manual_deploy
echo.
echo ==== Deploying Manually ====
echo.

:: Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python is not installed!
    pause
    goto menu
)
echo [OK] Python is installed

:: Check Node
node --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Node.js is not installed!
    pause
    goto menu
)
echo [OK] Node.js is installed

:: Backend setup
echo.
echo ==== Setting up Backend ====
cd backend

echo Creating virtual environment...
python -m venv venv

echo Activating virtual environment...
call venv\Scripts\activate.bat

echo Installing Python dependencies...
pip install -r requirements.txt

:: Create .env if it doesn't exist
if not exist .env (
    echo Creating .env file...
    (
        echo DEBUG=True
        echo SECRET_KEY=django-insecure-change-this-in-production-%RANDOM%
        echo DATABASE_NAME=merchant_db
        echo DATABASE_USER=adams189
        echo DATABASE_PASSWORD=merchantpass
        echo DATABASE_HOST=localhost
        echo DATABASE_PORT=5432
        echo ALLOWED_HOSTS=localhost,127.0.0.1
        echo CORS_ALLOWED_ORIGINS=http://localhost:3000,http://localhost:3001
    ) > .env
    echo [OK] .env file created
) else (
    echo [OK] .env file already exists
)

echo Running migrations...
python manage.py makemigrations
python manage.py migrate

echo Running tests...
python manage.py test

echo [OK] Backend setup complete!

:: Frontend setup
echo.
echo ==== Setting up Frontend ====
cd ..\frontend

echo Installing Node dependencies...
call npm install

:: Create .env.local if it doesn't exist
if not exist .env.local (
    echo Creating .env.local file...
    echo NEXT_PUBLIC_API_URL=http://localhost:8000/api > .env.local
    echo [OK] .env.local file created
) else (
    echo [OK] .env.local file already exists
)

echo [OK] Frontend setup complete!

cd ..

echo.
echo [SUCCESS] Manual deployment complete!
echo.
echo To start the application:
echo   1. Start PostgreSQL database
echo   2. Backend: cd backend ^&^& venv\Scripts\activate ^&^& python manage.py runserver
echo   3. Frontend: cd frontend ^&^& npm run dev
echo.
pause
goto menu

:run_tests
echo.
echo ==== Running Tests ====
echo.

docker ps | find "merchant_backend" >nul 2>&1
if errorlevel 1 (
    echo Running tests locally...
    cd backend
    call venv\Scripts\activate.bat
    python manage.py test
    cd ..
) else (
    echo Running tests in Docker container...
    docker-compose exec backend python manage.py test
)

pause
goto menu

:stop_docker
echo.
echo ==== Stopping Docker Containers ====
echo.
docker-compose down
echo [OK] Containers stopped
pause
goto menu

:end
echo.
echo Goodbye!
timeout /t 2 /nobreak >nul
exit