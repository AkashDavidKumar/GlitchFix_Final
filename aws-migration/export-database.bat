@echo off
REM Database Export Script for Debug Marathon
setlocal EnableDelayedExpansion
echo Exporting Debug Marathon Database...
echo.

REM Try different methods to export the database
set DB_NAME=debug_marathon_v3
set BACKUP_FILE=database_backup.sql

echo [INFO] Attempting to export database: %DB_NAME%
echo.

REM First check if database exists
echo [INFO] Checking if database exists...

REM Method 1: Try with XAMPP MySQL
if exist "C:\xampp\mysql\bin\mysql.exe" (
    echo [INFO] Found XAMPP MySQL, checking database...
    "C:\xampp\mysql\bin\mysql.exe" -h localhost -u root -e "SHOW DATABASES LIKE '%DB_NAME%';" 2>nul | findstr %DB_NAME% >nul
    if !errorlevel! equ 0 (
        echo [INFO] Database %DB_NAME% found, attempting export...
        "C:\xampp\mysql\bin\mysqldump.exe" -h localhost -u root %DB_NAME% > %BACKUP_FILE% 2>nul
        if !errorlevel! equ 0 (
            goto :check_size
        )
    ) else (
        echo [WARNING] Database %DB_NAME% not found in XAMPP MySQL
    )
)

REM Method 2: Try system MySQL
mysql -h localhost -u root -e "SHOW DATABASES LIKE '%DB_NAME%';" 2>nul | findstr %DB_NAME% >nul
if !errorlevel! equ 0 (
    echo [INFO] Database %DB_NAME% found in system MySQL, attempting export...
    mysqldump -h localhost -u root %DB_NAME% > %BACKUP_FILE% 2>nul
    if !errorlevel! equ 0 (
        goto :check_size
    )
) else (
    echo [WARNING] Database %DB_NAME% not found in system MySQL or MySQL not accessible
)

REM Method 3: Try with password prompt
echo [INFO] Attempting export with password prompt...
echo [INFO] Please enter MySQL root password:
mysqldump -h localhost -u root -p %DB_NAME% > %BACKUP_FILE%
if !errorlevel! equ 0 (
    goto :check_size
)

REM If all methods fail
echo [ERROR] Could not export database automatically.
echo.
echo [TROUBLESHOOTING] Possible issues:
echo 1. Database '%DB_NAME%' does not exist
echo 2. MySQL is not running
echo 3. Wrong database name or credentials
echo.
echo [SOLUTION] Check your database name:
echo 1. Start MySQL/XAMPP
echo 2. Run: mysql -u root -p
echo 3. Execute: SHOW DATABASES;
echo 4. Find your actual database name
echo.
echo Manual export options:
echo 1. Use phpMyAdmin:
echo    - Go to http://localhost/phpmyadmin
echo    - Select your database
echo    - Click Export ^> Go
echo    - Save as: %BACKUP_FILE%
echo.
echo 2. Use MySQL command line with correct database name:
echo    mysqldump -h localhost -u root -p YOUR_ACTUAL_DB_NAME ^> %BACKUP_FILE%
echo.
pause
exit /b 1

:check_size
for %%A in (%BACKUP_FILE%) do set FILE_SIZE=%%~zA
if !FILE_SIZE! GTR 100 (
    echo [SUCCESS] Database backup created: %BACKUP_FILE% (!FILE_SIZE! bytes)
    echo [INFO] Database export completed successfully
    exit /b 0
) else (
    echo [ERROR] Database backup file is empty or too small (!FILE_SIZE! bytes)
    echo [ERROR] Export failed - database may not exist or be empty
    del %BACKUP_FILE% 2>nul
    echo.
    echo [TROUBLESHOOTING] Please check:
    echo 1. Is MySQL/XAMPP running?
    echo 2. Does database '%DB_NAME%' exist?
    echo 3. Run: mysql -u root -p -e "SHOW DATABASES;"
    echo.
    pause
    exit /b 1
)