# Bleedout

Drain the junk off your Mac. Bleedout shows your downloads and screenshots one card at a time. Swipe left to cut, right to keep. Nothing moves until you check the list at the end, and cuts go to the Trash.

![Cutting one model and keeping the next](docs/demo.gif)

It is a small native app (about 2.3 MB) written in [Blood](https://github.com/anomalyco/blood), so naturally it bleeds. You can turn the blood off in Settings.

## Before you try it

- **It is new.** It has been used on one Mac: Apple Silicon, macOS 27.3.1. Intel Macs and older macOS versions are untested.
- **It is not notarized.** There is no download to double-click yet. You build it yourself, which takes a few commands.
- **Blood is pre-alpha.** The language still changes a lot. This version builds with Blood 0.0.25.
- **An AI coding agent wrote most of the code**, with a person deciding, testing and complaining. There are 100 tests, but look at the review list before you finish, as you would with any tool that moves files.

## What it does

- Previews for pictures, PDFs, movies and text, and its own renderer for **STL and 3MF** models.
- Finds **identical files** by content, and **similar photos** with the sharpest one first.
- **Easy cuts:** zips you already unpacked, installers for apps you have, and downloads that never finished. It gives the reason for each.
- Sends the files you keep to a folder for their type, or to one of five folders on the keys 1 to 5. Network drives work too.
- Renames a file while you keep it.
- Searches file names and the words inside pictures. macOS reads the pictures, on your Mac.
- Shows a folder as one card, or lets you go inside.
- Can remind you once a week that files are waiting. This is off until you turn it on.
- Undoes a whole finish, up to ten finishes back, until you empty the Trash.

![A zip that was already unpacked](docs/easy-cuts.png)

![Two identical files](docs/duplicates.png)

## Keys

| Key | What it does |
|---|---|
| ← | Cut |
| → | Keep |
| ↑ | Later: skip it until you open the app again |
| ↓ or ⌘Z | Undo |
| 1 to 5 | Keep, and move to that folder |
| R | Rename |
| Space | Quick Look, or go inside a folder |
| ⌘F | Search |

You can also drag the card or swipe with two fingers.

## How it treats your files

- It never deletes a file for good, and it never overwrites one.
- A kept file that moves to another folder is copied, compared byte for byte, and only then does the original go to the Trash.
- Network drives have no Trash. Cuts there go to a folder named `Bleedout Trash` on that drive.
- A file that changed after you swiped it is left alone.
- When you turn on subfolders, it skips apps, photo libraries, code projects, encrypted vaults and backup stores.
- The app makes no network connections of its own.

Your choices are in `~/Library/Application Support/Bleedout`. Previews, file fingerprints and the words found in pictures are in `~/Library/Caches/Bleedout`. To remove everything, turn off the weekly reminder in Settings if you use it, then delete the app and both folders.

## Build it

You need a Mac with Apple Silicon and the Xcode command line tools (`xcode-select --install`).

```sh
curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.25
git clone https://github.com/TechHQUSA/bleedout.git
cd bleedout
./build-mac.sh
cp -R dist/Bleedout.app /Applications/
open /Applications/Bleedout.app
```

macOS will ask for access to Downloads and the Desktop the first time.

To run the tests: `blood test`. To try the app on a test folder instead of your real files, set `BLEEDOUT_HOME`:

```sh
mkdir -p /tmp/test-home/Downloads /tmp/test-home/Desktop
cp some-test-files/* /tmp/test-home/Downloads/
BLEEDOUT_HOME=/tmp/test-home dist/Bleedout.app/Contents/MacOS/Bleedout
```

Cuts still go to your real Trash in that mode.

## Similar apps

Swiping through files is not a new idea. [QuickToss](https://github.com/killerwolf/QuickToss), [Swipe Clean](https://github.com/mahmudurrahmanlabib/swipe-clean) and [DClutter](https://github.com/RokiTheWise/DClutter) are open source too, and [SwipeBin](https://www.swipebin.xyz/) is a cheap paid one. If you want rules that run by themselves, look at [Hazel](https://www.noodlesoft.com/).

![The jar fills with everything you cut](docs/jar.png)

## License

[MIT](LICENSE)
