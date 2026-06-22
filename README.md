# PwdGen: Native macOS Desktop Password Generator

PwdGen is a beautiful, deeply-integrated native macOS desktop widget designed to instantly generate strong passwords and memorable multi-word passphrases. It lives silently on your desktop, perfectly matching the modern macOS aesthetic, without behaving like an intrusive application window.

## History & Architecture

This project was built from scratch through an iterative pair-programming journey:

1. **The Web Prototype:** It began as an elegant HTML/CSS/JavaScript web interface featuring dynamic glassmorphism styling, a clean flexbox layout, and native-feeling interactions.
2. **The Native Pivot:** Because standard browser windows don't act like native desktop widgets, the application was completely pivoted into a **100% native macOS AppKit** executable. 
3. **The Hybrid Solution:** Using Apple's `WKWebView` framework and `xcodegen`, the beautiful web UI was embedded inside a deeply customized, completely borderless, transparent `NSPanel`. 
4. **Desktop Integration:** Through specific Apple API calls, the window was banished from the standard application hierarchy and explicitly pinned to the `CGWindowLevelForKey(.desktopIconWindow)`. This means it rests perfectly *behind* your standard applications, just like Apple's official widgets, completely ignoring Mission Control and App Switchers.

## Features

- **Characters & Passphrases:** Generate highly secure random character strings (up to 64 chars) or memorable passphrases composed of real dictionary words across multiple languages.
- **One-Click Copy:** Click on any generated password to instantly copy it to your clipboard.
- **Auto-Refresh:** The widget silently regenerates passwords in the background on an automatic timer.
- **Menu Bar Control:** A convenient `lock.shield` icon lives in your macOS Menu Bar, allowing you to instantly Show/Hide the widget or Force Refresh it.
- **Draggable Positioning:** From the Menu Bar, select **"Unlock Position to Move"**. The application intercepts low-level mouse events, allowing you to seamlessly click and drag the widget anywhere on your screen before locking it perfectly into place.
- **Snap to Corner:** Instantly snap the widget back to your primary desktop corner.

## Installation & Build

The project is built via the command line using `xcodegen` and native Swift tools. 

To build from source and install directly to your `~/Applications` folder:

```bash
# 1. Run the build script
./build.sh

# 2. Run the installation script
./install.sh
```

The installation script automatically generates a background LaunchAgent to ensure the widget seamlessly boots up with your Mac, just like a first-class citizen of the OS!
