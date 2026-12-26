#!/usr/bin/env python3
"""Independent PNG check for og-image output, using only the Python standard library.

Usage: check_png.py FILE...

For each file, verifies the PNG signature, every chunk CRC, that IHDR says
1200x630 8-bit RGB or RGBA, that IDAT inflates to exactly the bytes the
header implies, and that the file ends with IEND. Exits 1 on the first
failure.
"""
import struct
import sys
import zlib


def check(path):
    data = open(path, "rb").read()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        return "bad signature"
    pos = 8
    chunks = []
    while pos < len(data):
        if pos + 12 > len(data):
            return "truncated chunk"
        (length,) = struct.unpack(">I", data[pos:pos + 4])
        if pos + 12 + length > len(data):
            return "truncated chunk"
        kind = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + length]
        (crc,) = struct.unpack(">I", data[pos + 8 + length:pos + 12 + length])
        if zlib.crc32(kind + body) != crc:
            return f"bad CRC in {kind!r}"
        chunks.append((kind, body))
        pos += 12 + length
    if not chunks or chunks[0][0] != b"IHDR":
        return "IHDR is not first"
    if chunks[-1][0] != b"IEND":
        return "IEND is not last"
    w, h, depth, color, comp, filt, interlace = struct.unpack(">IIBBBBB", chunks[0][1])
    if (w, h) != (1200, 630):
        return f"size is {w}x{h}, want 1200x630"
    if depth != 8 or color not in (2, 6) or comp or filt or interlace:
        return f"unexpected format depth={depth} color={color} interlace={interlace}"
    raw = zlib.decompress(b"".join(body for kind, body in chunks if kind == b"IDAT"))
    channels = 3 if color == 2 else 4
    want = h * (1 + w * channels)
    if len(raw) != want:
        return f"pixel data is {len(raw)} bytes, want {want}"
    if any(raw[y * (1 + w * channels)] > 4 for y in range(h)):
        return "bad row filter type"
    return None


def main():
    status = 0
    for path in sys.argv[1:]:
        err = check(path)
        if err:
            print(f"FAIL {path}: {err}")
            status = 1
        else:
            print(f"ok   {path}: valid 1200x630 PNG")
    sys.exit(status)


if __name__ == "__main__":
    main()
