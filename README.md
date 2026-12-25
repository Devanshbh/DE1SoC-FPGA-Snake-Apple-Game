# VeriSnake — FPGA Snake Game

A hardware implementation of the classic Snake game using Verilog HDL on the DE1-SoC (Cyclone V) FPGA. Developed as a team project for ECE241 — Digital Systems at the University of Toronto.

The game integrates finite-state-machine control, VGA graphics, PS/2 keyboard input, pseudorandom food generation and hardware collision detection.

## Project demo

<p align="center"><img src="assets/controls.png" width="340" alt="Snake gameplay on a VGA monitor"> <img src="assets/gameplay.png" width="240" alt="Obstacle collision during gameplay"></p>

## Features

- Continuous snake movement on a 640 × 480 VGA play area, using 25 × 25 pixel blocks
- Initial length of four blocks and storage for up to 20 segments
- PS/2 arrow-key input and onboard push-button direction control
- Pseudorandom food generation using a linear feedback shift register (LFSR)
- Boundary, fixed-obstacle and self-collision detection
- Current score and high score on seven-segment displays
- Switch-controlled movement speed and food colour
- Game-over and restart logic

## Hardware architecture

![High-level system architecture from the final presentation](assets/architecture.png)

| Module | Responsibility |
| --- | --- |
| `snakegame` | Top-level game FSM, rendering coordination, scoring and restart |
| `animate_snake` | Body coordinate storage, movement and collision checks |
| `draw_block` | Rasterizes a 25 × 25 pixel block |
| `generate_food` | Produces grid-aligned food coordinates |
| `LFSR` | Pseudorandom number generation |
| `keyboard_extract` | Captures PS/2 keyboard data |
| `display_score` | Converts scores into seven-segment patterns |

### Movement and collision detection

The snake body is represented by separate X and Y coordinate arrays. The head occupies index zero. On a movement enable pulse, the next head position is computed from the current direction and each body segment inherits the previous segment's position. Direction logic prevents immediate 180-degree reversals. Collision checks evaluate the play-area boundary, fixed obstacles and active body segments, accounting for the departing tail when the snake is not growing.

### Game control and VGA rendering

The top-level FSM coordinates initial drawing, movement timing, tail erasure, head drawing, food generation and restart. A dedicated block-rendering module produces pixel coordinates and colour data for the VGA adapter. A completion signal allows the controller to wait until a block is rendered before advancing.

### Timing and input

The 50 MHz board clock drives the logic. A counter generates slower movement enables, allowing gameplay speed to be adjusted independently of pixel drawing. The keyboard logic interprets PS/2 extended and release scan-code prefixes and combines direction inputs with the active-low FPGA push buttons.

### Scoring

The current score appears on HEX0–HEX1 and the high score on HEX4–HEX5. Decimal tens and ones are converted into seven-segment display patterns.

## Controls

| Input | Action |
| --- | --- |
| X | Clear/reset VGA display |
| Z | Start gameplay |
| C | Clear game logic after game over, then press Z |
| X + C | Reset during gameplay |
| Arrow keys | Change direction |
| KEY0–KEY3 | Alternative direction inputs |
| Switches | Adjust speed and food colour |

## Development environment

- Terasic DE1-SoC FPGA development board (Cyclone V)
- Verilog HDL
- Intel Quartus Prime
- ModelSim (development simulation projects)
- VGA monitor and PS/2 keyboard

## Build and run on the DE1-SoC

1. Install Intel Quartus Prime Lite 18.1 with Cyclone V device support (the original project version).
2. Clone or download this repository and open `snakegame.qpf` in Quartus.
3. Confirm the top-level entity is `snakegame` and the device is `5CSEMA5F31C6`.
4. Select **Processing > Start Compilation**. Keep the supplied folder structure intact so the VGA and memory initialization paths resolve.
5. Connect the DE1-SoC board via USB-Blaster, open **Tools > Programmer**, select the board and the generated `output_files/snakegame.sof`, then program the FPGA.
6. Connect a VGA monitor and PS/2 keyboard. Press X to initialize the display, then Z to begin.

The original Quartus configuration and board pin assignments are included. A fresh compilation and hardware test have not been performed for this repository packaging.

## Repository contents

| Path | Contents |
| --- | --- |
| `snakegame.v` | Final submitted game RTL |
| `snakegame.qpf`, `snakegame.qsf` | Quartus project and settings |
| `DE1_SoC.qsf` | Board configuration |
| `PS2_Controller/` | PS/2 interface modules |
| `vga_adapter/` | VGA interface modules and memory file |
| `MIF/` | Background and game-over graphics |
| `ModelSim/` | Three historical development simulation projects |
| `assets/` | Gameplay photos and architecture diagram |
| `docs/` | [Final presentation](docs/VERISNAKE%20Presentation.pdf) and [original proposal](docs/Project%20Proposal%20-%20Group%20106.pdf) |

### Simulation

The `ModelSim/Sim1`, `Sim2` and `Sim3` directories preserve development snapshots, not a regression suite for the final RTL. In ModelSim, change into the respective `Modelsim` subdirectory and run `do testbench.tcl`. The scripts use Intel simulation libraries; results have not been revalidated.

## Engineering challenges

- **Input polarity:** Switching between active-high switches and active-low push buttons required careful handling of control signals. The keyboard became the primary gameplay interface.
- **Visible boundaries:** A blue background was introduced to distinguish the playable region from the surrounding display.
- **Rendering coordination:** Game movement and pixel drawing operate at different rates, coordinated by the game controller and drawing completion signals.

## Contributors

- **Devansh Bhutani:** Background display, animation control, random food positioning, score display and tail erasure.
- **Varsan Jeyakkumar:** Snake drawing, high score, reset and erase logic, PS/2 keyboard integration, dynamic speed and colours.

Acknowledgements: University of Toronto EECG course-provided VGA adapter and PS/2 controller templates.

## Future improvements

Audio and sound effects, progressively increasing movement speed, and enhanced game-over graphics.
