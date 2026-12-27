<h1 align="center">Elevator Controller</h1>

<p align="center">
  <img src="docs/images/banner.png" alt="An elevator display showing floor 4 and an up arrow">
</p>

<p align="center"><b>A ten-floor elevator controller in VHDL, built around a three-state machine</b></p>

<p align="center">
  <img src="https://img.shields.io/badge/Language-VHDL-3a3a3a?style=flat-square&labelColor=1c1c1c" alt="Language: VHDL">
  <img src="https://img.shields.io/badge/Simulation-ModelSim-3a3a3a?style=flat-square&labelColor=1c1c1c" alt="Simulation: ModelSim">
  <img src="https://img.shields.io/badge/Board-DE1--SoC-3a3a3a?style=flat-square&labelColor=1c1c1c" alt="Board: DE1-SoC">
</p>

<p align="center">
  <a href="#overview">Overview</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#simulation">Simulation</a> ·
  <a href="#setup">Setup</a> ·
  <a href="#on-the-board">On the board</a> ·
  <a href="#contributors">Contributors</a>
</p>

---

## Overview

- It serves floors 0 to 9, and can hold requests for several floors at once.
- It keeps going in one direction while there are requests ahead, and only then turns around.
- Moving one floor takes 2 seconds, and the door stays open for at least 2 seconds.
- The door is never open while the elevator moves.
- The number of floors is a generic, `num_of_floors`.

## How it works

### Two parts

The design splits the problem in two. The **request resolver** decides where to go next, and the **unit control** gets the elevator there.

![The request resolver sends the requested floor to the unit control, which drives the motor and the door](docs/images/blocks.png)

A timer slows the 50 MHz clock down to one pulse every 2 seconds. The elevator moves by one floor, or changes state, only on that pulse. New requests are still accepted on every clock cycle.

### Choosing the next floor

Requests are kept as one bit per floor. When the elevator stops or a new request arrives, the resolver picks:

1. the nearest request in the direction the elevator was already going,
2. or, if there is none, the nearest request on the other side.

### The state machine

![Three states: STOP opens the door, UP and DOWN move the elevator one floor per step](docs/images/states.png)

Each output belongs to exactly one state, so the door can only be open in `STOP`. With no requests left, the elevator stays there.

## Simulation

This is the testbench's run, drawn from the signals ModelSim recorded:

![Floor against time. The elevator stops at floors 4, 5, 6 and 8, then 2 and 0, then 4](docs/images/journey.png)

- Floors 6, 4, 8 and 5 are requested in that order, but served on the way up as **4, 5, 6, 8**.
- Floors 2 and 0 are requested while it is going up. They wait until floor 8 is done.
- Floor 4 is requested again as it leaves floor 2. It finishes going down to **0** first, then returns to **4**.

The times are those of the real board. The simulation uses a much faster clock.

## Setup

You need ModelSim. From the project folder:

```bash
vlib work
vcom ssd.vhdl elevator_ctrl.vhdl
vsim -do elevator_ctrl_tb.do
```

The last command compiles the testbench, opens the waveforms and runs it.

## On the board

Before building for the DE1-SoC, change `CLK_FREQ` in [`elevator_ctrl.vhdl`](elevator_ctrl.vhdl) from `2` to `50_000_000`. The small value is only there to keep the simulation short. The pin assignments are not included.

| Port | Use |
|---|---|
| `sw3` to `sw0` | The floor to request, in binary |
| `confirm_input` | Adds the request (active low, for a push button) |
| `RESET_N` | Stops the elevator and clears all requests (active low) |
| `mv_up`, `mv_dn`, `door_open` | The motor and the door |
| `HEX0` | The current floor |
| `HEX3` | The floor on the switches |
| `HEX4` | The floor it is heading to |

## Project layout

| Path | Contents |
|---|---|
| `elevator_ctrl.vhdl` | The controller |
| `ssd.vhdl` | The decoder for the seven-segment displays |
| `elevator_ctrl_tb.vhdl`, `elevator_ctrl_tb.do` | The testbench, and the script that runs it |
| `Requirement.pdf`, `Frame.pdf` | The assignment, and our state diagram |
| `Lab5/` | Smaller exercises: edge detectors, a GCD unit and a memory controller |

## Contributors

- [Abdelrahman Elbana](https://github.com/A-Elbana)
- [Ahmed Kamal](https://github.com/Ahmed-Mahmoud-Kamal)
