# DInput SDL Wrapper

A drop-in `dinput.dll` that gives old DirectInput games modern controller support through [SDL3](https://libsdl.org/).

Plug in an Xbox, PlayStation, Switch or any other SDL-supported pad and the game sees it as an ordinary DirectInput joystick, with working buttons, sticks, d-pad, triggers and rumble. Everything is configured in a plain `dinput_sdl.ini`.

Tested in Final Fantasy VIII (2013 Steam), Breath of Fire IV, Resident Evil 3, Dino Crisis 1 & 2 (Steam/GOG).

## Features

- **SDL3 backend:** supports any controller SDL3 knows about, with hotplugging, over USB or Bluetooth.
- **Legacy DirectInput:** implements `IDirectInput`, `IDirectInput2` and `IDirectInput7` (ANSI and Unicode), as used by games that import `dinput.dll`.
- **Everything configurable:** remap axes and buttons, invert axes, set deadzones and trigger thresholds.
- **D-Pad:** report it as a POV hat, as buttons, or make it drive a stick like an analog input.
- **Rumble:** DirectInput force-feedback effects (constant, ramp, sine, square, triangle, sawtooth) are converted to SDL rumble, with adjustable strength and motor balance.
- **Extra mappings:** loads an optional `gamecontrollerdb.txt` for pads SDL doesn't recognise.
- **Transparent:** keyboard, mouse and everything else are forwarded to the real system `dinput.dll`.
- **Diagnostics:** an optional log shows what the game and SDL are doing.

## Quick start

1. Build the DLL (see [Building](#building)), or use a build you trust. **Use the same bitness as the game**: 32-bit (x86) for most older games.
2. Copy these three files into the game folder, next to the game's `.exe`:
   - `dinput.dll`
   - `SDL3.dll` (not needed if you built with static SDL)
   - `dinput_sdl.ini`
3. Plug in your controller and start the game.

To remove it, delete the files again.

> The wrapper only works for games that load `dinput.dll`. You can check with `dumpbin /imports Game.exe`. Games that import `dinput8.dll` or the old `winmm` joystick API won't use it.

## Configuration

Settings live in `dinput_sdl.ini`, next to the DLL. Every key is optional, and a missing key uses the default shown below.

### `[General]`

| Key | Default | Description |
| --- | --- | --- |
| `Log` | `0` | `1` writes `dinput_sdl.log` next to the DLL, starting with the effective settings. |
| `HideRealPads` | `1` | `1` hides real joystick/gamepad devices from the game so it only sees the SDL pad. Keyboard and mouse are never touched. `0` shows both. |
| `AlwaysPresent` | `1` | Report the virtual pad even when no controller is connected, so hotplugging works. |
| `PadIndex` | `0` | Which SDL gamepad to use (`0` = first). Falls back to `0` if out of range. |
| `ProductName` | `SDL Gamepad` | Device name the game sees. |
| `VendorID`, `ProductID` | `045E`, `028E` | Hex IDs the game sees (default is an Xbox 360 pad). |

### `[Input]`

| Key | Default | Description |
| --- | --- | --- |
| `StickDeadzone` | `8` | Deadzone applied to stick axes, in percent (0-90). |
| `TriggerThreshold` | `30` | How far a trigger must be pulled, in percent, to count as a button press. Only used when a trigger is mapped to a button slot. |
| `DPadAsPOV` | `1` | `1` reports the d-pad as the POV hat. `0` removes the hat; map the d-pad to buttons instead. |
| `DPadAsStick` | `None` | `Left` or `Right` makes the d-pad drive that stick like an analog input: a held direction overrides the axis with full deflection, and the real stick works when the d-pad is idle. Independent of `DPadAsPOV` (set that to `0` if the game should only see the stick). |

### `[Axes]`

The game sees six axes in DirectInput order: X, Y, Z, Rx, Ry, Rz. Set `Axis0` to `Axis5` to one of:

`LeftX` `LeftY` `RightX` `RightY` `LeftTrigger` `RightTrigger` `None`

or `Triggers`, which combines both triggers on one axis (left pushes up, right pushes down, like an Xbox 360 pad through DirectInput).

`Invert0` to `Invert5` set to `1` flip the matching axis.

Default layout:

```ini
Axis0=LeftX
Axis1=LeftY
Axis2=RightX
Axis3=None
Axis4=None
Axis5=RightY
```

### `[Buttons]`

`Button0` to `Button31` map up to 32 buttons, which the game sees as buttons 1-N. Sources:

`A` `B` `X` `Y` `Back` `Start` `Guide` `LeftStick` `RightStick` `LeftShoulder` `RightShoulder` `DPadUp` `DPadDown` `DPadLeft` `DPadRight` `Misc1` `Touchpad` `LeftTrigger` `RightTrigger` `None`

A/B/X/Y follow the Xbox layout by position (A is the bottom button, B right, X left, Y top). On a PlayStation pad that means A = Cross, B = Circle, X = Square, Y = Triangle.

`ButtonCount=0` means automatic (the highest assigned button); any other number forces the count.

Default layout:

```ini
Button0=A
Button1=B
Button2=X
Button3=Y
Button4=LeftShoulder
Button5=RightShoulder
Button6=LeftTrigger
Button7=RightTrigger
Button8=Back
Button9=Start
Button10=LeftStick
Button11=RightStick
```

### `[Rumble]`

| Key | Default | Description |
| --- | --- | --- |
| `Enabled` | `1` | `0` doesn't advertise force feedback to the game at all. |
| `Strength` | `100` | Overall strength, percent (0-200, capped at full power). |
| `LowMotor` | `100` | Weight of the low-frequency motor, percent (0-200). |
| `HighMotor` | `100` | Weight of the high-frequency motor, percent (0-200). |

## Controllers SDL doesn't recognise

If your pad shows up in the log with `isGamepad=0`, SDL has no mapping for it. Put a `gamecontrollerdb.txt` next to `dinput.dll`; the [SDL_GameControllerDB](https://github.com/mdqinc/SDL_GameControllerDB) project is the usual source. Look up the GUID printed in the log, or create a mapping with SDL's controller mapping tool. The log reports how many mappings were loaded.

## Building

Requirements: CMake 3.16 or newer, a C++17 compiler (MinGW-w64 or MSVC), and the SDL3 development package for your compiler, in the **same architecture as the game** (x86 for 32-bit games).

**MinGW-w64**

```sh
cmake -S . -B build -G Ninja -DCMAKE_PREFIX_PATH=<path to SDL3's i686-w64-mingw32 folder>
cmake --build build
```

**MSVC**

```bat
cmake -S . -B build -A Win32 -DSDL3_DIR=<path to SDL3>\cmake
cmake --build build --config Release
```

Notes:

- MSVC builds use the static runtime (`/MT`), so no Visual C++ redistributable is needed.
- MinGW builds link the runtime statically too.
- `-DSTATIC_SDL=ON` links SDL3 statically so you don't need to ship `SDL3.dll`. Under MSVC that SDL3 library must also be built with `/MT`.
- The build copies `dinput_sdl.ini` next to the DLL.

## Troubleshooting

Set `Log=1` and read `dinput_sdl.log`:

| What the log shows | What it means |
| --- | --- |
| No log file at all | The game isn't loading this `dinput.dll`, or the folder isn't writable. |
| `DirectInputCreate...` but never `Poll` or `GetDeviceState` | The game created the device but never polls it; look at the calls just before. |
| `SDL sees 0 joystick(s)` | SDL can't see the controller. Check the connection and that no other program has it exclusively. |
| A joystick with `isGamepad=0` | SDL has no mapping for it; see [Controllers SDL doesn't recognise](#controllers-sdl-doesnt-recognise). |
| `state:` lines appear when you press buttons | The wrapper is working; any remaining issue is the mapping or the game's own settings. |

## Limitations

- Legacy `dinput.dll` only: DirectInput 1 through 7. `dinput8.dll` games need a different build.
- One virtual pad, taken from `PadIndex`.
- Force feedback is simplified to two rumble motors. Effect direction and custom effects are ignored.
- Written for 32-bit games first; 64-bit builds use the same code but get less testing.

## Files

| File | Purpose |
| --- | --- |
| `dinput_sdl3.cpp` | The whole wrapper. |
| `dinput.def` | Export list for the DLL. |
| `CMakeLists.txt` | Build script. |
| `dinput_sdl.ini` | Example/default configuration. |

## Credits

Built on [SDL3](https://libsdl.org/) (zlib license).
