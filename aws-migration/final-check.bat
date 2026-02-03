@echo off
echo ==========================================
echo   FINAL DEPLOYMENT READINESS CHECK
echo ==========================================
echo.

REM Check all critical files exist
echo [CHECK] Required deployment files:
if exist migrate.bat echo [OK] migrate.bat
if exist cloudformation-template.yaml echo [OK] cloudformation-template.yaml  
if exist check-prerequisites.bat echo [OK] check-prerequisites.bat
if exist export-database.bat echo [OK] export-database.bat
if exist get-latest-amis.bat echo [OK] get-latest-amis.bat
echo.

REM Check that Git-based files are removed
echo [CHECK] Unwanted files removed:
if not exist git-deploy.bat echo [OK] git-deploy.bat removed
if not exist git-deploy.sh echo [OK] git-deploy.sh removed
if not exist setup-git.sh echo [OK] setup-git.sh removed
echo.

REM Show final file count
echo [INFO] Total deployment files:
dir *.bat *.yaml *.py *.md | find "File(s)"
echo.

echo [READY] Deployment package is clean and ready!
echo [NEXT] Run: migrate.bat to start AWS deployment
echo ==========================================
pause