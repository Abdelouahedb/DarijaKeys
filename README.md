# DarijaKeys

Type Moroccan Darija directly in Windows apps using Latin letters and numbers. The keyboard runs offline and suggests Arabic spellings while you type.

**wach 3ndek lwa9t daba** → **واش عندك الوقت دابا**

## Install on Windows x64

1. Download **DarijaKeys-Windows-x64.zip** from [Releases](https://github.com/Abdelouahedb/DarijaKeys/releases/latest) and extract the whole folder.
2. Run **Install.cmd** and approve administrator access. This preview is unsigned and installs a native text service that loads inside supported apps.
3. Press **Win + Space** and choose **DarijaKeys** under Arabic (Morocco). Sign out and back in if the keyboard is missing.
4. Open Notepad and type the example above. Use Space to accept each word. Switch back with Win + Space.

For removal, exit the optional helper, run **DisableFocus.cmd**, switch keyboards, close apps using DarijaKeys and run **Remove.cmd**. Local learning data stays in the user profile. This build shares the previous Kanmli Darija registration and KanmliKeyboard directory. Remove that preview or version 0.1.0 before upgrading. Exit any running helper first. Restart if earlier DLL files are locked.

## Keeping DarijaKeys active

Version 0.1.1 uses a **DK** icon in the keyboard list and taskbar. The separate ع button indicates Arabic mode. If an earlier icon is cached, sign out and back in.

If Windows switches keyboards when you click Edge or the taskbar, run **EnableFocus.cmd** once after installation. This optional helper starts at sign-in for your account. It checks the foreground window and Windows keyboard indicator locally. It does not capture keystrokes or read document text. When it detects a switch immediately after a focus change, it tries to restore DarijaKeys. Use **Win + Space** to switch manually. A manual switch made at the same instant as a focus change may need repeating. Detection depends on Windows 11 tray controls and English indicator text.

Right-click the DK tray helper to pause, resume or exit. To stop automatic startup, exit it and run **DisableFocus.cmd**. On first use it creates a configuration with global mode and automatic Latin switching in URL and email fields turned off. Existing configuration is preserved. To reverse those defaults, edit %LOCALAPPDATA%\KanmliKeyboard\config.toml. Disabling the helper leaves that file in place.

The installer preserves other keyboards. To keep only standard US English alongside DarijaKeys and French, open Windows Settings → Time & language → Language & region → English (United States) → Language options. Add US before removing United States-International.

## Preview limits

Targets 64-bit apps with Windows Text Services Framework support. Some custom editors, secure fields and 32-bit apps may be unsupported. The separate Type3arabi Settings app and macOS profile manager are outside this release. Some menus retain upstream branding. Registration was checked on the earlier Windows port. Full application compatibility has not been tested.

## Build

Use Windows x64 with .NET Framework 4.8, PowerShell 7, stable Rust for x86_64-pc-windows-msvc, Visual Studio C++ build tools and Windows SDK. Run ./Package.ps1 from this folder. It builds the keyboard, fetches and verifies the model, then creates the ZIP under dist. The preview binary was built with Rust 1.100.1 GNU and MinGW windres. Its alternate build script and resource inputs are in setup. For that route copy setup/build.rs and setup/icons.rc into crates/t3a-tip, compile setup/pre.cs to pre.exe there, and run windres --preprocessor=pre.exe -i icons.rc -o icons.o -O coff in that directory before building with the GNU toolchain.

## Credits and licensing

An independent Windows port based on [Kanmli](https://github.com/marouane53/Kanmli/tree/f0b9354b98ca7e6002110c328d9fb7bafefe9429) and [Type3arabi](https://github.com/ArabSeven/type3arabi) 1.1.5 by Hassan Obaida and contributors. Changes cover the Moroccan language profile, keyboard identity, fixed Maghrebi dialect, storage paths and Windows packaging.

Source under Apache 2.0. The unchanged Type3arabi language model is [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). **The bundled keyboard is for non-commercial use only.** See LICENSE, NOTICE, NOTICE.md, COPYRIGHT.md and DATASETS.md.
