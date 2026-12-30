@echo off
rem ZaazPhone build: only the Qt app is compiled, against Belledonne's prebuilt Windows SDK. See ZAAZ.md.
rem Usage: zaaz-build.cmd   (at most 4 jobs, below-normal priority)
setlocal
set ZPS_ROOT=%~dp0
set ZPS_ROOT=%ZPS_ROOT:\=/%
if not defined ZPS_SDK set ZPS_SDK=C:/dev/tools/zps/sdk/linphone-sdk/win64
if not defined ZPS_QT set ZPS_QT=C:/dev/tools/zps/Qt/6.10.3/msvc2022_64
if not defined ZPS_BUILD set ZPS_BUILD=C:/dev/tools/zps/b
call "%ProgramFiles%\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
set PATH=%ZPS_QT:/=\%\bin;%PATH%
cmake -S "%~dp0." -B "%ZPS_BUILD%" -G Ninja -DCMAKE_BUILD_TYPE=Release -DLINPHONE_QT_ONLY=ON -DLINPHONEAPP_VERSION=6.2.6 -DZAAZ_SDK_VERSION=5.5.50-pre.12 ^
  "-DLINPHONE_OUTPUT_DIR=%ZPS_SDK%" "-DCMAKE_PREFIX_PATH=%ZPS_SDK%;%ZPS_QT%" "-DCMAKE_PROJECT_Linphone_INCLUDE=%ZPS_ROOT%cmake/zaaz/prebuilt-sdk.cmake" -DENABLE_CRASH_HANDLER=NO -DENABLE_APP_PACKAGING=OFF || exit /b 1
start "" /belownormal /b /wait cmake --build "%ZPS_BUILD%" --target install -j 4
if errorlevel 1 exit /b 1
call "%~dp0cmake\zaaz\deploy.cmd"
exit /b %ERRORLEVEL%
