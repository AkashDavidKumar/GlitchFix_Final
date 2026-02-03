@echo off
echo [INFO] Checking database backup...

if not exist "database_backup.sql" (
    echo [ERROR] Database backup not found
    pause
    exit /b 1
)

echo [INFO] Database backup file found
dir database_backup.sql | find "database_backup.sql"

for %%A in (database_backup.sql) do echo [INFO] File size: %%~zA bytes

echo [SUCCESS] Database backup is ready
pause