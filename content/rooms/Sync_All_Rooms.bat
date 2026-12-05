@echo off
setlocal
cd /d "%~dp0" || goto :error
if not exist "01.basement.stb" goto :error
if not exist "16.dark room.stb" goto :error

echo [1/2] Basement
for %%F in (
    "02.cellar.stb"
    "03.burning basement.stb"
    "04.caves.stb"
    "05.catacombs.stb"
    "06.flooded caves.stb"
    "27.downpour.stb"
    "28.dross.stb"
) do (
    copy /b /y "01.basement.stb" "%%~F" >nul || goto :error
    fc /b "01.basement.stb" "%%~F" >nul || goto :error
    echo [OK] %%~F
)

echo.
echo [2/2] Dark Room
for %%F in (
    "10.womb.stb"
    "11.utero.stb"
    "12.scarred womb.stb"
    "15.cathedral.stb"
    "17.chest.stb"
    "33.corpse.stb"
) do (
    copy /b /y "16.dark room.stb" "%%~F" >nul || goto :error
    fc /b "16.dark room.stb" "%%~F" >nul || goto :error
    echo [OK] %%~F
)

echo.
echo All 13 files copied and verified successfully.
pause
exit /b 0

:error
echo.
echo ERROR: Source missing, copy or verification failed. Check the files above.
pause
exit /b 1
