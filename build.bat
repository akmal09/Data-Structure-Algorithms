@echo off
setlocal EnableDelayedExpansion

REM ═══════════════════════════════════════════════════════════
REM  CONFIGURATION
REM ═══════════════════════════════════════════════════════════

set WAR_NAME=web-app
set PROJECT_DIR=%~dp0web-app
set SRC_DIR=%PROJECT_DIR%\src
set LIB_DIR=%PROJECT_DIR%\lib
set OUT_DIR=%PROJECT_DIR%\out\classes
set WAR_BUILD_DIR=%PROJECT_DIR%\war-build
set WEB_XML=%PROJECT_DIR%\web\WEB-INF\web.xml

REM Use CATALINA_HOME env var if set, otherwise use default path
if "%CATALINA_HOME%"=="" (
    set TOMCAT_HOME=C:\tomcat9
) else (
    set TOMCAT_HOME=%CATALINA_HOME%
)

echo.
echo ═══════════════════════════════════════════════════════════
echo  BUILD CONFIG
echo ═══════════════════════════════════════════════════════════
echo  WAR Name    : %WAR_NAME%.war
echo  Project Dir : %PROJECT_DIR%
echo  Tomcat Home : %TOMCAT_HOME%
echo ═══════════════════════════════════════════════════════════
echo.

REM ═══════════════════════════════════════════════════════════
REM  STEP 1 — CLEAN previous build
REM ═══════════════════════════════════════════════════════════
echo [1/6] Cleaning previous build...

if exist "%OUT_DIR%" (
    rmdir /S /Q "%OUT_DIR%"
)
if exist "%WAR_BUILD_DIR%" (
    rmdir /S /Q "%WAR_BUILD_DIR%"
)
if exist "%PROJECT_DIR%\%WAR_NAME%.war" (
    del /Q "%PROJECT_DIR%\%WAR_NAME%.war"
)

echo       Done.

REM ═══════════════════════════════════════════════════════════
REM  STEP 2 — COMPILE Java source files
REM ═══════════════════════════════════════════════════════════
echo [2/6] Compiling Java source files...

mkdir "%OUT_DIR%"

REM Collect all .java files into a temp file
dir /s /b "%SRC_DIR%\*.java" > "%PROJECT_DIR%\sources.txt"

javac -cp "%LIB_DIR%\servlet-api.jar;%LIB_DIR%\gson-2.10.1.jar" ^
      -d "%OUT_DIR%" ^
      @"%PROJECT_DIR%\sources.txt"

if errorlevel 1 (
    echo.
    echo [ERROR] Compilation failed. Fix the errors above and try again.
    del /Q "%PROJECT_DIR%\sources.txt"
    goto :end
)

del /Q "%PROJECT_DIR%\sources.txt"
echo       Done.

REM ═══════════════════════════════════════════════════════════
REM  STEP 3 — ASSEMBLE WAR folder structure
REM ═══════════════════════════════════════════════════════════
echo [3/6] Assembling WAR folder structure...

mkdir "%WAR_BUILD_DIR%\WEB-INF\classes"
mkdir "%WAR_BUILD_DIR%\WEB-INF\lib"

xcopy /E /Q "%OUT_DIR%\*" "%WAR_BUILD_DIR%\WEB-INF\classes\"
copy /Y "%WEB_XML%" "%WAR_BUILD_DIR%\WEB-INF\web.xml" > nul
copy /Y "%LIB_DIR%\gson-2.10.1.jar" "%WAR_BUILD_DIR%\WEB-INF\lib\" > nul

echo       Done.

REM ═══════════════════════════════════════════════════════════
REM  STEP 4 — PACKAGE into WAR file
REM ═══════════════════════════════════════════════════════════
echo [4/6] Packaging into %WAR_NAME%.war...

cd "%WAR_BUILD_DIR%"
jar cf "%PROJECT_DIR%\%WAR_NAME%.war" .
cd "%~dp0"

if errorlevel 1 (
    echo.
    echo [ERROR] WAR packaging failed.
    goto :end
)

echo       Done.

REM ═══════════════════════════════════════════════════════════
REM  STEP 5 — DEPLOY to Tomcat
REM ═══════════════════════════════════════════════════════════
echo [5/6] Deploying to Tomcat...

if not exist "%TOMCAT_HOME%\webapps" (
    echo.
    echo [ERROR] Tomcat not found at: %TOMCAT_HOME%
    echo         Update TOMCAT_HOME in this script or set CATALINA_HOME env variable.
    goto :end
)

REM Remove old deployment if exists
if exist "%TOMCAT_HOME%\webapps\%WAR_NAME%.war" (
    del /Q "%TOMCAT_HOME%\webapps\%WAR_NAME%.war"
)
if exist "%TOMCAT_HOME%\webapps\%WAR_NAME%" (
    rmdir /S /Q "%TOMCAT_HOME%\webapps\%WAR_NAME%"
)

copy /Y "%PROJECT_DIR%\%WAR_NAME%.war" "%TOMCAT_HOME%\webapps\" > nul

echo       Done.

REM ═══════════════════════════════════════════════════════════
REM  STEP 6 — START Tomcat
REM ═══════════════════════════════════════════════════════════
echo [6/6] Starting Tomcat...

REM Stop Tomcat if already running
call "%TOMCAT_HOME%\bin\shutdown.bat" 2>nul
timeout /T 3 /NOBREAK > nul

call "%TOMCAT_HOME%\bin\startup.bat"

echo.
echo ═══════════════════════════════════════════════════════════
echo  BUILD SUCCESSFUL
echo ═══════════════════════════════════════════════════════════
echo  App running at:
echo  http://localhost:8080/%WAR_NAME%/api/todos
echo  http://localhost:8080/%WAR_NAME%/api/tags
echo ═══════════════════════════════════════════════════════════
echo.

:end
endlocal
