#!/bin/bash
# Setup script for Unix/Linux/Mac

echo "============================================================"
echo "EMR Setup Script (Unix/Linux/Mac)"
echo "============================================================"
echo ""

# Function to detect OS and package manager
detect_package_manager() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if command -v brew &> /dev/null; then
            echo "brew"
        else
            echo "none"
        fi
    elif [[ -f /etc/debian_version ]]; then
        # Debian/Ubuntu
        if command -v apt-get &> /dev/null; then
            echo "apt"
        else
            echo "none"
        fi
    elif [[ -f /etc/redhat-release ]]; then
        # RedHat/CentOS/Fedora
        if command -v dnf &> /dev/null; then
            echo "dnf"
        elif command -v yum &> /dev/null; then
            echo "yum"
        else
            echo "none"
        fi
    elif [[ -f /etc/arch-release ]]; then
        # Arch Linux
        if command -v pacman &> /dev/null; then
            echo "pacman"
        else
            echo "none"
        fi
    else
        echo "unknown"
    fi
}

# Function to install Python using detected package manager
install_python() {
    local pkg_manager=$1
    
    case $pkg_manager in
        "brew")
            echo "Installing Python via Homebrew..."
            brew install python3
            ;;
        "apt")
            echo "Installing Python via apt-get (requires sudo)..."
            sudo apt-get update
            sudo apt-get install -y python3 python3-pip python3-venv
            ;;
        "dnf")
            echo "Installing Python via dnf (requires sudo)..."
            sudo dnf install -y python3 python3-pip
            ;;
        "yum")
            echo "Installing Python via yum (requires sudo)..."
            sudo yum install -y python3 python3-pip
            ;;
        "pacman")
            echo "Installing Python via pacman (requires sudo)..."
            sudo pacman -S --noconfirm python python-pip
            ;;
        *)
            return 1
            ;;
    esac
}

# Check if Python 3 is installed
if ! command -v python3 &> /dev/null; then
    echo "Python 3 is not installed."
    echo ""
    
    PKG_MANAGER=$(detect_package_manager)
    
    if [[ "$PKG_MANAGER" != "none" && "$PKG_MANAGER" != "unknown" ]]; then
        echo "Detected package manager: $PKG_MANAGER"
        echo "Would you like to install Python 3 automatically?"
        echo ""
        read -p "Install Python 3 now? (y/n): " -n 1 -r
        echo ""
        
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            echo ""
            if install_python "$PKG_MANAGER"; then
                echo ""
                echo "[OK] Python 3 installed successfully!"
                echo ""
                
                # Refresh PATH
                export PATH="$PATH:/usr/local/bin:/opt/homebrew/bin"
                
                # Verify installation
                if command -v python3 &> /dev/null; then
                    PYTHON_VERSION=$(python3 --version 2>&1)
                    echo "[OK] Python 3 detected: $PYTHON_VERSION"
                else
                    echo "Python was installed but may not be in PATH."
                    echo "Please restart your terminal and run this script again."
                    exit 0
                fi
            else
                echo ""
                echo "Failed to install Python automatically."
                echo "Please install Python 3 manually:"
                echo "  - macOS: brew install python3"
                echo "  - Ubuntu/Debian: sudo apt-get install python3 python3-pip python3-venv"
                echo "  - Fedora: sudo dnf install python3 python3-pip"
                echo "  - Arch: sudo pacman -S python python-pip"
                echo "  - Or download from: https://www.python.org/downloads/"
                exit 1
            fi
        else
            echo ""
            echo "Installation cancelled."
            echo "Please install Python 3 manually:"
            echo "  - macOS: brew install python3"
            echo "  - Ubuntu/Debian: sudo apt-get install python3 python3-pip python3-venv"
            echo "  - Fedora: sudo dnf install python3 python3-pip"
            echo "  - Arch: sudo pacman -S python python-pip"
            echo "  - Or download from: https://www.python.org/downloads/"
            exit 1
        fi
    else
        echo "Could not detect a supported package manager."
        echo "Please install Python 3 manually:"
        echo "  - macOS: brew install python3 (if Homebrew is installed)"
        echo "  - Ubuntu/Debian: sudo apt-get install python3 python3-pip python3-venv"
        echo "  - Fedora: sudo dnf install python3 python3-pip"
        echo "  - Arch: sudo pacman -S python python-pip"
        echo "  - Or download from: https://www.python.org/downloads/"
        exit 1
    fi
else
    PYTHON_VERSION=$(python3 --version 2>&1)
    echo "[OK] Python 3 detected: $PYTHON_VERSION"
fi

echo ""

# Run the Python setup script
set -e
if ! python3 setup.py; then
    echo ""
    echo "Error: Setup script failed. Please check the error messages above."
    exit 1
fi
set +e

# Automatically activate the virtual environment
echo ""
if [ -f "venv/bin/activate" ]; then
    echo "Activating virtual environment..."
    source venv/bin/activate
    echo ""
    echo "[OK] Setup complete and virtual environment activated!"
    echo "You can now use Python. Type 'deactivate' to exit the virtual environment."
else
    echo "Warning: Virtual environment not found. Setup may have failed."
    echo "To activate manually, run: source venv/bin/activate"
fi

