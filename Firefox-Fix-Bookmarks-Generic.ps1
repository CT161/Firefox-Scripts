###################################################################
# SCRIPT: Firefox-Fix-Bookmarks.ps1
# =================================================================
# DESCRIPTION
#  This script helps Firefox recover from file corruption to its
#  BOOKMARKS and SEARCH HISTORY files (stored in a sqlite database)
#  When Firefox observes that specific files are missing from a
#  Firefox profile, the sqlite database files containing search 
#  history and bookmarks is automatically recreated.
#
#  Source: https://support.mozilla.org/en-US/kb/fix-bookmarks-and-history-will-not-be-functional
#  Visited: 2025-11-17
# =================================================================
# REVISION HISTORY
#  DATE        EDITOR      DESCRIPTION
#  ================================================================
#  2025-11-25  C.Taylor    - Added shebang line and comment
#                          - Improved script instructions
#  2025-11-17  C.Taylor    - Created
#  ================================================================
# INSTRUCTIONS
#  Before running this script, edit the "Set-Location -Path" line 
#  so that it is specific to the problematic Firefox profile
###################################################################

# Uncomment if you want to run on Linux/macOS with PowerShell Core
#!/usr/bin/env pwsh

# Import the necessary assembly for Windows Forms
Add-Type -AssemblyName System.Windows.Forms

# Show the message box
$result = [System.Windows.Forms.MessageBox]::Show("You should run this script with ADMINISTRATOR RIGHTS amd must cleanly exit from Firefox to release application filelocks before proceeding.`r`n`r`n`t(1) Start Firefox`r`n`t(2) Click the HAMBURGER`r`n`t(3) Select EXIT from the bottom of the HAMBURGER MENU.`r`n`r`nThis reset renames corrupted or locked files.  Firefox will recreate these renamed files when restarting", "Reset Firefox History and Bookmarks", [System.Windows.Forms.MessageBoxButtons]::OKCancel)

# Check the result of the message box
if ($result -eq [System.Windows.Forms.DialogResult]::OK) {
    # Change to the specified directory
    # Rather than browse for a profile file path every time a script is run, this script hard-codes the path as it does not change 
    # The following steps allow you to manually determine the Firefox profile path:
    #   (1) Open Firefox
    #   (2) Click on the HAMBURGER MENU icon
    #   (3) Select HELP (second to last option on the list)
    #   (4) Select MORE TROUBLESHOOTING INFORMATION
    #   (5) Scroll down to the PROFILE FOLDER row in the table and copy the path
    Set-Location -Path "C:\Users\<USER>\AppData\Roaming\Mozilla\Firefox\Profiles\<FIREFOX-PROFILE>"

    # Get current date in YYYYMMDD format
    $date = Get-Date -Format "yyyy-MM-dd"

    # Define the list of files
    $fileList = @("favicons.sqlite", "places.sqlite", "favicons.sqlite-shm", "favicons.sqlite-wal", "places.sqlite-shm", "places.sqlite-wal")

    Write-Output "The list of files is:"
    # Output each file prefixed with a tab character
    $fileList | ForEach-Object { Write-Output "`t$_" }

    # Loop through each file and rename according to specified rules
    $fileName = ""
    foreach ($file in $fileList) {
        if (Test-Path $file) {
            $fileName    = ""
            $fileName    = [System.IO.Path]::GetFullPath($file)                 # Get the file name without extension

            # Create new file name
            $newFileName = "$fileName-$date.old"
            # ECHO New filename:   $newFileName

            Write-Output "`tRenaming $file to $newFileName"
            
            # Check if the new file name already exists
            if (Test-Path $newFileName) {
                # Use -Force to overwrite if the file exists
                Rename-Item -Path $file -NewName $newFileName -Force

                # Confirmation Message
                Write-Output "File `r`n`t $fileName `r`n renamed to `r`n`t $newFileName `r`n not exist."

            } else {
                # File does not exist
                # Rename without -Force
                Rename-Item -Path $file -NewName $newFileName

                # Confirmation Message
                Write-Output "File `r`n`t $fileName `r`n does not exist and cannot be renamed to `r`n`t $newFileName."
            }
        } else {
            # Confirmation Message
            Write-Output "File `r`n`t $fileName `r`n does not exist."
        }
    }

    Write-Output "====================================================================`r`n`== SCRIPT EXECUTION COMPLETED`r`n====================================================================`r`n`== All existing critical files have been renamed so that FireFox can`r`n== recreate clean copies sufficient to restore `r`n== `r`n== `tHISTORY and BOOKMARK `r`n== `r`n== capabilities.`r`n===================================================================="

} else {
    # User selected Cancel, exit the script
    Write-Output "Script canceled by user."
    exit
}


