@echo off
REM Quick Database Backup Test
setlocal EnableDelayedExpansion

echo Testing database backup detection...
echo.

if exist "database_backup.sql" (
    echo [✅] File database_backup.sql exists
    for %%A in (database_backup.sql) do (
        echo [INFO] File size: %%~zA bytes
        if %%~zA GTR 100 (
            echo [✅] File size is adequate (>100 bytes)
            echo [SUCCESS] Database backup is ready for deployment!
        ) else (
            echo [❌] File size too small (≤100 bytes)
            echo [ERROR] Database backup appears to be empty
        )
    )
) else (
    echo [❌] File database_backup.sql does not exist
    echo [ERROR] Please run export-database.bat first
)

echo.
echo Current directory contents:
dir *.sql

echo.
pause