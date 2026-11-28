# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Arduino-based remote-controlled tank with an IR "gun" for a multi-player shooting game. Two firmware sketches plus PCB designs for both boards (KiCad, imported from Eagle). No build system, tests or linter in the repo.

- `arduino/vehicle/vehicle.ino` - vehicle firmware (receiver, motors, IR gun, hit counter display)
- `arduino/controller/controller.ino` - handheld controller firmware (joystick + buttons, transmitter)
- `kicad/ir_remote_controlled_veh/` - vehicle board schematic/layout (KiCad 10)
- `kicad/remote_controller/` - controller board schematic/layout (KiCad 10)
- `eagle/*.sch`, `eagle/*.brd` - original Eagle 9 designs the KiCad projects were imported from
- `docs/hardware-upgrades.md` - optional part upgrades for a future PCB v2 (current hardware works)
- `shield/` - 3D-printable bodies (OpenSCAD). Rules and commands in `shield/CLAUDE.md`

Edit the boards in KiCad, not by hand. Autodesk ended Eagle in June 2026, so the Eagle files are read-only history. `shield/tools/kicad2scad.py` (`make pcb` in `shield/`) reads the `.kicad_pcb` files, so run it after a board change to update the 3D-printed parts. The Eagle import renamed some references (`NRF24L0`, `IR0`, `BATTERY0`, `UNK7SEG0`); `shield/` uses these names.

Each KiCad project keeps the symbols and footprints from the import in its own folder (`*-eagle-import.kicad_sym`, `*-import-fps.pretty`); they must stay with the project. Design rules in each `.kicad_pro` are set to JLCPCB 2-layer limits. The vehicle top-layer copper pour has no net (it was the same in Eagle).

## Building / flashing

Each sketch has its own folder, so it opens and compiles as-is:

```
arduino-cli compile --fqbn <board-fqbn> arduino/vehicle
```

Board is not recorded in the repo (pinout fits an ATmega328 Uno/Nano class board). Required libraries:
- `RF24` (nRF24L01 radio)
- `IRremote` 4.x - vehicle only (`IrReceiver`/`IrSender` API, tested with 4.3.1). On AVR it sends with software PWM, so sending does not disable the receiver.

## Architecture

**Radio link (nRF24L01, 250 kbps).** Each vehicle/controller pair is selected by `veh_no` at the top of both sketches. It indexes the `pipes[]` (address) and `channels[]` tables, which are duplicated in both files and must stay identical. Set the same `veh_no` in both sketches before flashing a pair (currently 4 in both).

**Packet format.** Controller sends `int data[5]` = `{joystickX, joystickY, joystickButton, buttonA, buttonB}` (analog 0-1023 for axes, 0/1 for buttons). It transmits when an axis moves by >10 or a button changes, and at least every 100 ms, so the vehicle never keeps a stale drive command for long. Because of the resend, the vehicle fires on the A press edge, not while A is held. Changing the packet means editing both sketches.

**Vehicle game loop (`loop()` in `vehicle.ino`):**
- Battery check on A5 (voltage divider x2, low LED below 7.6 V). Controller does the same at 3.9 V without divider.
- Hit counter on the units digit of the 3-digit 7-segment display, through a 74HC595 (segment bitmasks are active-low). Do not multiplex it: rewriting the 595 every loop puts noise on the 5 V rail and the TSOP receivers lose most of their range. The 595 is written only when the counter changes. Display blinks during shot cooldown.
- Driving and shooting are only allowed while `shot_counter < lives` (more hits = vehicle is "dead").
- Button A fires: IR NEC address `0x0102` command `0x34`, 5 s cooldown (`shot_delay`). The receiver is stopped during the shot so a reflection of it is not counted as a hit on ourselves.
- IR receive: NEC command `0x34` = hit (counter++ with a shake/buzzer reaction, ignored when dead), JVC command `0xC1` = counter-- (heal, not below 0).
- Button B raises `speedlimit` (boost).
- `drive()` does tank steering: Y sets speed/direction for both tracks, X subtracts `turning_strength` from one side.

**Motor driver quirk.** `engineControl()` uses one direction pin + one PWM pin per motor; in BACKWARD the PWM is inverted (`255 - speed`) because the direction pin is HIGH.

**Pin constraints.** The vehicle uses pins 0 and 1 (`batteryLedPin`, `buzzerPin`) as GPIO, so `Serial` cannot be used for debugging there.
