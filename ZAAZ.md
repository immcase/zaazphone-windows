# ZaazPhone for Windows

ZaazTech's modified version of [linphone-desktop](https://github.com/BelledonneCommunications/linphone-desktop)
6.2.6 (© Belledonne Communications), modified since 2026-12-30. Licence: GPLv3 (LICENSE.txt), unchanged.

- `git log 6.2.6..zaaz/main` lists every change. Upstream is the `upstream` remote: merge its release tags, not `master`.
- The product name and the executable name are set once, in `CMakeLists.txt` (`LINPHONEAPP_APPLICATION_NAME`,
  `LINPHONEAPP_EXECUTABLE_NAME`). The executable name is also the settings folder (`%LOCALAPPDATA%\zaazphone`).
  Vendor, app id and the credit line are in `Linphone/application_info.cmake`.
- Features are switched in `Linphone/data/config/linphonerc-factory`. Chat is on, meetings are off.
- Belledonne's addresses are emptied in `Linphone/tool/Constants.hpp`. With no file server, chat sends text only.
- The notification CLSID in `NotificationActivator.hpp` is ours: never put Linphone's back.
- The source is published at <https://github.com/immcase/zaazphone-windows> (`APPLICATION_SOURCE_URL`). Push there before every release, and tag it.
  The Linphone SDK is AGPLv3 and its source must be offered too.
- The upstream installer templates (`cmake/install/windows`) take over `sip:`, `sips:`, `tel:` and `callto:`
  for the whole PC. Decide on that before making an installer, ZaazSIP is on the same PCs.

## Build

Everything is expected in `C:\dev\tools\zps`. Nothing needs admin rights. Both scripts use 4 jobs at below-normal priority.

- Visual Studio 2022 with C++ (its own CMake and Ninja are used).
- `Qt`: Qt 6.10.3 `win64_msvc2022_64` with `qtnetworkauth` and `qtshadertools`, installed with `aqtinstall`.
- `sdk`: Belledonne's prebuilt SDK, unzipped. Take the one whose hash is the `external/linphone-sdk` commit:
  <https://download.linphone.org/releases/windows/sdk/linphone-sdk-win64-5.5.50-pre.12+f3ffe2a149.zip>.
- `src`: the source of that same SDK commit (only `liblinphone`), `doxygen`: Doxygen 1.13.2,
  `venv`: Python with `pystache` and `six`.

1. Once per SDK version, `cmake\zaaz\build-wrapper.cmd`: the prebuilt SDK has the C# wrapper but not the C++ one the app
   needs. This generates it from the SDK and adds it there.
2. `zaaz-build.cmd`: builds the app and puts the SDK and Qt files next to it, in `C:\dev\tools\zps\b\OUTPUT\bin`.
