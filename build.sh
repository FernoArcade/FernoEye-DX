#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
usb="$(brew --prefix libusb)"
app="build/FernoEye DX.app"
res="$app/Contents/Resources"
fw="$app/Contents/Frameworks"
exe="$app/Contents/MacOS/FernoEyeDX"
mkdir -p "$res" "$fw" "$app/Contents/MacOS" build/Icon.iconset
clang -fobjc-arc -framework Cocoa icon.m -o build/icon
build/icon build/icon.png
for n in 16 32 128 256 512; do
  for scale in 1 2; do
    suffix=""
    if [[ $scale == 2 ]]; then suffix="@2x"; fi
    s=$((n*scale))
    sips -z "$s" "$s" build/icon.png --out "build/Icon.iconset/icon_${n}x${n}${suffix}.png" >/dev/null
  done
done
python3 icns.py
cp build/Icon.icns "$res/Icon.icns"
cp Info.plist "$app/Contents/"
cp LICENSE DRIVER-NOTICES.txt README.md "$res/"
cp "$usb/COPYING" "$res/libusb-LICENSE.txt"
cp "$usb/AUTHORS" "$res/libusb-AUTHORS.txt"
lib=libusb-1.0.0.dylib
cp -f "$usb/lib/$lib" "$fw/$lib"
chmod u+w "$fw/$lib"
install_name_tool -id "@executable_path/../Frameworks/$lib" "$fw/$lib"
codesign --force --sign - "$fw/$lib"
clang++ -std=c++17 -O2 -fobjc-arc -I"$usb/include/libusb-1.0" main.mm ps3eye.cpp "$fw/$lib" -framework Cocoa -framework CoreMediaIO -framework CoreMedia -framework CoreVideo -o "$exe"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
