# Resolve Timecode Window 2.1.7

A floating display for Master TC, In-Out Duration and Total Duration.
Requires macOS 14 or later and DaVinci Resolve 21 Studio.
Universal app for Apple silicon and Intel.

## Install or update

1. Download the **Resolve-Timecode-Window-2.1.7-Setup.zip** asset from the
   GitHub release page and extract it.
2. Open **Install Resolve Timecode Window.app** and click **Install**.
   Setup closes the existing TC app and its launcher, installs the new
   app in /Applications, and preserves saved settings and capture areas.
   macOS may ask for administrator credentials. Resolve can stay open.
3. **Refresh Screen Recording permission** is selected by default.
   Keep it selected if updating from an ad-hoc signed build with stale
   authorization. This resets permission for this utility only.
4. After installation the TC app opens. If prompted, choose **Open System
   Settings**, allow **Resolve Timecode Window** under Privacy & Security →
   Screen & System Audio Recording, then quit and reopen the TC app.
   macOS wording varies. If a stale entry remains, remove it and add the
   installed app from Applications manually.

The installer and app are ad-hoc signed and not Apple-notarized. macOS
may block their first launch. Privacy & Security may offer Open Anyway
after a launch attempt. Only approve software you trust. The installer
cannot grant macOS permissions on your behalf.

## Connect to Resolve and choose areas

1. In Resolve Studio, open Preferences → System → General and set
   External scripting using to Local. Save and restart Resolve if asked.
2. Open a timeline on the Edit page.
3. Double-click the TC window to open Settings.
4. Choose **Set Master TC Capture Area…** and drag a rectangle around
   just the timeline timecode digits above the timeline viewer.
5. Choose **Set In-Out Duration Capture Area…** and select only the
   number next to DURATION in the viewer's IN/OUT bar.
6. Use **Show Saved Capture Areas** to display labeled yellow outlines
   for four seconds. Esc cancels a new selection.

Areas persist across app restarts. Re-select them if you move the viewer,
change the display arrangement or change the Resolve layout. The selected
digits must remain visible and unobscured.

## Readouts and colors

The rows are Master TC, In-Out Duration and Total Duration, from top to bottom.

During detected playback the app reads the selected viewer regions using
local text recognition. Master TC shows HH:MM:SS:--. It can lag and is
not frame-accurate. Frame digits return when playback stops and the
Resolve API provides a value. Scrubbing can also trigger playback detection.

In-Out Duration stays green when a valid value is read from its capture
region. Total Duration comes from the API and holds its last value in
orange during detected playback. Orange can also mean a fresh API response
is unavailable. Green returns after a valid update.

Capture Rate offers Automatic (low load), 2, 4 or 8 reads per second.
Higher rates increase load. Rates are targets and depend on capture and
recognition time. Capture Info shows version and recent recognition time;
that timing is not an end-to-end latency measurement.

For 50i, use Timecode Format → 50i with Field Indicator if automatic
detection needs help. API-derived Master TC can mark the second field
with a star. Durations use whole frames.

## Start and quit with Resolve

Keep one copy in Applications. In Settings, enable **Launch and quit with
DaVinci Resolve**. Approve the helper under General → Login Items &
Extensions if macOS asks. The launcher checks for Resolve every two seconds.
The Project Manager is sufficient; no project needs to be open.

Resolve starting opens the TC app. Resolve quitting closes it. Manually
closing the TC window keeps it closed until the next Resolve launch.
Disable this option before uninstalling the app.

The launcher is named ResolveWatcher / Resolve Timecode Launcher. It has
no screen or audio capture code. The main TC app needs Screen Recording
for OCR. Early development builds could attribute capture requests to the
launcher. If a new request still names ResolveWatcher, decline it and
report the version. Disable any old Screen Recording grant for the helper.

## Window and privacy

Drag the window to position it. Resize with the lower-right grip. Monitor,
window placement and settings persist. Settings remains above other
windows and hides when selecting or previewing capture areas.
Closing Settings leaves the app running. Closing the TC window quits it.

The app processes images locally, saves no screenshots and records no
system audio. macOS may mention audio in its standard permission dialog.
Data Burn-In is not needed. See PRIVACY.md and NOTICE.md.

## Validation and limits

Universal builds, signatures, archive integrity and five arithmetic tests
are checked. The installer and automatic-launch flow received iterative
user feedback; automatic launch was confirmed by a user on their setup; behavior across macOS versions has not
been systematically verified. Permission retention across updates is
not guaranteed. This community utility is provided under the MIT License.

## Auto-launch diagnostics in 2.1.7

The launcher now uses macOS ServiceManagement's embedded login-item
registration. In Settings, enable Launch and quit with DaVinci Resolve.
The checkbox records your preference even if macOS approval is pending.

The status below it separates macOS registration from actual helper
activity. Wait up to eight seconds after approval.
- macOS: Enabled + Helper: Running indicates a registered, active helper.
- Waiting for macOS approval means permission is still needed in Login Items.
- No recent heartbeat means the helper has not confirmed that it is running.
Registration errors are displayed instead of silently clearing the checkbox.

With Helper: Running, close the TC window, quit Resolve completely,
then open Resolve to the Project Manager. A project does not need to be open.
The TC app should open within a few seconds. Quitting Resolve should close it.
Report both status fields if this fails. Do not grant Screen Recording to
ResolveWatcher. The main TC app alone uses screen capture.

## Enter a timecode and jump

Short-click either Master TC field to begin a new entry. The old readout
clears after the short click. Type or paste, then press Return to jump. Esc cancels.
Opening a window does not focus or highlight the field, and it has no
blue focus ring. The main and separate window use the same entry behavior.

Numeric input:
- 1–4 digits are MMSS with frames 00. For example 213 or 0213 means 02:13.
- 5–6 digits are MMSSFF. For example 21300 or 021300 means 02:13:00.
- Short forms take the hour from the timeline start timecode.
- 8 digits are an explicit HHMMSSFF, including the requested hour.
- Seven digits are rejected to avoid ambiguous hour interpretation.
- Full HH:MM:SS:FF input is also accepted.

With timeline start 01:00:00:00, each of 213, 0213, 21300 and 021300
jumps to 01:02:13:00. This uses the timeline's starting hour, not a
duration offset from the timeline start. Full input 03021300 explicitly
jumps to 03:02:13:00.

For 50i with a 50-count API timecode, frame digits are entered at 25 fps.
A trailing * in full colon-form timecode selects the second field.
Invalid values are rejected.

Open the floating Master TC / Jump To window from Settings, the
right-click menu, or Jump To ↗ in the title bar. Closing it restores
the Master TC row in the main window. Position is saved.

Stop playback before jumping. Resolve may block API requests during play.
The app reports rejection or an eight-second confirmation timeout.
After a timeout verify the playhead before retrying.

Twelve Python tests cover arithmetic and jump input using simulated API
objects. Native field editing and live Resolve jumps require local testing.

The Jump To window has no macOS title bar. Drag the dark background to
move it and use its edges to resize. The small x in its upper-right corner
returns Master TC to the main window.

The compact Jump To window has tight margins and a visible gray x in the
upper-right corner. Its proportions remain compact when resized.

In the separate Jump To window, a short click (up to 0.3 seconds) on the
readout starts a new entry. Dragging the readout moves the window without
clearing it. Holding and releasing without dragging leaves the readout.
While editing, mouse gestures remain standard text-editing gestures;
press Esc or Return to leave editing before dragging the digits again.
