# This script works only with the new scripting system that you enable through Settings-Advanced
# All scripts should be saved as 'UTF-8 BOM' encoding to ensure Unicode characters are interpreted properly by PowerShell

# Load selected files into $files array
$files = if ([string]::IsNullOrEmpty($env:SELECTED_FILES)) {
    @()  # Create an empty array if no files are selected
} else {
    $env:SELECTED_FILES -split '\r?\n'  # Split into an array
}

# Ask user for rotation direction
$rotateDir = Read-Host "Rotate images left (L) or right (R)? [L/R]"
$rotateAngle = if ($rotateDir -eq 'L' -or $rotateDir -eq 'l') {
    -90
} elseif ($rotateDir -eq 'R' -or $rotateDir -eq 'r') {
    90
} else {
    Write-Host "Invalid input. Please enter L or R."
    exit
}

# Rotate each JPG file
if ($files.Count -eq 0) {
    Write-Host "No files to process."
} else {
    foreach ($file in $files) {
        if (Test-Path $file -PathType Leaf) {
            $extension = [System.IO.Path]::GetExtension($file)
            if ($extension -eq '.jpg' -or $extension -eq '.JPG') {
                $outputFile = [System.IO.Path]::Combine([System.IO.Path]::GetDirectoryName($file), ([System.IO.Path]::GetFileNameWithoutExtension($file) + "_rotated.jpg"))
                magick "$file" -rotate $rotateAngle "$outputFile"
                Write-Host "Rotated: $file"
            }
        } else {
            Write-Host "File not found: $file"
        }
    }
}

Write-Host "Selected JPG files have been rotated $rotateAngle degrees $rotateDir."

# Auto-close this PowerShell window when done.
$closeInSeconds = 3
Write-Host "Done. Closing in $closeInSeconds seconds..."
Start-Sleep -Seconds $closeInSeconds
Stop-Process -Id $PID -Force
