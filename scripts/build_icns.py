#!/usr/bin/env python3
"""Pack the coffee-cup PNGs into a valid macOS .icns (Apple icon container).

Container layout: magic "icns" + total file size (uint32 BE) followed by one or
more entries of [type(4 ASCII bytes) + entry size (uint32 BE, includes the 8-byte
header) + data]. Every type code is exactly four bytes so the container parses.
"""
import struct
import os

OUT_DIR = os.path.join(os.path.dirname(__file__), "..", ".build", "icon-assets")
ICNS_OUT = os.path.join(os.path.dirname(__file__), "..", ".build", "cafeine.icns")

# icns type code -> png file. Each code is exactly 4 bytes. Covers the menu bar,
# Dock, Finder and hi-dpi contexts; IconServices picks the best match.
TYPES = [
    ("ilp4", "icon16.png"),   # 16x16 ARGB
    ("isp4", "icon32.png"),   # 32x32 ARGB
    ("l640", "icon64.png"),   # 64x64
    ("ic08", "icon128.png"),  # 128x128
    ("il08", "icon128.png"),  # 128x128 ARGB
    ("ih16", "icon1024.png"), # 1024x1024 ARGB
    ("ic12", "icon1024.png"), # 1024x1024 (modern apps ship this for scaling)
]


def build():
    entries = []
    for type_code, png_name in TYPES:
        assert len(type_code) == 4, f"type code {type_code!r} must be 4 bytes"
        with open(os.path.join(OUT_DIR, png_name), "rb") as f:
            data = f.read()
        entries.append(bytes(type_code, "ascii") + struct.pack(">I", 8 + len(data)) + data)

    body = b"".join(entries)
    header = b"icns" + struct.pack(">I", 8 + len(body))
    with open(ICNS_OUT, "wb") as f:
        f.write(header + body)
    return ICNS_OUT, len(header) + len(body)


def validate(path):
    """Re-parse the container and confirm every entry is well-formed."""
    b = open(path, "rb").read()
    assert b[:4] == b"icns", "bad magic"
    off = 8
    n = 0
    while off + 8 <= len(b):
        t = b[off:off + 4]
        fsize = struct.unpack(">I", b[off + 4:off + 8])[0]
        assert len(t) == 4, "type must be 4 bytes"
        if fsize < 8 or off + fsize > len(b):
            raise ValueError(f"entry #{n} corrupt: type={t!r} fsize={fsize}")
        data = b[off + 8:off + fsize]
        assert data[:8] == b"\x89PNG\r\n\x1a\n", f"entry #{n} not PNG"
        off += fsize
        n += 1
    assert off == len(b), f"trailing bytes: parsed {off} of {len(b)}"
    return n


def main():
    path, size = build()
    count = validate(path)
    print(f"wrote {path} ({size} bytes, {count} entries, valid)")


if __name__ == "__main__":
    main()
