# This script works only with the new scripting system that you enable through Settings-Advanced
# The first line indicates to run it with PowerShell
# All scripts should be saved as 'UTF-8 BOM encoding to ensure Unicode characters are interpreted properly by PowerShell

# OC sends the list of selected files as SELECTED_FILES environment variable and here we load it into $files variable that PowerShell can iterate over. $files are separated with NewLine \r\n
$files = if ([string]::IsNullOrEmpty($env:SELECTED_FILES)) {
    @()  # Create an empty array if the environment variable is null or empty
} else {
    $env:SELECTED_FILES -split '\r?\n'  # Split non-empty strings into an array
}

# OC sends current folder as CURRENT_DIR environment variable which you can use to construct the final path
$currentDir = $env:CURRENT_DIR

if ($files.Count -eq 0) {
    # If no files are selected, open the current directory in VS Code
    Write-Host "No files selected. Opening current directory in VS Code."
    Start-Process "code" -ArgumentList $currentDir
} else {
    # If files are selected, open each file in VS Code
    foreach ($file in $files) {
        if (Test-Path $file) {
            Write-Host "Opening file in VS Code: $file"
            Start-Process "code" -ArgumentList $file
        } else {
            Write-Host "File not found: $file"
        }
    }
}

# Exit PowerShell to close the window
exit
