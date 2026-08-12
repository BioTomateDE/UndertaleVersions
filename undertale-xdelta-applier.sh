#!/usr/bin/env bash
set -eu

# Script made by BioTomateDE @ 2026-07-29
# Licensed under GPL-3.0-only

OUT_DIR=datafiles

panic() {
    echo "Error: $1" >&2
    exit 1
}

hascommand() {
    command -v "$1" >/dev/null 2>&1
}

# Taken from https://stackoverflow.com/a/29436423
prompt() {
    while true; do
        read -p "$*[y/n]: " yn
        case $yn in
        [Yy]*) return 0 ;;
        [Nn]*) return 1 ;;
        esac
    done
}

validate() {
    cmd=${1}sum
    if ! hascommand $cmd; then
        exit 1
    fi
    echo "Validating generated data files using $cmd..."
    if $cmd -c "../$utver/checksums/${cmd}s.txt" | grep -v OK; then
        # exit codes are inverted because of grep -v
        echo -e "\033[31mChecksums did not match!\033[0m" >&2
    else
        echo "All checksums matched"
    fi
}

############ Actual logic here ############
hascommand git || panic "You need to install git"
hascommand xdelta3 || panic "You need to install xdelta3"

[ $# -eq 0 ] && panic 'Usage: ./undertale-xdelta-applier.sh <path-to-undertale-windows-1.08.win>'
[ -f $1 ] || panic "Provided Undertale data.win path does not exist: $1"

if [ -d UndertaleVersionSwitcher ]; then
    # Prevent re-cloning if the script was aborted or run again
    echo 'Using existing UndertaleVersionSwitcher repo'
else
    echo 'Cloning UndertaleVersionSwitcher repo, this may take a while'
    echo
    git clone 'https://github.com/Jacky720/UndertaleVersionSwitcher'
fi

utver=UndertaleVersions
if [ -f ./correspondence.txt ]; then
    # Don't clone the repo again we already are in the cloned repo.
    echo 'Using this directory as UndertaleVersions repo'
    utver=.
elif [ -d UndertaleVersions ]; then
    echo 'Using existing UndertaleVersions repo'
else
    # Also support using this script without the repo.
    echo 'Cloning UndertaleVersions repo'
    git clone 'https://github.com/BioTomateDE/UndertaleVersions'
fi

echo 'Creating data files...'
echo
[ -d $OUT_DIR ] || mkdir $OUT_DIR
while read line; do
    orig_path=$(echo $line | cut -d ' ' -f 1)
    dest_path=$(echo $line | cut -d ' ' -f 2)
    echo -e "\e[1A\e[KCreating $dest_path" # writes on same line
    xdelta3 -fds $1 "./UndertaleVersionSwitcher/Convert To Anything Else/$orig_path" "$OUT_DIR/$dest_path"
done <$utver/correspondence.txt

# Also copy the original Windows 1.08 file
cp "$1" "$OUT_DIR/undertale-windows-1.08.win"
chmod 644 "$OUT_DIR/undertale-windows-1.08.win"

cd "$OUT_DIR"
validate b3 || validate sha256 || validate sha1 || validate md5 ||
    echo "Warning: Could not validate data files because you don't have any checksum tool installed" >&2
cd ..

echo "Done! The generated data files are located in $OUT_DIR."

if [ utver == . ]; then
    echo 'Do you want to remove the UndertaleVersionSwitcher directory?'
    prompt && rm -rf UndertaleVersionSwitcher
else
    echo 'Do you want to remove the UndertaleVersionSwitcher and UndertaleVersions directories?'
    if prompt; then
        rm -rf UndertaleVersions
        rm -rf UndertaleVersionSwitcher
    fi
fi
