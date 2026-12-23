# Intelliprompter for Omarchy · alpha

Based on [Mebaww’s MIT overlay](https://github.com/Mebaww/omarchy-teleprompter/tree/8df26f86905fd5f3aa023320e6f30519ff6857ec) and inspired by [TypeSafe’s Jev cookbook](https://docs.typesafe.ai/cookbooks/intelliprompter). Not submitted to the catalog.

Click **Edit script**, type or paste your text, then **Save**. Use one short sentence or talking point per line. Choose a mode in the top row:

- **Timer**: conventional continuous scroll. No microphone, Python or network.
- **Follow**: press Listen. Completed lines move off the top in order; tangents should hold position. This is cue-by-cue, not word tracking.
- **List**: press Listen. Mention points in any order. Checked items move below the remaining ones.

Pause stops capture and retains checks. Reset or switch modes to start over. Review the checks: a model can misread you. For privacy, share just your presentation window. Private mode requires the rule below and can leave a black box.

## Voice setup

Timer works immediately. No voice provider is selected on first launch. Follow or List → Listen opens Settings until you choose one.

For voice, install `uv` and PipeWire (`pw-record`). **Only for local Ollama:** run `ollama pull d1-omni` with an Ollama server supporting `/v1/systemone`. Verify with `python check.py` (optional server URL argument).

Settings loads Python dependencies; first configured Listen downloads Whisper base. Wait for **Listening** before speaking. English, CPU int8, 2.5-second blocks. Audio stays in RAM on this machine. After provisioning, localhost Ollama needs no account. Use short lines: Follow looks ahead three cues and resets its context after advancing. Split words at block boundaries may be missed.

In **Settings**, choose Ollama, OpenRouter, OpenAI or Jev. Edit the model ID and server URL or paste your API key. **Test & save** sends a short synthetic sample (may incur a charge), never your mic or script. Only a passing result changes the provider. Use Follow or List → Listen. Keys go to the desktop keyring via `secret-tool` (Arch: `libsecret`); leave blank to reuse a saved key or environment variable.

Optional manual configuration in `~/.config/intelliprompter.json` (choose one):

```json
{"provider":"ollama","url":"http://127.0.0.1:11434","model":"d1-omni","threshold":0.8,"whisper":"base"}
```

- Remote: change `url` to a trusted private Ollama endpoint. Do not expose unauthenticated Ollama publicly.
- `{"provider":"jev"}` uses `TYPESAFE_API_KEY` and Jev Score (normalized threshold 0.65).
- `{"provider":"openrouter","model":"openai/gpt-4o-mini"}` uses `OPENROUTER_API_KEY` with JSON chat completions. Choose a model supporting JSON object output.
- `{"provider":"openai"}` uses `OPENAI_API_KEY` with [Decisions](https://developers.openai.com/api/docs/guides/decisions/) (`gpt-6-luna`), not ChatGPT login.

Cloud adapters are experimental, not live-tested. Environment keys must be available to the shell process. Remote providers receive up to 900 characters of recent transcript plus candidate lines (all pending points in List), never raw audio. Requests may cost money. No automatic fallback. On Error check Quickshell logs, input device, credentials and endpoint. Threshold applies to Ollama, Jev and OpenAI, not OpenRouter.

## Features

### Playback and Speed Control
* **Auto scroll**: 60 fps (`16 ms`) delta timed scrolling with sub pixel accumulation synced to manual wheel scrolling.
* **Speed control**: Adjustable from `2 px/s` to `100 px/s` (default `18 px/s`, `2 px/s` step) using the `-` and `+` buttons, clicking or dragging the slider, or scrolling the mouse wheel over the slider.
* **Tap to play or pause**: Click anywhere on the script body to toggle scrolling. Pressing play at the end of the script automatically restarts from the top.
* **Progress and ETA**: Thin progress bar below the header plus a remaining time estimate (displayed when card width is at least `570 px`).
* **3 second countdown**: Optional `3 -> 2 -> 1` countdown before scrolling begins (`3s delay` toggle in the settings drawer).

### Layout, Size, and Placement
* **Drag to move**: Drag the header bar to place the overlay anywhere on the active monitor. Input is handled in static full screen layer shell coordinates (`Region` mask) to prevent Wayland drag flicker.
* **Drag to resize**: Drag the bottom right corner handle (`520x130` up to `1200x650`, clamped to the active screen).
* **Size presets**: Quick presets in the settings drawer:
  * `S`: `520 x 155`
  * `M`: `660 x 200`
  * `L`: `860 x 275`
  * `W`: `1000 x 190`
* **Placement presets**: Snap anchors in the settings drawer (`top-left`, `top-center`, `top-right`, `center`, `bottom-left`, `bottom-center`, `bottom-right`). Snapped placements stay anchored when switching size presets, while manual dragging switches to `custom` with normalized screen relative coordinates.
* **Multi monitor support**:
  * **Session lock**: When set to `Auto`, the teleprompter opens on the focused monitor and stays pinned there while open so focusing another monitor does not pull it away during a recording.
  * **Display pinning**: When multiple monitors are connected, a `Disp` row appears in the settings drawer (`Auto` or any connected monitor name) to pin and move the overlay directly.
  * **Per monitor layout memory**: Size and placement (`posAnchor` and relative custom coordinates) are saved per monitor in `monitorLayouts` and clamped safely across mixed resolutions or portrait displays.
  * **Hotplug recovery**: Automatically remaps to a live monitor if the active display disconnects while open.

### Display and Script Editing
* **Typography and opacity**:
  * Adjust font size (`12` to `36 px`, default `20 px`) via `A-` and `A+` in the settings drawer or `Ctrl+Wheel` over the script.
  * Adjust background opacity (`35%` to `98%`, default `88%`) via the opacity cycle button (`92%`, `75%`, `58%`) or `Alt+Wheel` over the script.
* **Reading guide**: Subtle highlight band and accent bar marking the active reading line (`Reading guide` toggle).
* **Mirror mode**: Horizontal text flip for physical beam splitter teleprompters (`Mirror text` toggle).
* **Inline script editor**: Switch to edit mode with live word count, `Clear`, `Cancel` (`Esc`), and `Save` (`Ctrl+S` or `Ctrl+Enter`). The editor stays open with an error if the write fails, so a full disk or permission problem never looks like a successful save. Saving an empty editor clears the script file.
* **Large files stay safe**: Only the first `128 KiB` of a script is read and displayed. If the original file is larger, a warning appears in the editor and `Save` requires a second confirmation before replacing the file, so unseen text is never discarded silently. The editor also waits for the current script read to finish and requires confirmation if the file could not be read, timed out, changed on disk while editing, or is not valid text (invalid UTF-8 or NUL bytes). Saves are atomic: a failed write keeps the original file. Scripts entered in the editor are capped at the same limit.
* **Persistent state**:
  * Script file: `~/.local/state/omarchy/intelliprompter.txt` (watched for external edits).
  * Settings file: `~/.local/state/omarchy/intelliprompter-settings.json` (auto saved with a `300 ms` debounce). Settings larger than `64 KiB`, unreadable, or with invalid field types are ignored.

### Screen Share Privacy
* **`Hide in capture` is off by default**, so the overlay is captured normally. Turn it on in the settings drawer when you want Hyprland to black it out during screenshots or screen sharing.
* **Private fails closed**: The overlay stays hidden until settings finish loading, and an unreadable, oversized, corrupt, or type-invalid settings file keeps `Hide in capture` enabled rather than exposing the script.
* When `Hide in capture` is on, the overlay uses `WlrLayershell.namespace: "omarchy-intelliprompter"` on the `Overlay` layer; when off it uses `"omarchy-intelliprompter-visible"`.
* With a matching Hyprland layer rule in `~/.config/hypr/hyprland.lua` (`no_screen_share = true` for `^omarchy-intelliprompter$`), Hyprland redacts only the teleprompter card during full screen capture while `Hide in capture` is enabled, and shows the overlay normally when `Hide in capture` is off.
* Stock Hyprland cannot omit the overlay entirely: `no_screen_share` always paints an opaque black rectangle over the layer bounds. To keep the overlay visible to you without a black box in the capture, use window capture (`OMARCHY_SCREENRECORD_USE_PORTAL=true` or OBS window capture), a capture region outside the teleprompter, or a second monitor via `Disp`.

## Dependencies

* Omarchy 4.5 or 4.6+ (`omarchy-shell` / `quickshell` with `qs.Commons` and `Quickshell.Wayland`)
* Hyprland (`Quickshell.Hyprland` for active monitor detection and `no_screen_share` layer rule support)

## Installation

Install directly from Git so `omarchy plugin update` stays supported:

```bash
omarchy plugin add https://github.com/theJoshMuller/omacrhy-intelliprompter.git --enable
```

Or install manually from a local copy (Omarchy's plugin validator requires real files and no symlinks inside `~/.config/omarchy/plugins/io.github.thejoshmuller.intelliprompter/`):

```bash
mkdir -p ~/.config/omarchy/plugins/io.github.thejoshmuller.intelliprompter
cp -f manifest.json *.qml *.js listen.py README.md LICENSE ~/.config/omarchy/plugins/io.github.thejoshmuller.intelliprompter/
omarchy plugin validate ~/.config/omarchy/plugins/io.github.thejoshmuller.intelliprompter
omarchy plugin enable io.github.thejoshmuller.intelliprompter
omarchy-restart-shell
```

Optional Hyprland layer rule in `~/.config/hypr/hyprland.lua` to hide the overlay from screen sharing and recordings when `Hide in capture` is enabled:

```lua
hl.layer_rule({
  match = { namespace = "^omarchy-intelliprompter$" },
  no_screen_share = true,
  no_anim = true,
  animation = "none",
})
```

Optional Hyprland keybinding in `~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + SHIFT + T", "Teleprompter", "omarchy-shell shell toggle io.github.thejoshmuller.intelliprompter")
```

Note: `omarchy-restart-shell` is recommended after QML edits so Quickshell clears its in memory component cache and loads the updated `Teleprompter.qml`.

## Usage

Click the Intelliprompter icon on the right of the bar to show or hide the overlay. To add it after an upgrade, run `omarchy plugin enable io.github.thejoshmuller.intelliprompter --section right`.

Toggle the overlay with your Hyprland binding (`SUPER + SHIFT + T`) or via IPC:

```bash
omarchy-shell shell toggle io.github.thejoshmuller.intelliprompter
```

Available `IpcHandler` commands (`target: "io.github.thejoshmuller.intelliprompter"`):

```bash
omarchy-shell io.github.thejoshmuller.intelliprompter open
omarchy-shell io.github.thejoshmuller.intelliprompter close
omarchy-shell io.github.thejoshmuller.intelliprompter toggle
omarchy-shell io.github.thejoshmuller.intelliprompter togglePlay
omarchy-shell io.github.thejoshmuller.intelliprompter resetTop
omarchy-shell io.github.thejoshmuller.intelliprompter speedUp
omarchy-shell io.github.thejoshmuller.intelliprompter speedDown
omarchy-shell io.github.thejoshmuller.intelliprompter setPlacement top-center
omarchy-shell io.github.thejoshmuller.intelliprompter setSizePreset M
omarchy-shell io.github.thejoshmuller.intelliprompter setMonitor DP-1
omarchy-shell io.github.thejoshmuller.intelliprompter nextMonitor
omarchy-shell io.github.thejoshmuller.intelliprompter togglePrivate
omarchy-shell io.github.thejoshmuller.intelliprompter setPrivate true
omarchy-shell io.github.thejoshmuller.intelliprompter version
```

Valid placement anchors: `top-left`, `top-center`, `top-right`, `center`, `bottom-left`, `bottom-center`, `bottom-right`.
Valid size presets: `S`, `M`, `L`, `W` (or `compact`, `medium`, `large`, `wide`).

## Updating

If installed via `omarchy plugin add`:

```bash
omarchy plugin update io.github.thejoshmuller.intelliprompter
omarchy-restart-shell
```

## Removal

Hide and disable the plugin, then remove its folder and optional state files:

```bash
omarchy-shell shell hide io.github.thejoshmuller.intelliprompter
omarchy plugin disable io.github.thejoshmuller.intelliprompter
rm -rf ~/.config/omarchy/plugins/io.github.thejoshmuller.intelliprompter
rm -f ~/.local/state/omarchy/intelliprompter.txt ~/.local/state/omarchy/intelliprompter-settings.json
omarchy-restart-shell
```
