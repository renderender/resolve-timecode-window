# Changes

## 2.1.7

- Master TC accepts typing and paste; Return moves the open timeline's playhead.
- Compact, borderless floating Master TC / Jump To window with saved placement.
- Short click starts entry; hold and drag moves the detached window while preserving the readout.
- Gray close button returns the Master TC row to the main window.
- Numeric shortcuts use the timeline start hour: 213 and 0213 mean MMSS,
  21300 and 021300 mean MMSSFF. Eight digits specify a complete timecode.
- No initial field selection or blue focus ring.
- Validation, timeout and rejection feedback for jump requests.
- Twelve Python tests cover arithmetic and jump parsing; GUI behavior
  remains dependent on the local macOS and Resolve environment.


## 2.1

- Editable Master TC with keyboard input and paste, Return to jump.
- Detachable floating Master TC / Jump To window with saved placement.
- Validation for 25 fps, 50i fields, 50p and drop-frame numbering.
- Explicit jump errors and confirmation timeout.

## 2.0.2

- Fix automatic launch when macOS reports the helper as not found.
- Register the embedded launcher with Launch Services before ServiceManagement.
- Use an embedded login item and show registration status, heartbeat and errors.
- Automatic launch confirmed by the user on their setup.
- Cross-version macOS behavior remains dependent on local authorization.


## 2.0

- New glass-and-metal TC icon.
- Graphical setup with progress, success and error details.
- Installation replaces the existing app and stops the utility's helper.
- Optional reset of the utility's Screen Recording authorization.
- Links to the relevant macOS privacy and background settings.
- Optional launch and quit with Resolve, including the Project Manager.
- Saved capture areas, preview, window position and capture-rate settings.
- Separate background launcher with no screen or audio capture code.
- Ad-hoc signed universal build for macOS 14 or later.

## 1.6.13

Initial public release with three readouts, local OCR, settings and
saved window placement.
