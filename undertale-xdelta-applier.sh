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

function yes_or_no {
    while true; do
        read -p "$* [y/n]: " yn
        case $yn in
        [Yy]*) return 0 ;;
        [Nn]*) return 1 ;;
        esac
    done
}

hascommand git || panic "You need to install git"
hascommand xdelta3 || panic "You need to install xdelta3"

[ $# -eq 0 ] && panic 'Usage: ./undertale-xdelta-applier.sh <path-to-undertale-windows-1.08.win>'
[ -f $1 ] || panic "Provided Undertale data.win path does not exist: $1"

if [ -d UndertaleVersionSwitcher ]; then
    echo 'Already downloaded UndertaleVersionSwitcher, nice'
else
    echo 'Cloning UndertaleVersionSwitcher repo, this may take a while...'
    git clone 'https://github.com/Jacky720/UndertaleVersionSwitcher'
fi

if [ -d UndertaleVersions ]; then
    echo 'Already downloaded UndertaleVersions, nice'
else
    echo 'Cloning UndertaleVersions repo...'
    git clone 'https://github.com/BioTomateDE/UndertaleVersions'
fi

echo 'Creating data files...'
[ -d $OUT_DIR ] || mkdir $OUT_DIR
while read line; do
    # [[ $line =~ "DOES-NOT-EXIST" ]] && continue
    orig_path=$(echo $line | cut -d ' ' -f 1)
    dest_path=$(echo $line | cut -d ' ' -f 2)
    echo "Creating $dest_path..."
    xdelta3 -f -ds $1 "./UndertaleVersionSwitcher/Convert To Anything Else/$orig_path" "$OUT_DIR/$dest_path"
done <UndertaleVersions/correspondence.txt

cp "$1" "$OUT_DIR/undertale-windows-1.08.win"

echo 'Validating generated data files...'
cd "$OUT_DIR"
if hascommand b3sum; then
    b3sum -c ../UndertaleVersions/checksums/b3sums.txt
elif hascommand sha256sum; then
    sha256sum -c ../UndertaleVersions/checksums/sha256sums.txt
elif hascommand sha1sum; then
    sha1sum -c ../UndertaleVersions/checksums/sha1sums.txt
elif hascommand md5sum; then
    md5sum -c ../UndertaleVersions/checksums/md5sums.txt
else
    echo "Warning: Could not validate data files because you don't have any checksum tool installed" >&2
fi

echo "Done! The generated data files are located in $OUT_DIR."

echo 'Do you want to remove the UndertaleVersionSwitcher and UndertaleVersions directories?'
if yes_or_no; then
    rm -rf ../UndertaleVersions
    rm -rf ../UndertaleVersionSwitcher
fi
