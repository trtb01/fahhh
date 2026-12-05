#!/usr/bin/env sh
# Installer for fahhh (Linux & macOS)

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SOURCE_SCRIPT="$SCRIPT_DIR/fahhh"
OS=$(uname -s 2>/dev/null || echo unknown)

ACTION="install"
INSTALL_DIR=""
USE_SYSTEM=0

usage() {
    cat <<'EOF'
fahhh installer (Linux & macOS)

Usage:
  ./install.sh [options]

Options:
  --dir <path>      Install into a specific directory
  --prefix <path>   Install into <path>/bin
  --system          Install system-wide into /usr/local/bin
  --uninstall       Remove fahhh from the install directory
  -h, --help        Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dir)
            if [ "$#" -lt 2 ]; then
                printf 'Error: --dir requires a path argument.\n' >&2
                exit 1
            fi
            INSTALL_DIR="$2"
            shift 2
            ;;
        --prefix)
            if [ "$#" -lt 2 ]; then
                printf 'Error: --prefix requires a path argument.\n' >&2
                exit 1
            fi
            INSTALL_DIR="${2%/}/bin"
            shift 2
            ;;
        --system)
            USE_SYSTEM=1
            shift
            ;;
        --uninstall)
            ACTION="uninstall"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            printf 'Error: unknown option: %s\n\n' "$1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

case "$OS" in
    Linux|Darwin)
        ;;
    *)
        printf 'Warning: detected OS "%s". This installer is built for Linux and macOS.\n' "$OS" >&2
        ;;
esac

resolve_default_dir() {
    if [ "$USE_SYSTEM" -eq 1 ] || [ "$(id -u)" -eq 0 ]; then
        printf '/usr/local/bin\n'
        return
    fi

    if [ "$OS" = "Darwin" ]; then
        if [ -d "/opt/homebrew/bin" ] && [ -w "/opt/homebrew/bin" ]; then
            printf '/opt/homebrew/bin\n'
            return
        fi
        if [ -d "/usr/local/bin" ] && [ -w "/usr/local/bin" ]; then
            printf '/usr/local/bin\n'
            return
        fi
    fi

    printf '%s/.local/bin\n' "$HOME"
}

if [ -z "$INSTALL_DIR" ]; then
    INSTALL_DIR=$(resolve_default_dir)
fi

TARGET_PATH="${INSTALL_DIR%/}/fahhh"

if [ "$ACTION" = "uninstall" ]; then
    if [ -e "$TARGET_PATH" ] || [ -L "$TARGET_PATH" ]; then
        if [ ! -w "$INSTALL_DIR" ]; then
            printf 'Error: no write permission for %s.\n' "$INSTALL_DIR" >&2
            printf 'Try: sudo ./install.sh --uninstall --dir "%s"\n' "$INSTALL_DIR" >&2
            exit 1
        fi
        rm -f "$TARGET_PATH"
        printf 'Uninstalled fahhh from %s\n' "$TARGET_PATH"
    else
        printf 'fahhh was not found at %s\n' "$TARGET_PATH"
        if existing=$(command -v fahhh 2>/dev/null); then
            printf 'Note: another fahhh was found in PATH at %s\n' "$existing"
            printf 'To remove it, run: ./install.sh --uninstall --dir "%s"\n' "$(dirname -- "$existing")"
        fi
    fi
    exit 0
fi

if [ ! -f "$SOURCE_SCRIPT" ]; then
    printf 'Error: could not find "%s". Run this script from the fahhh directory.\n' "$SOURCE_SCRIPT" >&2
    exit 1
fi

if [ ! -d "$INSTALL_DIR" ]; then
    if ! mkdir -p "$INSTALL_DIR" 2>/dev/null; then
        printf 'Error: could not create %s (permission denied).\n' "$INSTALL_DIR" >&2
        printf 'Try running with sudo: sudo ./install.sh --dir "%s"\n' "$INSTALL_DIR" >&2
        exit 1
    fi
fi

if [ ! -w "$INSTALL_DIR" ]; then
    printf 'Error: no write permission for %s.\n' "$INSTALL_DIR" >&2
    printf 'Try running with sudo: sudo ./install.sh --dir "%s"\n' "$INSTALL_DIR" >&2
    exit 1
fi

install -m 755 "$SOURCE_SCRIPT" "$TARGET_PATH"
printf 'Installed fahhh -> %s\n' "$TARGET_PATH"

case ":${PATH:-}:" in
    *":${INSTALL_DIR%/}:"*)
        ;;
    *)
        printf '\nNote: %s is not currently in your PATH.\n' "$INSTALL_DIR"
        shell_name=$(basename -- "${SHELL:-sh}")
        case "$shell_name" in
            zsh)
                printf 'Add it to ~/.zshrc:\n  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
                ;;
            bash)
                if [ "$OS" = "Darwin" ]; then
                    printf 'Add it to ~/.bash_profile:\n  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
                else
                    printf 'Add it to ~/.bashrc:\n  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
                fi
                ;;
            fish)
                printf 'Run:\n  fish_add_path "%s"\n' "$INSTALL_DIR"
                ;;
            *)
                printf 'Add this to your shell profile:\n  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
                ;;
        esac
        ;;
esac

printf '\n'
if feh_path=$(command -v feh 2>/dev/null); then
    printf 'Found feh at %s\n' "$feh_path"
    printf 'All set! Try running: fahhh\n'
else
    printf 'Warning: "feh" is not installed yet.\n'
    if [ "$OS" = "Darwin" ]; then
        printf 'Install it on macOS with Homebrew (feh also requires XQuartz):\n'
        printf '  brew install --cask xquartz\n'
        printf '  brew install feh\n'
    elif command -v apt-get >/dev/null 2>&1; then
        printf 'Install it with:\n  sudo apt update && sudo apt install feh\n'
    elif command -v dnf >/dev/null 2>&1; then
        printf 'Install it with:\n  sudo dnf install feh\n'
    elif command -v pacman >/dev/null 2>&1; then
        printf 'Install it with:\n  sudo pacman -S feh\n'
    elif command -v zypper >/dev/null 2>&1; then
        printf 'Install it with:\n  sudo zypper install feh\n'
    elif command -v apk >/dev/null 2>&1; then
        printf 'Install it with:\n  sudo apk add feh\n'
    elif command -v xbps-install >/dev/null 2>&1; then
        printf 'Install it with:\n  sudo xbps-install -S feh\n'
    else
        printf 'Install feh using your system package manager, then run: fahhh\n'
    fi
fi
