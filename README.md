# Subway Door Controller

An FPGA-based subway door controller implemented in **VHDL** for the **Digilent Nexys A7-100T** development board. The controller uses a Moore finite state machine (FSM) to manage the complete door operation cycle, including timed opening and closing sequences, obstacle detection, warning LED indicators, and seven segment display state indication.

---
## Features

- Finite state machine (FSM) implementation
- Four states:
  - Closed
  - Opening
  - Open
  - Closing
- Timer module for state durations
- Obstacle detection during closing
- Automatic door reopening when an obstacle is detected
- Slow and fast warning LED blink patterns
- Seven-segment display state indication
- Top-level simulation testbench

---
## Hardware

- **Board:** Digilent Nexys A7-100T
- **Language:** VHDL
- **Toolchain:** Xilinx Vivado
- **Clock Frequency:** 100 MHz

---
## Door Operation

The controller cycles through 4 operating states.

| State | Duration | Behaviour |
|-------|---------:|-----------|
| Closed | 5 s | Door remains closed |
| Opening | 4 s | Door opens while slow warning LED blinks |
| Open | 11 s | Door remains open. LED is solid for 5 s, slow blinks for 3 s, then fast blinks for 3 s |
| Closing | 4 s | Door closes while fast warning LED blinks |

If an obstacle is detected during the closing phase, the controller immediately returns to the **Opening** state and restarts the timing sequence.

---

# System Architecture

## Block Diagram

![Block Diagram](images/Subway%20door%20controller%20block%20diagram.png)

- **door_control** – Moore FSM responsible for door sequencing and control signals.
- **timer** – Generates programmable time intervals and determines the current open-phase.
- **blink_gen** – Generates continuous slow and fast blinking signals used for the warning LEDs.

---

## State Diagram

![State Diagram](images/Subway%20door%20controller%20state%20diagram.png)

The state diagram illustrates the four operating states and the conditions required for each transition.

---

## ASM Chart

![ASM Chart](images/ASM%20chart.png)

The ASM chart shows the detailed implementation of the Moore FSM, including:

- Moore outputs generated in each state
- Transition conditions
- Conditional timer reset (`timer_clr`)
- Priority handling of obstacle detection over timer completion during the closing state

---

# LED Warning Logic

The warning LED behaviour is produced by combining three components:

- The **FSM** determines when slow or fast blinking is permitted using the `s_blink` and `r_blink` enable signals.
- The **blink_gen** module continuously generates `slow_blink` and `fast_blink` timing signals.
- The **timer** provides the `open_phase` signal to indicate which portion of the open state is currently active.

The resulting LED behaviour is:

| State | LED Behaviour |
|--------|---------------|
| Closed | OFF |
| Opening | Slow blinking |
| Open (0–5 s) | ON |
| Open (5–8 s) | Slow blinking |
| Open (8–11 s) | Fast blinking |
| Closing | Fast blinking |

---

## Project Structure

- **src/** – VHDL source files
  - `door_control.vhd` – Moore FSM controlling door operation
  - `timer.vhd` – Configurable timer and open-phase decoder
  - `blink_gen.vhd` – Slow and fast blink signal generator
  - `top_door_control.vhd` – Top-level integration
  - `top_disp_mux.vhd` – Display and support modules

- **tb/**
  - `tb_door_control.vhd` – Top-level simulation testbench

- **constraints/**
  - `Nexys-A7-100T-Master.xdc` – FPGA pin assignments

- **docs/**
  - Block diagram.drawio
  - State diagram.drawio
  - ASM chart.drawio

- **images/**
  - Door contoller simulation #1,#2,#3
  - Hardware demonstration.png
  - Block diagram.png
  - State diagram.png

- **README.md**
  - Project documentation

---

# Simulation

The design was verified using a top-level simulation testbench.

The simulation verifies:

- State transitions
- Timer-controlled door sequencing
- Obstacle-triggered reopening
- LED warning behaviour
- Seven-segment display state selection

![Simulation_1](images/Door_controller_simulation_1.png)
![Simulation_2](images/Door_controller_simulation_2.png)
![Simulation_3](images/Door_controller_simulation_3.png)

---

# Hardware Demonstration

![Hardware Demonstration](images/Hardware%20Demonstration.jpeg)

A complete video demonstration is available on Youtube

[Watch on YouTube](https://www.youtube.com/watch?v=JajLCogDD-o)

---

# What I Learned

This project strengthened my understanding of:

- Moore FSM design
- Modular FPGA architecture
- Timer and clock-divider implementation
- FPGA-based timing control
- Safety-critical control logic
- Hardware verification using simulation
- Integrating multiple RTL modules into a complete FPGA system

---

# Future Improvements

Possible future extensions include:

- Door request buttons
- Audible warning buzzer
- Multiple door support
- Configurable timing through switches
- Sensor fault detection
- Emergency stop mode

## Tools used

- VHDL
- Xilinx Vivado
- Xilinx Nexys A7
- Git & GitHub
- draw.io
- Capcut

## Author

 Mradul Singh

