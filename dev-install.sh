#!/bin/sh
# Build liblumina and install it.
#
# Usage: ./dev-install.sh [install prefix]
#
# Start the script from any directory. The script uses the CMakeLists.txt file
# that is in the same directory as the script. The source files are in src/.
#
# The default install prefix is $HOME/lumina-dev. This is the directory where the
# dev-install.sh scripts of the Lumina programs look for the library.
# The script uses sudo (or doas) for the install step only when you cannot write to the prefix.
#
# Environment variables:
#   LUMINA_DEV  Install prefix, when no prefix is given on the command line. Default: $HOME/lumina-dev
#   BUILD_DIR   Build directory. Default: $HOME/build/liblumina-install

set -e

# If the script was started with sudo, start it again as the initial user.
# The build must not run as root, and the default prefix is in the home directory of the user.
if [ "$(id -u)" -eq 0 ] && [ -n "$SUDO_USER" ] && [ "$SUDO_USER" != "root" ]; then
    echo "Do not start this script with sudo. The script continues as user $SUDO_USER."
    exec sudo -H -u "$SUDO_USER" "$0" "$@"
fi

source_dir=$(cd "$(dirname "$0")" && pwd)
install_prefix=${1:-${LUMINA_DEV:-$HOME/lumina-dev}}
build_dir=${BUILD_DIR:-$HOME/build/liblumina-install}

if [ ! -f "$source_dir/CMakeLists.txt" ] || [ ! -d "$source_dir/src" ]; then
    echo "CMakeLists.txt or the src directory was not found in $source_dir." >&2
    exit 1
fi

# Build the library.
cmake -S "$source_dir" -B "$build_dir" \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX="$install_prefix"
cmake --build "$build_dir" -j

# Use sudo (or doas) only when the current user cannot write to the install prefix.
run_as_owner=""
if ! mkdir -p "$install_prefix" 2>/dev/null || [ ! -w "$install_prefix" ]; then
    if command -v sudo >/dev/null 2>&1; then
        run_as_owner="sudo"
    else
        run_as_owner="doas"
    fi
fi

$run_as_owner cmake --install "$build_dir"

echo
echo "liblumina is installed in $install_prefix."
echo "The list of installed files is in $build_dir/install_manifest.txt."
echo "The library is static. Build the Lumina programs again to get the new library into them."
