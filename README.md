# CanvasPDF

A native desktop PDF viewer built with Qt 6 and MuPDF.

## Download a Release

Download the latest Linux AppImage from the
[CanvasPDF releases page](https://github.com/haider-9/pdf-optimised/releases).
Make it executable and launch it:

```bash
chmod +x ~/Downloads/CanvasPDF-linux-x86_64.AppImage
~/Downloads/CanvasPDF-linux-x86_64.AppImage
```

No build tools are needed to run the AppImage.

## Build on Linux

On Arch Linux, install the build dependencies:

```bash
sudo pacman -S --needed base-devel cmake ninja pkgconf qt6-base libmupdf
```

From the project directory, configure and build CanvasPDF:

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

Run the built application with:

```bash
./build/CanvasPDF
```

## Add to the Application Menu

Install CanvasPDF in a stable location so it can be found from the desktop
launcher. Use the command for the version you want:

```bash
# Downloaded AppImage
install -Dm755 ~/Downloads/CanvasPDF-linux-x86_64.AppImage \
  "$HOME/.local/bin/CanvasPDF"

# Or, built from source
install -Dm755 build/CanvasPDF "$HOME/.local/bin/CanvasPDF"
```

Install the icon and desktop launcher from the project directory:

```bash
install -Dm644 packaging/canvaspdf.png \
  "$HOME/.local/share/icons/hicolor/256x256/apps/canvaspdf.png"
mkdir -p "$HOME/.local/share/applications"
sed "s|^Exec=CanvasPDF %f|Exec=\"$HOME/.local/bin/CanvasPDF\" %f|" \
  packaging/CanvasPDF.desktop \
  > "$HOME/.local/share/applications/canvaspdf.desktop"
```

CanvasPDF should now appear in your application menu and be searchable by
name. It is also registered as a PDF viewer. If it does not appear right
away, log out and back in so your desktop refreshes its application list.
## Windows updates

Extract the Windows release into a writable folder and run CanvasPDF.exe.
Starting with 0.2.2, click **Update** on the toolbar to check for a newer
stable GitHub release. CanvasPDF downloads and verifies the package, then
asks before closing and restarting. Finish any work first. Pins and drawings
do not survive a restart. The updater uses Windows PowerShell.

## Page counters

Use **Counters** on the toolbar to show or hide the right panel. Each row
shows the current page's pin count and the counter name. Select a row to
switch counters. The All pages and This page controls scope pin navigation.

Drag counter rows up or down to save a custom order. The dropdown and keys
1–9 follow that order. The bottom list shows every pin on the current page
in placement order, with its number, class name and color. Click a label to
select its class and zoom to the pin.
