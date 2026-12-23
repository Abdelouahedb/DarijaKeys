<p align="center"><img src="docs/icon.png" width="96" alt="DarijaKeys icon"></p>

<h1 align="center">DarijaKeys</h1>

<p align="center">Write Moroccan Darija in Arabic script on Windows, using the Latin letters and numbers you already type with.</p>

<p align="center">
  <a href="https://github.com/Abdelouahedb/DarijaKeys/releases/latest"><b>Download for Windows</b></a> ·
  <a href="#install">Install</a> ·
  <a href="#typing">Typing</a> ·
  <a href="#settings">Settings</a> ·
  <a href="#problems">Problems</a>
</p>

| You type | You get |
| --- | --- |
| `wach 3ndek lwa9t daba` | واش عندك الوقت دابا |
| `labas 3afak` | لاباس عافاك |
| `bghit nmchi ldar` | بغيت نمشي الدار |

- **Works in your apps.** It is a real Windows keyboard: choose it with Win + Space and type.
- **Offline and private.** No internet connection is used while you type, and what it learns stays on your PC.
- **Made for Darija.** Maghrebi spelling, plus a built-in list of about 400 common Darija spellings.
- **Learns from you.** Pick a word once and it comes first the next time.
- **Free for non-commercial use.** The source is open; see [Licenses](#credits-and-licenses).

> [!NOTE]
> This is a preview for 64-bit Windows. It is not signed, so Windows may show a warning when you install it.

## Install

1. Download **DarijaKeys-Windows-x64.zip** from [Releases](https://github.com/Abdelouahedb/DarijaKeys/releases/latest).
2. Right-click the ZIP, choose **Extract All**, and open the extracted folder.
3. Run **Install.cmd** and approve administrator access.
4. Press **Win + Space** and choose **DarijaKeys**, under Arabic (Morocco).

If DarijaKeys is missing, run Install.cmd again from the extracted folder and check for setup errors.

**Upgrade:** do the same with the new ZIP. You do not need to remove the old version. Your settings and learned words are kept. Version 0.2.2 activates a fresh Windows input profile for your account so compatible running apps can load the update without signing out. Other Windows users can run Install.cmd in their own accounts to migrate.

**Remove:** open Windows Settings → Apps and uninstall DarijaKeys. Your settings and learned words stay in `%LOCALAPPDATA%\KanmliKeyboard`; delete that folder to erase them.

## Typing

Type a word the way you would in a chat. A list of Arabic words opens, with the best one highlighted. Press **Space** to accept it.

### French AZERTY

If DarijaKeys reads A as Q or Z as W, open **Settings…** from the keyboard menu. Under the existing `[typing]` heading, change `latin_layout` to `"azerty"`. If the line is missing, add it there.

```toml
latin_layout = "azerty"
```

Save the file and try typing `wach`. This maps all 26 letters by their French AZERTY positions even when Windows loads US English first. Keep French (France) installed for punctuation and the number row. Set `latin_layout = "auto"` to restore automatic selection.

### Numbers and letters

| Type | For | Example |
| --- | --- | --- |
| `3` | ع | `3ndek` → عندك |
| `7` | ح | `7it` → حيت |
| `9` | ق | `9hwa` → قهوة |
| `5` or `kh` | خ | `5oya`, `khoya` → خويا |
| `gh` | غ | `ghadi` → غادي |
| `ch` | ش | `chno` → شنو |
| `S` `D` `T` (capitals) | ص ض ط | `Sout` → صوت |

### Keys

| Key | What it does |
| --- | --- |
| Space | Accept the highlighted word and add a space |
| Enter | Accept it without a space |
| ↓ ↑, mouse wheel or click | Choose another word |
| Page Down, Page Up | Show more words |
| Shift + Space | Keep the Latin letters and add a space, for names or French words |
| Esc | Keep the Latin letters |
| Backspace right after a word | Reopen the word to change it |
| Tab | Add or edit diacritics (tashkeel) |
| Ctrl + Space | Switch between Arabic and Latin letters |

After an Arabic word, `,` `;` `?` become `،` `؛` `؟`.

### Learning

A word you choose from the list comes first the next time you type it the same way. Pressing Space on the first suggestion counts only as a light vote, so a wrong guess does not stick. You can turn learning off in the ع menu.

## Staying on Darija across apps

Windows can go back to another keyboard when you change apps. DarijaKeys installs a small helper, the **DK** icon near the clock, that selects DarijaKeys again if you were writing with it. If you change the keyboard yourself, the helper follows your choice.

- Right-click the DK icon to pause or exit it.
- Run **DisableFocus.cmd** from the extracted folder to turn it off for good, or **EnableFocus.cmd** to turn it back on.
- It cannot change the keyboard in a window that runs as administrator.

## Settings

Right-click the **ع** button in the taskbar for the common options: completions, punctuation, numerals, diacritics and learning.

For everything else, choose **Settings…** in that menu, or click the gear in the suggestion list. It opens `config.toml` in Notepad. Save the file and the changes apply from your next word. For example:

```toml
[appearance]
theme = "dark"              # "light", "dark" or "system"
font_size = 22              # 14 to 28

[typing]
candidates_per_page = 9     # 5 to 9

[shortcuts]
words = ["slm=السلام عليكم"]
```

If a section already exists in the file, add the line there instead of repeating the section.

## Privacy

- Typing works fully offline. Nothing you type is sent anywhere.
- With learning on, it stores the Latin spellings you typed and the words you accepted, in `%LOCALAPPDATA%\KanmliKeyboard\user`.
- Nothing is learned in fields that an app marks as a password or as private.
- The focus helper sees which window is in front and its keyboard language. It does not see keys, text or window titles.

## Problems

| Problem | Try this |
| --- | --- |
| DarijaKeys is not in the Win + Space list | Run Install.cmd from the extracted folder and check setup messages |
| An app still shows the old version after an upgrade | Switch away and back with Win + Space. If needed, reopen only that app |
| Letters stay Latin | Press Ctrl + Space, or click the button in the taskbar if it shows **A** |
| Another keyboard comes back when you change apps | Check that the DK icon is near the clock; if not, run **EnableFocus.cmd** |
| Nothing happens in one app | The app may not support Windows text services. Try the same words in Notepad |

Still stuck, or found a wrong word? [Open an issue](https://github.com/Abdelouahedb/DarijaKeys/issues) with what you typed, what you got and what you expected.

## Limits

- 64-bit apps only. Some custom editors, secure fields and 32-bit apps may not work.
- The dialect is fixed to Maghrebi.
- Darija has no single standard spelling, so some words need a choice from the list. On 139 test words, the first suggestion was right for 83%, and one of the first five for 96%. That is a small test written for this project, and a few of its words are also in the built-in list.
- Switching between real apps with the focus helper has not been fully tested yet.

## Build from source

You need 64-bit Windows, stable Rust 1.95 or later, .NET Framework 4.8, and one of these:

- **GNU toolchain** (used for the releases): mingw-w64's `windres` on PATH.
- **MSVC toolchain:** Visual Studio C++ build tools and the Windows SDK.

```powershell
./Package.ps1
```

This builds the keyboard and the focus helper, downloads the language model, checks it, and writes the ZIP to `dist`.

Run the tests:

```powershell
cargo test --release -p t3a-engine -p t3a-data -p t3a-paths -p t3a-ui -p t3a-tip
```

The word list is [`data/seed/darija-words.tsv`](data/seed/darija-words.tsv), one spelling per line. Corrections from Darija speakers are welcome.

## Credits and licenses

DarijaKeys is an independent Windows port based on [Kanmli](https://github.com/marouane53/Kanmli/tree/f0b9354b98ca7e6002110c328d9fb7bafefe9429) and [Type3arabi](https://github.com/ArabSeven/type3arabi) 1.1.5 by Hassan Obaida and contributors. It adds the Moroccan language profile, fixed Maghrebi dialect, more Darija words, completions, a new suggestion window, the focus helper and the Windows installer.

- **Source code:** Apache 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
- **Language model:** Type3arabi's, unchanged, under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Because the keyboard includes it, **the download is for non-commercial use only**.
- **Data sources:** [NOTICE.md](NOTICE.md), [COPYRIGHT.md](COPYRIGHT.md) and [DATASETS.md](DATASETS.md).
