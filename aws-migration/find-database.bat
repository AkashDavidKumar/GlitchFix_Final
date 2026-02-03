@echo off
REM Database Discovery Script - Find your actual database name
echo Discovering MySQL databases...
echo.

echo [INFO] Checking for running MySQL services...
echo.

REM Check XAMPP MySQL
if exist "C:\xampp\mysql\bin\mysql.exe" (
    echo [FOUND] XAMPP MySQL detected
    echo [INFO] Attempting to list databases via XAMPP...
    "C:\xampp\mysql\bin\mysql.exe" -h localhost -u root -e "SHOW DATABASES;" 2>nul
    if %errorlevel% equ 0 (
        echo.
        echo [SUCCESS] Above are your XAMPP databases
        echo [INFO] Look for databases containing 'marathon', 'debug', or similar
    ) else (
        echo [ERROR] Could not connect to XAMPP MySQL (may need password)
        echo [TRY] "C:\xampp\mysql\bin\mysql.exe" -h localhost -u root -p -e "SHOW DATABASES;"
    )
    echo.
)

REM Check System MySQL
echo [INFO] Checking system MySQL...
mysql -h localhost -u root -e "SHOW DATABASES;" 2>nul
if %errorlevel% equ 0 (
    echo.
    echo [SUCCESS] Above are your system MySQL databases
    echo [INFO] Look for databases containing 'marathon', 'debug', or similar
) else (
    echo [WARNING] System MySQL not accessible or needs password
    echo [TRY] mysql -h localhost -u root -p -e "SHOW DATABASES;"
)

echo.
echo ========================================
echo [HELP] Common database name patterns:
echo - debug_marathon
echo - debug_marathon_v3
echo - marathon
echo - debug_contest
echo - contest_db
echo ========================================
echo.

echo [INFO] Once you find your database name:
echo 1. Edit export-database.bat
echo 2. Change DB_NAME=debug_marathon_v3 to your actual name
echo 3. Run export-database.bat again
echo.

pause