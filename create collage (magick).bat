@echo off
setlocal enabledelayedexpansion

echo Starting collage creation script...

:: Ask if original files should be deleted after collage creation
set "delete_originals="
set /p "delete_originals=Do you want to delete the original files after creating the collage? (y/n): "
if /i "%delete_originals%" neq "y" (
    set "delete_originals=n"
)

:: Check if ImageMagick is installed
where magick >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo ImageMagick is not installed. Please install it first.
    pause
    exit /b 1
)

:: Get the current directory name for the output filename
for %%* in (.) do set "dirname=%%~nx*"
set "output=%dirname%.jpg"

echo Counting JPG and PNG files...
:: Count the number of JPG and PNG files
set "count=0"
for %%F in (*.jpg *.png) do set /a "count+=1"

if %count% equ 0 (
    echo No JPG or PNG files found in the current directory.
    pause
    exit /b 1
)

echo Found %count% image(s).
echo Calculating grid for widescreen aspect ratio...
:: Calculate rows and columns for a widescreen grid (aspect ratio ~1.7)
for /f %%C in ('powershell -command "[math]::Ceiling([math]::Sqrt(%count% * 1.7))"') do set "cols=%%C"
set /a "rows = (%count% + cols - 1) / cols"
echo Grid will be %cols% columns x %rows% rows.

echo Creating temporary directory for processed images...
:: Create a temporary directory for processed images
set "tempdir=temp_processed"
if not exist "%tempdir%" mkdir "%tempdir%"

echo Processing images and adding labels...
:: Process each image with ID and filename labels (keeping original style)
set "id=1"
set "processed_files="
for %%F in (*.jpg *.png) do (
    echo Processing image !id! / %count%: %%F
    set "processed=%tempdir%\!id!_processed.jpg"
    
    :: Create the processed image with labels (matching original appearance)
    magick "%%F" -resize 800x ^
        -background black -fill white -pointsize 35 label:"!id!" ^
        -gravity northwest -geometry +5+5 -composite ^
        -fill white -pointsize 15 label:"%%~nF" ^
        -gravity southwest -geometry +5+5 -composite ^
        "!processed!"
    
    :: Add to the list of processed files (with quotes for spaces)
    if defined processed_files (
        set "processed_files=!processed_files! "!processed!""
    ) else (
        set "processed_files="!processed!""
    )
    
    set /a "id+=1"
)

echo Creating collage montage...
:: Create the collage directly from the processed files
magick montage !processed_files! -tile %cols%x%rows% -geometry +5+5 -background black "%output%"

:: Verify collage was created before deleting originals
if exist "%output%" (
    echo Collage created successfully as "%output%" with %cols% columns and %rows% rows.
    
    if /i "%delete_originals%" equ "y" (
        echo Deleting original files...
        for %%F in (*.jpg *.png) do (
            if /i not "%%~nxF"=="%output%" del "%%F"
        )
        echo Original files have been deleted.
    )
) else (
    echo Error: Collage was not created. Original files were NOT deleted.
    rmdir /s /q "%tempdir%" >nul 2>&1
    pause
    exit /b 1
)

echo Cleaning up temporary files...
:: Clean up: remove temporary directory
rmdir /s /q "%tempdir%" >nul 2>&1

echo Process completed successfully.
pause