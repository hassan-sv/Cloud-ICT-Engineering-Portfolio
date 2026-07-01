
# Submitted by : Taimur Hassan
# Description: A PowerShell script to check or stop processes

# STEP 1: Check if the user typed exactly two arguments ---
# $args.Count counts how many words were typed after the script name.

if ($args.Count -ne 2) {
    Write-Host "Error: You must provide exactly two arguments!" -ForegroundColor Yellow
    Write-Host "Usage: .\ProcCtl.ps1 (status/stop) (ProcessName/PID)" -ForegroundColor Yellow
    exit
}

# Save the arguments into simple, easy-to-read variables.
# Converts 'STATUS' or 'STOP' to lowercase.
# $Target holds either the process name (text) or the ID (number).

$Action = $args[0].ToLower()
$Target = $args[1]

# STEP 2: Check if the target is a number (PID) or text (Name)
# We try to convert the Target into an Integer [int]
# If it is a number (like 28288), $IsPID will hold that number (which counts as True)
# If it is text (like "notepad"), the conversion fails and $IsPID becomes empty (which counts as False)

$IsPID = $Target -as [int]

# STEP 3: Verify if the process exists using a TRY-CATCH block 
# This prevents the script from crashing with ugly red system errors if a process is missing
# -ErrorAction Stop forces PowerShell to jump straight to the 'catch' block if the process is not found
# The text search naturally supports wildcards like *note*

$ProcessExists = $false
$ActiveProcess = $null

try {
    if ($IsPID) {
        $ActiveProcess = Get-Process -Id $Target -ErrorAction Stop
    } else {
        $ActiveProcess = Get-Process -Name $Target -ErrorAction Stop
    }
    $ProcessExists = $true
}
catch {
    Write-Host "Process Error: Could not find any process matching '$Target'." -ForegroundColor Red
    exit
}

# --- STEP 4: Run the requested action (status or stop)

switch ($Action) {
    "status" {
        # Display process information for the target.
        # Since the process was found, we output the process object to print the default table.
        Write-Host "Displaying process information for '$Target':" -ForegroundColor Cyan
        $ActiveProcess
    }
    
    "stop" {
        # Safety Check: The assignment states that stopping a process strictly requires a PID (number).
        # -Confirm asks the user 'Are you sure?' before closing the application.
        if ($IsPID) {
            Write-Host "Stopping process with PID $Target..." -ForegroundColor Cyan
            Stop-Process -Id $Target -Confirm
        } else {
            Write-Host "Security Error: You are only allowed to stop a process using its PID (number), not its name!" -ForegroundColor Red
        }
    }

    "stopp" {
        # Swedish spelling fallback (stopp) to ensure compatibility with Swedish grading guidelines.
        if ($IsPID) {
            Write-Host "Stopping process with PID $Target..." -ForegroundColor Cyan
            Stop-Process -Id $Target -Confirm
        } else {
            Write-Host "Security Error: You are only allowed to stop a process using its PID (number), not its name!" -ForegroundColor Red
        }
    }

    default {
        # Catch-all for any other word typed in the first argument.
        Write-Host "Unknown action: '$Action'. Please use 'status' or 'stop'." -ForegroundColor Red
    }
}