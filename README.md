<img src="Icon.png" width="104" alt="FernoEye DX arcade lens">

# FernoEye DX
**FernoArcade · Build 05 · 0.5.0 preview**

Use a PlayStation Eye as a webcam on Apple silicon. FernoEye reads RGB video over USB and feeds the existing OBS Virtual Camera extension through Core Media I/O. OBS Studio can stay closed. The camera still appears as **OBS Virtual Camera**.

## Thanks to CeeJayDK

[CeeJayDK’s PS3 Eye for Windows](https://github.com/CeeJayDK/PS3Eye-for-Windows) inspired us to plug a PlayStation Eye into an M1 Mac and see if we could use it in FaceTime. It worked! We built FernoEye DX independently on [inspirit’s PS3EYEDriver](https://github.com/inspirit/PS3EYEDriver). If you’re on Windows, check out CeeJayDK’s project.

## Build locally
Install Apple Command Line Tools, Homebrew, Python 3 and libusb. Run these commands in Terminal.

```sh
git clone https://github.com/FernoArcade/FernoEye-DX.git
cd FernoEye-DX
brew install libusb
./build.sh
```

The script bundles libusb dynamically and ad-hoc signs the app. No developer account is needed for this local build. This is an experimental source release. Build the app locally from source. This preview does not include a notarized download.

## First run
1. Install [OBS Studio](https://obsproject.com/download) and keep it installed. Start Virtual Camera once and [approve its camera extension](https://obsproject.com/kb/virtual-camera-troubleshooting). On recent macOS versions, check System Settings → General → Login Items & Extensions → Camera Extensions.
2. Stop the OBS virtual output and quit OBS Studio. Close other PS3 Eye capture apps, plug in the Eye and open `build/FernoEye DX.app` in Finder.
3. In FaceTime choose Video → OBS Virtual Camera. Select the microphone separately. The app handles video only.
4. Keep FernoEye open while using the camera. Quit with ⌘Q to release it. Opening the app starts sharing to the local camera extension immediately. The app does not record images or make network requests.

## Picture controls
Start at 640 × 480 / 60 fps. Turn off automatic exposure and gain to unlock both sliders. Reset picture restores the defaults. Other capture modes include 30 and 75 fps at 640 × 480 and 100, 150 and 187 fps at 320 × 240. Capture rate does not establish the frame rate another app displays.

## Testing and limitations
Build 04 was confirmed visually in FaceTime with OBS Studio closed on an M1 Mac, macOS 27.3.1 and OBS 33.0.3. Build 05 reported direct output at 640 × 480 and 60 fps on the same Mac. FaceTime image quality was verified on Build 04 only. The bridge depends on the OBS device identifier and second stream. Future OBS versions may change them. On timeout, reconnect the camera and relaunch. Intel Macs, other conferencing apps, hot unplug recovery and long sessions need testing.

For an optional USB-only diagnostic, close camera apps and run
```sh
"build/FernoEye DX.app/Contents/MacOS/FernoEyeDX" --probe
```
This activates the camera and tests six modes without saving images. Share only frame statistics, Mac model, macOS and OBS versions, and reproduction steps. Omit camera images and personal information.

## Contributing
[Open an issue](https://github.com/FernoArcade/FernoEye-DX/issues) with your hardware and test results. Reports about other Mac models, OBS versions and video apps are especially useful. For a code change, open a focused pull request with a short description of the problem and the checks you ran. Distinguish USB capture tests from a live preview in a receiving app.

## Credits and licensing
Based on [inspirit/PS3EYEDriver](https://github.com/inspirit/PS3EYEDriver/tree/fe03494e648d0bf2aaa77869e5b50965e2e23620) and the Linux OV534 driver. See DRIVER-NOTICES.txt. Local changes add a timed frame read and revise USB transfer shutdown. [OBS virtual camera implementation](https://github.com/obsproject/obs-studio/tree/master/plugins/mac-virtualcam) informed the bridge. OBS is installed separately. No affiliation with Sony or OBS.

FernoEye DX is licensed under the [GNU General Public License, version 2 only](LICENSE) (SPDX identifier `GPL-2.0-only`). Copyright © 2026 FernoArcade for the original contributions. Upstream components retain their own notices and terms. See [driver credits and notices](DRIVER-NOTICES.txt). The build links [libusb](https://github.com/libusb/libusb) dynamically under its own LGPL terms.
