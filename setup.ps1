# Setup script for Windows (PowerShell)

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "EMR Setup Script (Windows PowerShell)" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Try to find Python (check multiple commands)
$pythonCmd = $null
$pythonVersion = $null

# Function to test if a Python command works
function Test-PythonCommand {
    param([string]$cmd)
    $ErrorActionPreference = "SilentlyContinue"
    $output = & $cmd --version 2>&1
    $ErrorActionPreference = "Continue"
    if ($LASTEXITCODE -eq 0 -and $output -match "Python \d+\.\d+") {
        return $output.ToString().Trim()
    }
    return $null
}

# Try 'py' first (Python Launcher for Windows)
if ($null -eq $pythonCmd) {
    $version = Test-PythonCommand "py"
    if ($null -ne $version) {
        $pythonCmd = "py"
        $pythonVersion = $version
    }
}

# Try 'python'
if ($null -eq $pythonCmd) {
    $version = Test-PythonCommand "python"
    if ($null -ne $version) {
        $pythonCmd = "python"
        $pythonVersion = $version
    }
}

# Try 'python3'
if ($null -eq $pythonCmd) {
    $version = Test-PythonCommand "python3"
    if ($null -ne $version) {
        $pythonCmd = "python3"
        $pythonVersion = $version
    }
}

# If still no Python found, try to install it
if ($null -eq $pythonCmd) {
    Write-Host "Python is not installed or not in PATH." -ForegroundColor Yellow
    Write-Host ""
    
    # Check if winget is available
    $wingetAvailable = $false
    try {
        $wingetCheck = winget --version 2>&1
        if ($LASTEXITCODE -eq 0) {
            $wingetAvailable = $true
        }
    } catch {
        $wingetAvailable = $false
    }
    
    if ($wingetAvailable) {
        Write-Host "Windows Package Manager (winget) detected. Would you like to install Python automatically?" -ForegroundColor Cyan
        Write-Host "This will install Python 3.12 from the Microsoft Store." -ForegroundColor Gray
        Write-Host ""
        $response = Read-Host "Install Python now? (Y/N)"
        
        if ($response -eq "Y" -or $response -eq "y" -or $response -eq "Yes" -or $response -eq "yes") {
            Write-Host ""
            Write-Host "Installing Python via winget..." -ForegroundColor Cyan
            Write-Host "This may take a few minutes. Please wait..." -ForegroundColor Gray
            Write-Host ""
            
            # Install Python using winget
            winget install Python.Python.3.12 --silent --accept-package-agreements --accept-source-agreements
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host ""
                Write-Host "[OK] Python installed successfully!" -ForegroundColor Green
                Write-Host "Refreshing environment variables..." -ForegroundColor Gray
                
                # Refresh PATH in current session
                $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
                
                # Wait a moment for PATH to update
                Start-Sleep -Seconds 2
                
                # Try to find Python again
                Write-Host "Checking for Python..." -ForegroundColor Gray
                $version = Test-PythonCommand "python"
                if ($null -ne $version) {
                    $pythonCmd = "python"
                    $pythonVersion = $version
                    Write-Host "[OK] Python detected: $pythonVersion" -ForegroundColor Green
                } else {
                    Write-Host ""
                    Write-Host "Python was installed but may not be available in this session." -ForegroundColor Yellow
                    Write-Host "Please close and reopen PowerShell, then run this script again." -ForegroundColor Yellow
                    Write-Host ""
                    Write-Host "Alternatively, you can manually add Python to PATH or restart your computer." -ForegroundColor Gray
                    exit 0
                }
            } else {
                Write-Host ""
                Write-Host "Failed to install Python via winget." -ForegroundColor Red
                Write-Host "Please install Python manually from: https://www.python.org/downloads/" -ForegroundColor Yellow
                Write-Host "Make sure to check 'Add Python to PATH' during installation." -ForegroundColor Yellow
                exit 1
            }
        } else {
            Write-Host ""
            Write-Host "Installation cancelled." -ForegroundColor Yellow
            Write-Host "Please install Python manually from: https://www.python.org/downloads/" -ForegroundColor Yellow
            Write-Host "Make sure to check 'Add Python to PATH' during installation." -ForegroundColor Yellow
            exit 1
        }
    } else {
        Write-Host "Windows Package Manager (winget) is not available." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Please install Python manually:" -ForegroundColor Yellow
        Write-Host "  1. Download from: https://www.python.org/downloads/" -ForegroundColor Cyan
        Write-Host "  2. Run the installer" -ForegroundColor Cyan
        Write-Host "  3. Make sure to check 'Add Python to PATH' during installation" -ForegroundColor Cyan
        Write-Host "  4. Restart PowerShell and run this script again" -ForegroundColor Cyan
        exit 1
    }
}

Write-Host "[OK] Python detected: $pythonVersion" -ForegroundColor Green
Write-Host "Using command: $pythonCmd" -ForegroundColor Gray
Write-Host ""

# Run the Python setup script
& $pythonCmd setup.py
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "Error: Setup script failed. Please check the error messages above." -ForegroundColor Red
    exit 1
}

# Automatically activate the virtual environment
Write-Host ""
if (Test-Path "venv\Scripts\Activate.ps1") {
    Write-Host "Activating virtual environment..." -ForegroundColor Green
    & "venv\Scripts\Activate.ps1"
    Write-Host ""
    Write-Host "[OK] Setup complete and virtual environment activated!" -ForegroundColor Green
    Write-Host "You can now use Python. Type 'deactivate' to exit the virtual environment." -ForegroundColor Gray
} else {
    Write-Host "Warning: Virtual environment not found. Setup may have failed." -ForegroundColor Yellow
    Write-Host "To activate manually, run: .\venv\Scripts\Activate.ps1" -ForegroundColor Gray
}

