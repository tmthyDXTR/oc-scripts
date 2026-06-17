@echo off
setlocal

:: Create "jpg" folder if it doesn't exist
if not exist "jpg" mkdir "jpg"

:: Move to the jpg folder and use mogrify to convert all PNGs
pushd "jpg"
mogrify -format jpg "*.png"
popd

echo Conversion complete. JPGs are in the "jpg" folder.
pause
