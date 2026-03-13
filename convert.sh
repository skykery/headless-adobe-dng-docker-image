#!/bin/bash
set -e

DNG_EXE="C:\\Program Files\\Adobe\\Adobe DNG Converter\\Adobe DNG Converter.exe"

# Remove stale X locks that may be baked into the image from the build stage
rm -f /tmp/.X*-lock /tmp/.X11-unix/X* 2>/dev/null || true

# Set up XDG runtime dir (needed by Wine/dbus)
mkdir -p /tmp/xdg
chmod 700 /tmp/xdg
export XDG_RUNTIME_DIR=/tmp/xdg

# Start Xvfb on a known display
Xvfb :99 -screen 0 1024x768x24 -nolisten tcp &
XVFB_PID=$!

# Wait for Xvfb to be ready
sleep 2
export DISPLAY=:99

# Convert Unix path arguments to Windows paths for Wine.
# The DNG Converter is a Windows app and needs Windows-style paths.
ARGS=()
for arg in "$@"; do
    if [ -e "$arg" ] || [ -d "$arg" ]; then
        # Existing file/directory — convert to Windows path
        ARGS+=("$(wine winepath -w "$arg" 2>/dev/null)")
    elif [[ "$arg" == /* ]]; then
        # Absolute Unix path that doesn't exist yet (e.g. output dir) — convert anyway
        ARGS+=("$(wine winepath -w "$arg" 2>/dev/null)")
    else
        # Flag or other argument — pass through
        ARGS+=("$arg")
    fi
done

# Run Adobe DNG Converter
wine "$DNG_EXE" "${ARGS[@]}"

# Wait for all Wine processes to finish before exiting
wineserver -w

# Clean up Xvfb
kill "$XVFB_PID" 2>/dev/null || true
