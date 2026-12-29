[README.md](https://github.com/user-attachments/files/36978389/README.md)
# Unstick Screenshot

A one-click macOS app that clears the screen dimming that sometimes gets stuck after a screenshot (**Cmd+Shift+4** or **Cmd+Shift+5**).

![Stick icon](stick-icon.png)

Repository: [github.com/RickKotlarz/Unstick-video](https://github.com/RickKotlarz/Unstick-video)

## What it does

macOS draws the screenshot overlay with a helper process called `screencaptureui`. When that process hangs, the dim overlay stays on screen until you sleep the Mac. This app runs `killall screencaptureui`, which clears the overlay right away. macOS restarts the helper on its own the next time you take a screenshot.

## Requirements

- macOS (Apple silicon or Intel)
- Terminal

Everything else is built into macOS. No admin rights are needed.

## Quick install

Paste this into Terminal:

```zsh
curl -fsSL https://raw.githubusercontent.com/RickKotlarz/Unstick-video/main/install.sh | zsh
```

The installer builds the app on your Mac, adds the stick icon, and opens Finder so you can drag the app to your Dock. Because the app is built locally, Gatekeeper doesn't block it. You can [read the script](install.sh) before you run it.

Or clone the repo and run the installer from there:

```zsh
git clone https://github.com/RickKotlarz/Unstick-video.git
cd Unstick-video
zsh install.sh
```

To remove the app, run `zsh uninstall.sh`.

## What's in this repo

```
Unstick-video/
├── README.md
├── LICENSE
├── install.sh
├── uninstall.sh
├── stick-icon.png
├── .gitignore
├── .gitattributes
└── src/
    └── UnstickScreenshot.applescript
```

| File | Purpose |
| --- | --- |
| `src/UnstickScreenshot.applescript` | The app's source code |
| `install.sh` | Compiles the source into an app in `~/Applications` and adds the icon |
| `uninstall.sh` | Removes the app |
| `stick-icon.png` | The app icon |
| `LICENSE` | MIT license |
| `.gitignore` | Keeps macOS clutter and built apps out of the repo |
| `.gitattributes` | Keeps Unix line endings on the scripts so they run on macOS |

## Manual install

If you'd rather run each step yourself, follow the steps below. They do the same thing as `install.sh`.

### Step 1: Clone the repo

```zsh
git clone https://github.com/RickKotlarz/Unstick-video.git
cd Unstick-video
```

If you downloaded the files instead, `cd` into the folder that contains `stick-icon.png`.

### Step 2: Build the app

This creates **Unstick Screenshot.app** in your Applications folder. It runs silently in the background, without opening a Terminal window, and shows a notification when it finishes.

```zsh
osacompile -o ~/Applications/"Unstick Screenshot.app" src/UnstickScreenshot.applescript
```

If `~/Applications` doesn't exist yet, create it first with `mkdir -p ~/Applications`.

Build the app on your own Mac rather than copying someone else's. A downloaded app gets flagged by Gatekeeper, but one you build locally runs on the first try.

### Step 3: Add the stick icon

Run these from the repo folder:

```zsh
APP=~/Applications/"Unstick Screenshot.app"
sips -s format icns stick-icon.png --out "$APP/Contents/Resources/applet.icns"
codesign --force --deep --sign - "$APP"
touch "$APP"
```

Here's what each line does:

- `sips` converts the PNG into the icon format macOS apps use and replaces the app's default icon.
- `codesign` re-signs the app locally. Changing a file inside the app breaks its signature, and on Apple silicon an unsigned app may refuse to open.
- `touch` tells Finder the app changed, so it shows the new icon.

If Finder still shows the old icon, run `killall Finder`.

### Step 4: Add it to the Dock

```zsh
open -R ~/Applications/"Unstick Screenshot.app"
```

That opens Finder with the app selected. Drag it to the Dock. Keeping it in the Dock means you can reach it even when the dim overlay covers your Desktop.

### Step 5: Test it

Double-click **Unstick Screenshot** in the Dock. You should see a notification that says "Screenshot overlay reset," or "Nothing was stuck" if the screen wasn't dimmed.

The first time it runs, macOS may ask whether to allow notifications. Allow them if you want the confirmation. The fix works either way.

## Optional: keyboard shortcut

To clear the overlay without the mouse:

1. Open the **Shortcuts** app and create a new shortcut named **Unstick Screenshot**.
2. Add a **Run Shell Script** action with this text: `killall screencaptureui`
3. Open the shortcut's details (the **i** button), choose **Add Keyboard Shortcut**, and press the key combination you want.

## Prevent it from happening

The app clears the overlay, but these settings stop it from getting stuck in the first place.

1. **Save screenshots to a local folder.** The most common cause is a save location that's in iCloud Drive, a network share, or a cloud sync folder, where macOS can't finish tagging the file.
   ```zsh
   mkdir -p ~/Pictures/Screenshots
   defaults write com.apple.screencapture location ~/Pictures/Screenshots
   killall SystemUIServer
   ```
2. **Turn off the floating thumbnail.** Press Cmd+Shift+5, click **Options**, and uncheck **Show Floating Thumbnail**.
3. **Keep DisplayLink Manager updated** if you use a DisplayLink dock. Older versions conflict with the screenshot overlay.
4. **Keep macOS updated.**

## Uninstall

From the repo folder:

```zsh
zsh uninstall.sh
```

Or remove it by hand with `rm -rf ~/Applications/"Unstick Screenshot.app"`. Then right-click its Dock icon and choose **Options > Remove from Dock**.
