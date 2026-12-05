# Resolve Timecode Window

<img src="resources/AppIcon.png" alt="Resolve Timecode Window app icon" width="96">

An independent macOS utility showing **Master TC**, **In-Out Duration**
and **Total Duration** in one resizable floating window.

**Version 2.1.7** adds editable Master TC and a compact, detachable Jump To window.
Type or paste a timecode and press Return to move the open timeline's playhead.
The graphical setup, saved areas, capture-rate settings and optional automatic
launch and quit with Resolve are also included.

[Download the 2.1.7 setup](https://github.com/renderender/resolve-timecode-window/releases/tag/v2.1.7)
and follow the [installation guide](HOWTO.md).

Requires macOS 14 or later. Developed for DaVinci Resolve 21 Studio.
Supports Apple silicon and Intel. Playback uses local OCR of selected
viewer regions, can lag, and is not frame-accurate. Orange duration values
are held pending fresh data. Screen Recording permission is required.

## Screenshots

The images below show the earlier three-row display and Settings interface.

<img src="docs/images/floating-window.png" alt="Floating window showing Master TC, In-Out Duration and Total Duration" width="425">

<img src="docs/images/settings.png" alt="Settings for Resolve auto-launch, capture rate, timecode format, and capture areas" width="465">

## Quick start

1. Run the setup and grant Screen Recording access to the main Timecode Window app when prompted.
2. Enable local external scripting in DaVinci Resolve Studio and open a timeline.
3. Double-click a free part of the main window to open Settings and select the areas for Master TC and In-Out Duration.

See the [installation and capture-area guide](HOWTO.md) for details.

## Jump To

Click Master TC, type or paste, and press Return. Esc cancels.
Use **Jump To ↗**, the right-click menu, or Settings → **Open Master TC / Jump To Window**
to detach the Master TC row into a compact floating window.

In the detached window, **short click to enter; hold and drag to reposition**.
Dragging preserves the readout. The gray × returns the row to the main window.
While editing, press Esc or Return before dragging the digits again.

Short numeric inputs inherit the hour from the timeline start:
`213`, `0213`, `21300` and `021300` all mean `01:02:13:00` when the timeline
starts at `01:00:00:00`. One to four digits mean MMSS; five or six mean MMSSFF.
Eight digits specify HHMMSSFF explicitly. Full colon-separated input is supported.
Stop playback before jumping. A timeout does not confirm the playhead position.

## Build from source

Install Apple Command Line Tools and Python 3, then run:

```sh
./build.sh
./build-setup.sh
python3 -B src/Bridge-Pruefung.py
```

The builds are ad-hoc signed and not Apple-notarized. Setup cannot grant
macOS permissions automatically.

## Status and license

Developed with AI assistance for a personal editing workflow. Contributions
and reproducible bug reports are welcome. Maintenance and support are not
guaranteed. Twelve tests cover timecode arithmetic and jump input validation; screen recognition,
installation and automatic launch depend on the local system.

MIT License. See LICENSE, NOTICE.md and PRIVACY.md. This project is not
affiliated with, endorsed by or supported by Blackmagic Design or Apple.
Product names belong to their respective owners.
