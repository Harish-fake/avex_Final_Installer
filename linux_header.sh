#!/usr/bin/env bash
# ══════════════════════════════════════════════════════
#  AVEX — Private Developer Assistant
#  Linux Installer v1.0.0
#  Author: Arunprakash
# ══════════════════════════════════════════════════════
set -e

APP_NAME="Avex"
INSTALL_DIR="$HOME/.local/share/avex"
BIN_LINK="$HOME/.local/bin/avex"
DESKTOP_FILE="$HOME/.local/share/applications/avex.desktop"

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo -e "${CYAN}════════════════════════════════════════${NC}"
echo -e "${CYAN}  AVEX — Private Developer Assistant${NC}"
echo -e "${CYAN}  Linux Installer v1.0.0${NC}"
echo -e "${CYAN}════════════════════════════════════════${NC}"
echo ""

# ── Check Python ──
echo -e "${YELLOW}[1/6] Checking Python...${NC}"
if command -v python3 &>/dev/null; then
    PY_VER=$(python3 --version)
    echo -e "  ${GREEN}Found: $PY_VER${NC}"
else
    echo -e "  ${RED}ERROR: python3 not found.${NC}"
    echo "  Install it with:"
    echo "    Ubuntu/Debian: sudo apt install python3 python3-pip python3-tk python3-venv"
    echo "    Fedora:        sudo dnf install python3 python3-pip python3-tkinter"
    echo "    Arch:          sudo pacman -S python python-pip tk"
    exit 1
fi

# ── Check tkinter ──
if ! python3 -c "import tkinter" 2>/dev/null; then
    echo -e "  ${RED}ERROR: tkinter not found.${NC}"
    echo "  Install it with:"
    echo "    Ubuntu/Debian: sudo apt install python3-tk"
    echo "    Fedora:        sudo dnf install python3-tkinter"
    echo "    Arch:          sudo pacman -S tk"
    exit 1
fi
echo -e "  ${GREEN}tkinter: OK${NC}"

# ── Extract payload ──
echo -e "${YELLOW}[2/6] Extracting files to $INSTALL_DIR...${NC}"
mkdir -p "$INSTALL_DIR"

ARCHIVE_START=$(awk '/^__PAYLOAD_BELOW__$/{print NR + 1; exit 0}' "$0")
tail -n +"$ARCHIVE_START" "$0" | tar -xzf - -C "$INSTALL_DIR"

FILE_COUNT=$(find "$INSTALL_DIR" -type f | wc -l)
echo -e "  ${GREEN}Extracted $FILE_COUNT files${NC}"

# ── Install Python dependencies ──
echo -e "${YELLOW}[3/6] Installing Python dependencies...${NC}"
cd "$INSTALL_DIR"

if python3 -m venv venv 2>/dev/null; then
    . venv/bin/activate
    pip install -r requirements.txt --quiet 2>/dev/null
    deactivate
    echo -e "  ${GREEN}Dependencies installed (virtual environment)${NC}"
else
    python3 -m pip install -r requirements.txt --quiet --user 2>/dev/null
    echo -e "  ${GREEN}Dependencies installed (user)${NC}"
fi

# ── Install Git (if missing) ──
echo -e "${YELLOW}[4/6] Checking Git...${NC}"
if command -v git &>/dev/null; then
    GIT_VER=$(git --version)
    echo -e "  ${GREEN}Found: $GIT_VER${NC}"
else
    echo -e "  ${YELLOW}Git not found — installing automatically...${NC}"
    INSTALLED=false
    if command -v apt-get &>/dev/null; then
        sudo apt-get install -y git 2>/dev/null && INSTALLED=true
    elif command -v dnf &>/dev/null; then
        sudo dnf install -y git 2>/dev/null && INSTALLED=true
    elif command -v pacman &>/dev/null; then
        sudo pacman -S --noconfirm git 2>/dev/null && INSTALLED=true
    elif command -v zypper &>/dev/null; then
        sudo zypper install -y git 2>/dev/null && INSTALLED=true
    fi
    if $INSTALLED && command -v git &>/dev/null; then
        echo -e "  ${GREEN}Git installed successfully${NC}"
    else
        echo -e "  ${RED}WARNING: Could not auto-install Git.${NC}"
        echo "  Please install it manually:"
        echo "    Ubuntu/Debian: sudo apt install git"
        echo "    Fedora:        sudo dnf install git"
        echo "    Arch:          sudo pacman -S git"
        echo "  Git is required to upload projects to GitHub."
    fi
fi

# ── Create launcher script ──
echo -e "${YELLOW}[5/6] Creating launcher...${NC}"
mkdir -p "$(dirname "$BIN_LINK")"

printf '#!/usr/bin/env bash\nSCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"\ncd "$SCRIPT_DIR"\nif [ -d "venv" ]; then . venv/bin/activate; fi\npython3 app_gui_modern.py "$@"\n' > "$INSTALL_DIR/avex.sh"
chmod +x "$INSTALL_DIR/avex.sh"

ln -sf "$INSTALL_DIR/avex.sh" "$BIN_LINK" 2>/dev/null || true
echo -e "  ${GREEN}Launcher: $BIN_LINK${NC}"

# ── Create desktop entry ──
echo -e "${YELLOW}[6/6] Creating desktop entry...${NC}"
mkdir -p "$(dirname "$DESKTOP_FILE")"

printf "[Desktop Entry]\nName=Avex\nComment=Private Developer Assistant\nExec=%s/avex.sh\nIcon=%s/assets/icon.ico\nTerminal=false\nType=Application\nCategories=Development;Utility;\nStartupNotify=true\n" "$INSTALL_DIR" "$INSTALL_DIR" > "$DESKTOP_FILE"

update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

echo ""
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo -e "${GREEN}  Installation complete!${NC}"
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo ""
echo "  Launch Avex:"
echo "    - From terminal:  avex"
echo "    - From app menu:  Search for 'Avex'"
echo ""
echo "  Installed to: $INSTALL_DIR"
echo ""
echo "  To uninstall:"
echo "    rm -rf $INSTALL_DIR $BIN_LINK $DESKTOP_FILE"
echo ""

exit 0
__PAYLOAD_BELOW__
