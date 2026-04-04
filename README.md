# 3-Phase Motor Control IP Core — FPGA Implementation

> Designed and implemented a fully synthesizable 3-phase PWM Motor Control IP Core on Xilinx Basys3 (Artix-7) FPGA using Verilog HDL. Built as part of a Hackathon project demonstrating real-time motor control with hardware protection features.

---

##  Table of Contents

- [Project Overview](#project-overview)
- [Features](#features)
- [System Architecture](#system-architecture)
- [Module Description](#module-description)
- [PWM Signal Flow](#pwm-signal-flow)
- [Simulation Results](#simulation-results)
- [FPGA Board Demo](#fpga-board-demo)
- [How to Use](#how-to-use)
- [Constraints Mapping](#constraints-mapping)
- [Tools Used](#tools-used)
- [Project Structure](#project-structure)

---

##  Project Overview

This project implements a **3-phase PWM Motor Control IP Core** entirely in synthesizable Verilog HDL. The IP is designed to drive 3-phase BLDC/AC motors with full hardware protection, soft-start ramping, deadtime insertion, and fault management — all running on a **Basys3 FPGA board** at 100 MHz.

The design was verified through **behavioral simulation in Vivado XSim** and successfully **implemented and tested on Basys3 hardware**.

---

##  Features

| Feature | Description |
|---|---|
| 3-phase PWM generation | Complementary high/low outputs for phases A, B, C |
| Soft start ramp | Duty cycle ramps gradually from 0 to target — no sudden surge |
| Adjustable duty cycle | Controlled via 8-bit switch input `sw[7:0]` in real time |
| Demo mode | `sw[11]` switches PWM frequency from 500 → 3000 counts |
| Deadtime control | `sw[14]` selects deadtime of 5 or 20 clock cycles |
| Emergency stop | Instant PWM shutdown via dedicated button |
| Overcurrent protection | Hardware fault latch on overcurrent signal |
| Fault flag output | LED indicator latches HIGH on any fault condition |
| Fault recovery | Full system restart after reset + re-trigger |
| Input synchronizers | 2-FF synchronizer on all async button inputs |
| Debug LED outputs | `system_on`, `pwm_debug`, `fault_debug` visible on board |

---

## System Architecture

```
                    ┌─────────────────────────────────────────────┐
                    │           motor_control_top                  │
                    │                                              │
  sw[11] ──────────►│ freq_in (500 or 3000)                       │
  sw[14] ──────────►│ deadtime_in (5 or 20)                       │
                    │                                              │
  start ───────────►│ sync_block ──► start_latched                │
  emergency_stop ──►│ sync_block ──► estop_sync                   │
  overcurrent ─────►│ sync_block ──► overcurrent_sync             │
                    │                                              │
  sw[7:0] ─────────►│ duty_ramp (safe start) ──► register_bank   │
                    │                                              │
                    │ protection_unit ──► fault_detect            │
                    │ control_fsm    ──► pwm_enable               │
                    │                                              │
                    │ pwm_engine                                   │
                    │   ├── pwm_counter                           │
                    │   ├── compare_logic                         │
                    │   └── deadtime_block (×3)                   │
                    │                                              │
                    └─────────────────────────────────────────────┘
                         │         │         │
                    Phase A    Phase B    Phase C
                   (H + L)    (H + L)    (H + L)
```

---

## Module Description

### `motor_control_top`
Top-level integration module. Connects all submodules, computes `freq_in` and `deadtime_in` from switch inputs, implements safe-start duty ramp with corrected 20-bit multiply width.

### `sync_block`
2-flip-flop synchronizer for all asynchronous button inputs. Prevents metastability from entering the synchronous clock domain.

### `register_bank`
Stores duty cycle, frequency divider, deadtime, and control register. Updates every clock cycle when `write_enable` is high.

### `protection_unit`
Monitors `overcurrent` and `emergency_stop` signals. Latches `fault_detect` HIGH on any fault. Clears only on system reset.

### `control_fsm`
3-state FSM: `IDLE → RUN → FAULT`. Fully registered (single clocked `always` block). Generates `pwm_enable` and `fault_flag`. Fault state holds until reset.

```
     rst                fault_detect
      │                      │
   ┌──▼──┐   start      ┌────▼────┐
   │ IDLE ├────────────► │  RUN   │
   └──────┘              └────┬───┘
      ▲                       │ fault_detect
      │         rst           ▼
      └─────────────────┌──FAULT──┐
                        └─────────┘
```

### `pwm_engine`
Wraps `pwm_counter`, `compare_logic`, and three `deadtime_block` instances for phases A, B, C.

### `pwm_counter`
Up-counter that wraps at `freq_div`. Resets to 0 on reset or when disabled.

### `compare_logic`
Pure combinational: `pwm_x_raw = (counter < duty_x)`. Generates raw PWM before deadtime insertion.

### `deadtime_block`
Inserts a programmable deadtime gap between high and low transitions to prevent shoot-through in H-bridge drivers.

---

##  PWM Signal Flow

```
sw[7:0] ──► duty_ramp (ramps ±1/cycle) ──► duty_a/b/c
                                               │
freq_in ──────────────────────────────────────►│
                                               ▼
                                        pwm_counter (0 → freq_div)
                                               │
                                        compare_logic
                                        (counter < duty?)
                                               │
                                        deadtime_block
                                        (insert gap on transition)
                                               │
                                    ┌──────────┴──────────┐
                                 pwm_high              pwm_low
                              (goes HIGH first)   (delayed by deadtime)
```

**Duty cycle formula:**
```
duty_target = (sw[7:0] × freq_in) >> 8
PWM freq    = 100MHz / freq_div
Deadtime    = sw[14] ? 20 cycles : 5 cycles
```

---

##  Simulation Results

Behavioral simulation was performed in Vivado XSim at 100 MHz over a 50 µs window covering all operating phases.

### Waveform Overview

> Add your waveform screenshot here: `docs/waveform_full.png`

### Phase-by-Phase Verification

| Phase | `sw` value | `dut[]` (duty) | `fre[]` (freq) | Result |
|---|---|---|---|---|
| Low duty | `0x0014` | `0x027` (39) | `0x1F4` (500) | ✅ |
| Medium duty | `0x0064` | `0x0C3` (195) | `0x1F4` (500) | ✅ |
| High duty | `0x00C8` | `0x186` (390) | `0x1F4` (500) | ✅ |
| Demo mode ON | `0x08C8` | `0x186` | `0xBB8` (3000) | ✅ |
| Demo mode OFF | `0x00C8` | `0x186` | `0x1F4` (500) | ✅ |
| Deadtime test | `0x40C8` | `0x186` | `0x1F4` | ✅ |
| Emergency stop | button press | — | — | fault latched ✅ |
| Overcurrent | button press | — | — | fault latched ✅ |
| Fault recovery | rst + start | ramp restarts | normal | ✅ |

### Duty Target Verification
```
sw[7:0]=20  → duty_target = (20 × 500) >> 8 = 39   (0x027) ✅
sw[7:0]=100 → duty_target = (100 × 500) >> 8 = 195  (0x0C3) ✅
sw[7:0]=200 → duty_target = (200 × 500) >> 8 = 390  (0x186) ✅
```

---

## FPGA Board Demo

**Board:** Digilent Basys3 (Xilinx Artix-7 XC7A35T)


### Board Control Mapping

| Physical Control | Signal | Function |
|---|---|---|
| BTNC (centre) | `rst` | Reset system / clear fault |
| BTNU (up) | `start` | Start motor PWM |
| BTNL (left) | `emergency_stop` | Trigger emergency stop |
| BTNR (right) | `overcurrent` | Simulate overcurrent fault |
| SW[7:0] | `sw[7:0]` | Duty cycle (0–255) |
| SW[11] | `sw[11]` | Demo mode (freq ×6) |
| SW[14] | `sw[14]` | Deadtime select |

### LED Indicator Mapping

| LED | Signal | Meaning |
|---|---|---|
| LD0 | `fault_flag` | ON = fault active |
| LD1 | `pwm_a_high` | Phase A high-side PWM |
| LD2 | `pwm_a_low` | Phase A low-side PWM |
| LD3 | `pwm_b_high` | Phase B high-side PWM |
| LD4 | `pwm_b_low` | Phase B low-side PWM |
| LD5 | `pwm_c_high` | Phase C high-side PWM |
| LD6 | `pwm_c_low` | Phase C low-side PWM |
| LD7 | `system_on` | ON = motor running |
| LD8 | `pwm_debug` | ON = PWM enable active |
| LD9 | `fault_debug` | ON = fault detected |

### Board Test Procedure

```
1. All switches DOWN → press BTNC (rst) → hold 1 sec → release
   Expected: All LEDs OFF

2. Press BTNU (start) → release
   Expected: LD7 (system_on) ON, LD8 (pwm_debug) ON
             Phase LEDs begin toggling

3. Flip SW[0..7] UP gradually
   Expected: PWM duty increases, LEDs visibly brighter

4. Flip SW[11] UP (demo mode)
   Expected: PWM frequency changes

5. Press BTNL (emergency_stop)
   Expected: LD0 (fault_flag) ON, all PWM LEDs OFF

6. Press BTNC (rst) → then BTNU (start)
   Expected: Fault clears, system restarts cleanly
```

---

##  How to Use

### 1. Clone the repository
```bash
git clone https://github.com/your-username/motor-control-ip.git
cd motor-control-ip
```

### 2. Open in Vivado
```
File → Open Project → select motor_control_top.xpr
```

### 3. Run Simulation
```
Flow → Run Simulation → Run Behavioral Simulation
Set runtime to 50us
```

### 4. Synthesize and Implement
```
Flow → Run Synthesis
Flow → Run Implementation
Flow → Generate Bitstream
```

### 5. Program Board
```
Flow → Open Hardware Manager → Open Target → Auto Connect
Program Device → select .bit file → Program
```

---

##  Constraints Mapping (Basys3 XDC)

| Port | Pin | Type |
|---|---|---|
| `clk` | W5 | Clock (100 MHz) |
| `rst` | U18 | Button BTNC |
| `start` | T18 | Button BTNU |
| `emergency_stop` | W19 | Button BTNL |
| `overcurrent` | T17 | Button BTNR |
| `sw[0..15]` | V17..R2 | Slide switches |
| `fault_flag` | U16 | LED LD0 |
| `pwm_a_high` | E19 | LED LD1 |
| `pwm_a_low` | U19 | LED LD2 |
| `pwm_b_high` | V19 | LED LD3 |
| `pwm_b_low` | W18 | LED LD4 |
| `pwm_c_high` | U15 | LED LD5 |
| `pwm_c_low` | U14 | LED LD6 |
| `system_on` | V14 | LED LD7 |
| `pwm_debug` | V13 | LED LD8 |
| `fault_debug` | V3 | LED LD9 |

---

##  Tools Used

| Tool | Version | Purpose |
|---|---|---|
| Xilinx Vivado | 2025.2 | Synthesis, Implementation, Simulation |
| Vivado XSim | 2025.2 | Behavioral simulation |
| Verilog HDL | IEEE 1364-2001 | RTL design language |
| Basys3 FPGA | Artix-7 XC7A35T | Hardware implementation |
| Digilent Basys3 XDC | — | Pin constraint file |

---

##  Project Structure

```
motor-control-ip/
│
├── src/
│   ├── motor_control_top.v     # Top-level module
│   ├── sync_block.v            # 2-FF input synchronizer
│   ├── register_bank.v         # Configuration register bank
│   ├── protection_unit.v       # Fault protection logic
│   ├── control_fsm.v           # IDLE/RUN/FAULT state machine
│   ├── pwm_engine.v            # PWM engine wrapper
│   ├── pwm_counter.v           # Up-counter with wrap
│   ├── compare_logic.v         # Combinational duty compare
│   └── deadtime_block.v        # Deadtime insertion logic
│
├── tb/
│   └── motor_control_top_tb.v  # Complete testbench (50us)
│
├── constraints/
│   └── basys3.xdc              # Basys3 pin constraints
│
├── docs/
│   ├── waveform_full.png       # Simulation waveform screenshot
│   └── board_demo.jpg          # FPGA board photo
│
└── README.md
```

---

##  Key Design Decisions

**Why a soft-start ramp?**
Sudden full-duty PWM causes large inrush current in motor windings. The ramp increments duty by 1 count per clock cycle, giving a controlled acceleration profile.

**Why registered FSM outputs?**
Combinational outputs from a Mealy FSM produce glitches during state transitions. Registering all outputs (`pwm_enable`, `fault_flag`) in the clocked always block eliminates glitches that could falsely trigger protection hardware.

**Why 20-bit multiply?**
`sw[7:0]` (8-bit) × `freq_in` (12-bit) requires 20 bits to hold the full product. Verilog silently truncates to the wider operand width (12 bits) without a warning, causing wrong duty values. Explicit width extension with `{12'b0, sw[7:0]}` forces correct 20-bit arithmetic.

**Why 2-FF synchronizers?**
Button inputs are asynchronous to the 100 MHz clock domain. Without synchronization, setup/hold violations cause metastability — a flip-flop output gets stuck between 0 and 1 indefinitely. Two cascaded FFs reduce metastability probability to effectively zero.

---

##  License

This project is open source under the [MIT License](LICENSE).

---

*Built with Verilog HDL on Xilinx Vivado 2025.2 — Basys3 Artix-7 FPGA*
