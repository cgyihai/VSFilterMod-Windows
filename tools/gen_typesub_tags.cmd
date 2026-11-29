@echo off
rem Post-build step: extract the TypeSub editor tag metadata embedded in
rem csriapi.cpp and write vsfiltermod-tags.json next to the built DLL, so
rem editors can discover this build's extension tags with plain file IO.
rem %1 = project directory (with trailing backslash)
rem %2 = output directory (with trailing backslash)

setlocal
set "SCRIPT=%~1..\..\tools\extract_typesub_tags.py"
set "OUT=%~2vsfiltermod-tags.json"

rem Locate a Python interpreter: PATH first, then the py launcher.
set "PY="
where python >nul 2>&1 && set "PY=python"
if not defined PY (
    where py >nul 2>&1 && set "PY=py"
)
if not defined PY (
    echo gen_typesub_tags: WARNING: python not found, skipping vsfiltermod-tags.json
    exit /b 0
)

"%PY%" "%SCRIPT%" "%~1csriapi.cpp" "%OUT%"
if errorlevel 1 (
    echo gen_typesub_tags: ERROR: tag metadata extraction failed
    exit /b 1
)

rem Bundle the usage documentation next to the DLL (repo root is two levels
rem up from the project directory). Missing files are not fatal.
for %%F in (USAGE.md USAGE.zh-CN.md) do (
    if exist "%~1..\..\%%F" copy /y "%~1..\..\%%F" "%~2%%F" >nul
)

endlocal
exit /b 0
