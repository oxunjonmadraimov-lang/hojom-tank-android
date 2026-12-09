# Höjom Tank

A small offline Android tank battle game prototype.

## Controls
- Use the four directional controls on the lower-left side to move.
- Hold **OTISH** on the lower-right side to fire.
- Defeat all enemy tanks to advance through five stages.
- You have three lives.

## Build APK
Every push to `main` starts the GitHub Actions workflow **Build Android APK**. When it succeeds, open the workflow run and download the **Hojom-Tank-debug** artifact. It contains `app-debug.apk`.

This is a debug APK for testing, not a Play Store release.

## Windows edition

The Windows build is a fullscreen offline tank battle. It scales the 1000×700 game canvas to the current monitor while preserving the game's proportions, so it fits common 24-inch and 27-inch displays at their native resolutions. Press **F11** to toggle fullscreen. The Windows executable is built by the **Build Höjom Tank for Windows** GitHub Actions workflow and includes a custom tank icon.

Controls: **WASD / arrow keys** to move, **mouse** to aim, **left mouse button / SPACE** to fire, **ESC** for the menu.
