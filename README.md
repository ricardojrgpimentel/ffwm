# FFWM

*Focus the Fucking Window, Mac.*

Move the pointer over a window and start typing. FFWM lives in the macOS menu bar and brings the window under the pointer to the front after about 160 ms by default. It works between apps and between windows of the same app.

**[Download FFWM 0.3.0 for Apple Silicon](https://github.com/ricardojrgpimentel/ffwm/releases/download/v0.3.0/FFWM-0.3.0-macOS-arm64.zip)** · macOS 13 or later

## Getting started

1. Unzip the download, move **FFWM.app** to **Applications**, and open it. This release uses an ad hoc signature and has not been notarized by Apple. [Apple’s guide to opening an app from an unidentified developer](https://support.apple.com/guide/mac-help/mh40616/mac)
2. Choose **FFWM → Accessibility…** in the menu bar and enable FFWM in System Settings. If the app is missing, click **+** and select it from Applications. A checkmark in the FFWM menu confirms access.
3. Leave two windows visible and move the pointer over the other window. FFWM keeps focus in place while you drag. With the pointer still, you can switch apps using ⌘Tab and keep typing.

Choose **FFWM → Focus Delay** to set the hover time to 50, 160, 300, 500, or 1000 ms. FFWM remembers your choice when you quit.

Use **Focus on Hover** to pause or resume. **About FFWM** shows the installed version and the developer’s website. [ricardopimen.tel](https://ricardopimen.tel)

If the Accessibility checkmark disappears after an update, remove the old FFWM entry in **System Settings → Privacy & Security → Accessibility**, then add and enable the updated app.

## Languages

FFWM follows your Mac’s preferred languages and uses English as its fallback. It also supports Portuguese, Spanish, French, German, Chinese (Simplified and Traditional), Japanese, and Korean.

To use a different language just for FFWM, open **System Settings → General → Language & Region → Applications**, add FFWM, choose a language, and relaunch the app.

## Build from source

With Apple’s Command Line Tools installed, run `make` to build `build/FFWM.app` for your Mac’s architecture. Run `make test` to check the hover delay, window changes, and cancellation of pending focus.

FFWM uses the macOS Accessibility API to locate windows. Apps must expose their windows through that API for FFWM to focus them. [Apple developer documentation](https://developer.apple.com/documentation/applicationservices/1462077-axuielementcopyelementatposition)
