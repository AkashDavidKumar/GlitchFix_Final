@echo off
setlocal EnableDelayedExpansion
echo Testing batch syntax and database detection...
echo.

echo [TEST 1] Check if database_backup.sql exists
if exist "database_backup.sql" (
    echo File exists: YES
) else (
    echo File exists: NO
)

echo.
echo [TEST 2] Get file size
if exist "database_backup.sql" (
    for %%A in (database_backup.sql) do echo File size: %%~zA bytes
) else (
    echo Cannot get file size - file does not exist
)

echo.
echo [TEST 3] Test size comparison
if exist "database_backup.sql" (
    for %%A in (database_backup.sql) do (
        echo Testing if %%~zA is greater than 100...
        if %%~zA GTR 100 (
            echo Result: YES, size is adequate
        ) else (
            echo Result: NO, size is too small
        )
    )
)

echo.
echo [TEST 4] Directory listing of SQL files
dir *.sql

echo.
pause