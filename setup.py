#!/usr/bin/env python3
"""
Cross-platform setup script for EMR project.
Creates a virtual environment and installs dependencies.
"""

import os
import sys
import subprocess
import platform
from pathlib import Path

def check_python_version():
    """Check if Python version is 3.7 or higher."""
    if sys.version_info < (3, 7):
        print("Error: Python 3.7 or higher is required.")
        print(f"Current version: {sys.version}")
        sys.exit(1)
    print(f"[OK] Python {sys.version_info.major}.{sys.version_info.minor}.{sys.version_info.micro} detected")

def get_venv_path():
    """Get the path to the virtual environment."""
    return Path(__file__).parent / "venv"

def get_venv_python():
    """Get the path to Python in the virtual environment."""
    venv_path = get_venv_path()
    if platform.system() == "Windows":
        return venv_path / "Scripts" / "python.exe"
    else:
        return venv_path / "bin" / "python"

def get_venv_pip():
    """Get the path to pip in the virtual environment."""
    venv_path = get_venv_path()
    if platform.system() == "Windows":
        return venv_path / "Scripts" / "pip.exe"
    else:
        return venv_path / "bin" / "pip"

def create_venv():
    """Create a virtual environment if it doesn't exist."""
    venv_path = get_venv_path()
    
    if venv_path.exists():
        print(f"[OK] Virtual environment already exists at: {venv_path}")
        return False
    
    print("Creating virtual environment...")
    try:
        # venv is part of standard library, no need to install
        subprocess.check_call([sys.executable, "-m", "venv", str(venv_path)], 
                             stdout=subprocess.DEVNULL)
        print(f"[OK] Virtual environment created at: {venv_path}")
        return True
    except subprocess.CalledProcessError as e:
        print(f"Error creating virtual environment: {e}")
        sys.exit(1)
    except FileNotFoundError:
        print("Error: Python executable not found. Please ensure Python is installed and in PATH.")
        sys.exit(1)

def install_requirements():
    """Install requirements from requirements.txt."""
    requirements_file = Path(__file__).parent / "requirements.txt"
    
    if not requirements_file.exists():
        print("Warning: requirements.txt not found. Skipping dependency installation.")
        return
    
    venv_pip = get_venv_pip()
    
    if not venv_pip.exists():
        print(f"Error: pip not found at {venv_pip}")
        print("Virtual environment may be corrupted. Try deleting 'venv' folder and running setup again.")
        sys.exit(1)
    
    print("Installing dependencies from requirements.txt...")
    
    # Upgrade pip using python -m pip (more reliable than calling pip.exe directly)
    venv_python = get_venv_python()
    try:
        print("Upgrading pip...")
        subprocess.check_call([str(venv_python), "-m", "pip", "install", "--upgrade", "pip"], 
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except subprocess.CalledProcessError:
        # Pip upgrade failed, but that's okay - continue with installation
        print("Note: Could not upgrade pip, continuing with existing version...")
    
    # Install requirements (suppress verbose "already satisfied" messages)
    try:
        # Use --quiet to reduce verbosity, but show errors
        result = subprocess.run(
            [str(venv_pip), "install", "-r", str(requirements_file), "--quiet"],
            capture_output=True,
            text=True
        )
        
        if result.returncode != 0:
            # If there's an error, show the output
            print("Error installing dependencies:")
            if result.stdout:
                print(result.stdout)
            if result.stderr:
                print(result.stderr)
            sys.exit(1)
        
        print("[OK] Dependencies installed successfully")
    except subprocess.CalledProcessError as e:
        print(f"Error installing dependencies: {e}")
        sys.exit(1)

def print_activation_instructions():
    """Print instructions for activating the virtual environment."""
    venv_path = get_venv_path()
    system = platform.system()
    
    print("\n" + "="*60)
    print("Setup complete! To activate the virtual environment:")
    print("="*60)
    
    if system == "Windows":
        print("\nPowerShell:")
        print(f"  .\\venv\\Scripts\\Activate.ps1")
        print("\nCommand Prompt:")
        print(f"  venv\\Scripts\\activate.bat")
    else:
        print(f"  source venv/bin/activate")
    
    print("\nTo deactivate, run:")
    print("  deactivate")
    print("="*60 + "\n")

def main():
    """Main setup function."""
    print("="*60)
    print("EMR Setup Script")
    print("="*60 + "\n")
    
    # Check Python version
    check_python_version()
    
    # Create venv if needed
    venv_created = create_venv()
    
    # Install requirements
    install_requirements()
    
    # Print activation instructions
    print_activation_instructions()

if __name__ == "__main__":
    main()

