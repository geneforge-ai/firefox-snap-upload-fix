# Firefox Snap Upload Fix

A diagnostic toolkit and workaround for the **Firefox Snap file upload issue** on Ubuntu-based systems (including NVIDIA DGX Spark).

## The Problem

When Firefox is installed via **Snap** (the default on Ubuntu 22.04+), it runs inside a strict sandbox. This sandbox often **blocks file uploads** on websites with HTML `<input type="file">` elements — especially when the file is outside `~/Downloads`, `~/Desktop`, or `~/Documents`.

### Symptoms
- Clicking "Choose file" / "Upload" on a website does nothing
- The upload button appears dead (no file picker, or picker closes immediately)
- Browser console shows no obvious network error
- The same upload works fine in Chrome/Chromium

### Root Cause

Firefox Snap uses the `xdg-desktop-portal` to access files outside its sandbox. On some Ubuntu configurations (especially headless/server setups like DGX Spark), the portal integration is incomplete, causing the file picker to silently fail when accessing files in arbitrary directories.

## Quick Fix

### Option 1: Move file to Downloads (fastest)
```bash
cp /path/to/your/file.pdf ~/Downloads/
```
Then select it from `~/Downloads` in the browser.

### Option 2: Grant Firefox Snap additional permissions
```bash
# Allow access to removable media (USB, external drives)
sudo snap connect firefox:removable-media

# Allow access to home directory (already default, but verify)
sudo snap connect firefox:home
```

### Option 3: Use the diagnostic script
```bash
chmod +x firefox-snap-check.sh
./firefox-snap-check.sh
```

### Option 4: Switch to non-Snap Firefox (permanent fix)
```bash
# Remove Snap version
sudo snap remove firefox

# Install .deb version from Mozilla PPA
sudo add-apt-repository ppa:mozillateam/ppa
sudo apt update
sudo apt install firefox
```

## Repository Contents

| File | Description |
|------|-------------|
| `README.md` | This file |
| `firefox-snap-check.sh` | Diagnostic script — detects Snap confinement and suggests fixes |
| `fix-firefox-snap-upload.sh` | Automated fix — attempts to resolve common permission issues |

## Tested On

- Ubuntu 24.04 (DGX OS 7.x)
- Firefox 149.x (Snap)
- NVIDIA DGX Spark

### DGX Spark Specifics
This toolkit was developed and battle-tested on the **NVIDIA DGX Spark** (Grace Blackwell architecture). The Snap confinement issues are particularly prevalent on headless/server-oriented Ubuntu installations like DGX OS, where `xdg-desktop-portal` integration may be incomplete out-of-the-box.

If you are running DGX OS 7.x and experiencing silent upload failures in Firefox, start with **Option 3** (the diagnostic script) — it will detect the exact portal/permission state of your system.

## License

MIT — feel free to use, modify, and share.
