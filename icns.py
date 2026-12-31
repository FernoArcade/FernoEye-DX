from pathlib import Path
import struct
def chunk(tag, data):
    return tag.encode()+struct.pack(">I",len(data)+8)+data
payload=b""
for n,normal,retina in [(16,"icp4","ic11"),(32,"icp5","ic12"),(128,"ic07","ic13"),(256,"ic08","ic14"),(512,"ic09","ic10")]:
    for code,suffix in [(normal,""),(retina,"@2x")]:
        payload+=chunk(code,Path(f"build/Icon.iconset/icon_{n}x{n}{suffix}.png").read_bytes())
Path("build/Icon.icns").write_bytes(chunk("icns",payload))
