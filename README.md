# DarijaKeys

Type Moroccan Darija directly in Windows apps using Latin letters and numbers. The keyboard runs offline and suggests Arabic spellings while you type.

**wach 3ndek lwa9t daba** → **واش عندك الوقت دابا**

## Install or upgrade (Windows x64)

1. Download **DarijaKeys-Windows-x64.zip** from [Releases](https://github.com/Abdelouahedb/DarijaKeys/releases/latest) and extract the whole folder.
2. Run **Install.cmd** and approve administrator access. It checks the files, installs or upgrades in place, and turns on the focus helper for your account. The build is unsigned, so Windows may warn you.
3. Press **Win + Space** and choose **DarijaKeys** under Arabic (Morocco). Sign out and back in if it is missing.
4. Open Notepad and type the example above. Space accepts the highlighted word.

You do not have to remove an earlier version first. Apps that are open during an upgrade keep the old version until you reopen them. Settings and learned words are kept.

To remove it, use Windows Settings → Apps → DarijaKeys, or run **Remove.cmd**. Settings and learned words stay in `%LOCALAPPDATA%\KanmliKeyboard`; delete that folder to erase them.

## Keys

| Key | What it does |
| --- | --- |
| Space, Enter, punctuation | Accept the highlighted word |
| ↑ ↓, mouse wheel, click | Choose another suggestion |
| Tab | Edit the diacritics |
| Shift + Space, Esc | Keep the Latin letters |
| Backspace right after a word | Reopen it |
| Ctrl + Space | Switch between Arabic and Latin letters |

A word you pick from the list comes first the next time you type it the same way. Plain Space on the first suggestion only counts as a light vote, so a wrong first guess does not stick.

## Keeping DarijaKeys on across apps

Windows sometimes returns to another keyboard when you switch apps. The focus helper (DK icon near the clock) selects DarijaKeys again if you were writing with it. If you change the keyboard yourself, with Win + Space or in the taskbar, your choice stays.

It looks only at which window is in front and at its input language. It does not see keys, text or window titles. Right-click the icon to pause or exit; run **DisableFocus.cmd** to turn it off and **EnableFocus.cmd** to turn it back on. It cannot change the keyboard of a window running as administrator.

## Settings

Right-click the **ع** button in the taskbar for the common options. **Settings…** there, or the gear in the suggestion list, opens `%LOCALAPPDATA%\KanmliKeyboard\config.toml` in Notepad; saved changes apply from the next word. For example:

```toml
[appearance]
theme = "dark"      # or "light"; otherwise like Windows
font_size = 22      # 14 to 28

[shortcuts]
words = ["slm=السلام عليكم"]
```

## Limits

- 64-bit apps that support the Windows Text Services Framework. Some custom editors, secure fields and 32-bit apps may not work.
- The dialect is fixed to Maghrebi. Darija has no single spelling, so some words need a choice from the list.
- On this project's 139 held-out test words, the first suggestion is right for 83% and one of the first five for 96%. The test set is small and was written for this project.

## Build

Windows x64, stable Rust 1.95 or later and .NET Framework 4.8. With a GNU toolchain, mingw-w64's `windres` must be on PATH; with MSVC, install the Visual Studio C++ tools and the Windows SDK. Run `./Package.ps1`: it builds the keyboard, fetches and verifies the model, tests and builds the focus helper, and writes the ZIP to `dist`.

Tests: `cargo test --release -p t3a-engine -p t3a-data -p t3a-paths -p t3a-ui -p t3a-tip`, and `cargo run --release -p t3a-tip --example tsf_harness` for real typing through Windows' text services.

## Credits and licensing

An independent Windows port based on [Kanmli](https://github.com/marouane53/Kanmli/tree/f0b9354b98ca7e6002110c328d9fb7bafefe9429) and [Type3arabi](https://github.com/ArabSeven/type3arabi) 1.1.5 by Hassan Obaida and contributors. Changes cover the Moroccan language profile, keyboard identity, fixed Maghrebi dialect, Darija word list, completions, learning rules, suggestion window, focus helper, storage paths and Windows packaging.

Source under Apache 2.0. The unchanged Type3arabi language model is [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). **The bundled keyboard is for non-commercial use only.** See LICENSE, NOTICE, NOTICE.md, COPYRIGHT.md and DATASETS.md.
