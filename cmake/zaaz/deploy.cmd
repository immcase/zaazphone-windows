@echo off
rem Puts next to the app what it needs to run: the SDK's DLLs, plugins and data, and Qt.
rem Called by zaaz-build.cmd with ZPS_SDK, ZPS_QT, ZPS_BUILD and ZPS_ROOT set.
setlocal
set SDK=%ZPS_SDK:/=\%
set OUT=%ZPS_BUILD:/=\%\OUTPUT
set RC=robocopy /NJH /NJS /NFL /NDL /NP /R:1 /W:1
%RC% "%SDK%\bin" "%OUT%\bin" *.dll /XF *tester* CsWrapper.dll
if errorlevel 8 exit /b 1
%RC% "%SDK%\lib\mediastreamer\plugins" "%OUT%\lib\mediastreamer\plugins" *.dll /XF libmsopenh264.dll
if errorlevel 8 exit /b 1
for %%D in (belr linphone images sounds) do (
  %RC% "%SDK%\share\%%D" "%OUT%\share\%%D" /E
  if errorlevel 8 exit /b 1
)
for %%E in ("%OUT%\bin\*.exe") do windeployqt --release --no-compiler-runtime --verbose 0 --qmldir "%ZPS_ROOT%Linphone/view" "%%E" || exit /b 1
exit /b 0
