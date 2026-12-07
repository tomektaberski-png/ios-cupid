#!/usr/bin/env python3
import struct, sys

kernel = open(sys.argv[1], "rb").read()
ramdisk = open(sys.argv[2], "rb").read()
cmdline = sys.argv[3].encode("ascii")
out_path = sys.argv[4]

def pad4k(b):
    return b + b"\x00" * ((4096 - len(b) % 4096) % 4096)

# Android boot_img_hdr_v4 (1584 bajty: 1580B v3 + 4B signature_size)
os_version = (14 << 14) | (6 << 7) | 0  # 14.0.0 + 2026-06
hdr = struct.pack(
    "<8s9I1536sI",
    b"ANDROID!",
    len(kernel),
    len(ramdisk),
    os_version,
    1584,       # header_size
    0, 0, 0, 0, # reserved
    4,          # header_version = 4
    cmdline[:1536].ljust(1536, b"\x00"),
    0           # signature_size
)

open(out_path, "wb").write(pad4k(hdr) + pad4k(kernel) + pad4k(ramdisk))
print(f"Zbudowano {out_path} ({len(pad4k(hdr) + pad4k(kernel) + pad4k(ramdisk))} bajtów)")
