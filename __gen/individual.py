#!/usr/bin/env python

# Script made by BioTomateDE @ 2026-07-06
# Licensed under GPL-3.0-only

import os

def read(path: str) -> str:
    with open(path, "r") as file:
        return file.read().strip()


def validate_hash_charset(digest: str):
    CHARSET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_"
    for ch in digest:
        if ch not in CHARSET:
            raise Exception(f"Bad character {ch!r} in hash digest {digest!r}")


def extract(algorithm, is_cksum=False):
    map = extract_any(os.path.join("checksums", algorithm + "sums.txt"), is_cksum)
    for digest in map.values():
        validate_hash_charset(digest)
    return map


def extract_any(path, is_cksum=False):
    hashmap = {}
    content = read(path)
    for line in content.splitlines():
        line = line.strip()
        if not line:
            continue
        parts = line.split()
        if is_cksum:
            hash, _filesize, filename = parts
        else:
            hash, filename = parts
        hashmap[filename] = hash
    return hashmap


def main():
    b2sums = extract("b2")
    b3sums = extract("b3")
    cksums = extract("ck", True)
    crc32sums = extract("crc32")
    md5sums = extract("md5")
    sha1sums = extract("sha1")
    sha224sums = extract("sha224")
    sha256sums = extract("sha256")
    sha384sums = extract("sha384")
    sha512sums = extract("sha512")
    xxh3sums = extract("xxh3")
    xxh32sums = extract("xxh32")
    xxh64sums = extract("xxh64")
    xxh128sums = extract("xxh128")

    orignames = extract_any("correspondence.txt")
    data_files = set(b3sums.keys())

    os.makedirs("individual", exist_ok=True)
    for filename in data_files:
        assert filename.endswith(".win")
        name = filename[:-4]
        path = os.path.join("individual", name + ".txt")

        _game, platform, version, *extra = name.split("-")
        platform = platform.capitalize().replace("station", "Station")

        extraa = []
        for ex in extra:
            tra = None
            match ex:
                case "psvita":
                    tra = "PlayStation Vita"
                case "newrunner":
                    tra = "Uses new 1.08 runner"
                case "drmfree":
                    tra = "DRM-free (not on Steam)"
            if tra:
                extraa.append(tra)

        ekstra = ""
        if extraa:
            ekstra = "\nExtra Info: " + ", ".join(extraa)

        text = f"""
[General]
Name: {filename}
UndertaleVersionSwitcher Path: {orignames[filename]}
Platform: {platform.capitalize()}
Undertale Version: {version}{ekstra}
CRC32 Hash: {crc32sums[filename]}
MD5 Hash: {md5sums[filename]}
SHA-1 Hash: {sha1sums[filename]}
SHA-256 Hash: {sha256sums[filename]}
BLAKE3 Hash: {b3sums[filename]}

[Checksums]
BLAKE2: {b2sums[filename]}
BLAKE3: {b3sums[filename]}
CRC32 (zlib/PKZIP): {crc32sums[filename]}
CRC32 (POSIX): {cksums[filename]}
MD5: {md5sums[filename]}
SHA-1: {sha1sums[filename]}
SHA-224: {sha224sums[filename]}
SHA-256: {sha256sums[filename]}
SHA-384: {sha384sums[filename]}
SHA-512: {sha512sums[filename]}
xxHash3: {xxh3sums[filename]}
xxHash32: {xxh32sums[filename]}
xxHash64: {xxh64sums[filename]}
xxHash128: {xxh128sums[filename]}
""".lstrip("\n")

        with open(path, "w") as file:
            file.write(text)


if __name__ == "__main__":
    main()

