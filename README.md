# 3‑Phase Motor Control IP Core (Verilog) — PWM + Deadtime + Protection (FPGA‑Demo Ready)

A fully synthesizable **3‑phase PWM Motor Control IP** written in **Verilog HDL**, built as a hackathon MVP for industrial/automotive motor-drive subsystems. The core generates complementary PWM for phases **A/B/C**, adds **deadtime** to prevent shoot‑through, and includes **hardware protection** (overcurrent + emergency stop) that safely gates PWM OFF and raises a fault.

---

## What you get (Outputs)
This IP produces **six PWM gate-drive signals** suitable for driving a 3‑phase inverter stage (through external gate drivers):

- `pwm_a_high`, `pwm_a_low`
- `pwm_b_high`, `pwm_b_low`
- `pwm_c_high`, `pwm_c_low`

**Key behavior**
- **Complementary switching** per phase (high/low never overlap)
- **Deadtime insertion** between high↔low transitions to avoid shoot‑through
- **Fault response**: on `overcurrent` or `emergency_stop`, PWM is **immediately disabled** and `fault_flag` is asserted (with debug visibility)

---

## Why this is useful in the real world
Motor inverters (BLDC/PMSM/AC drives) need **precise PWM timing** and **strict safety behavior**:
- **Deadtime** is essential to protect power MOSFET/IGBT legs from cross‑conduction.
- **Fast fault gating** (e-stop/overcurrent) is a core safety requirement in industrial and automotive systems.
- A hardware IP approach gives **deterministic timing**, low CPU load, and is a strong base for future additions (bus interface, current loops, FOC, etc.).

---

## Architecture (at a glance)
The design is organized into a **Control Path** (enable + safety) and a **Data Path** (PWM generation):

- **Control Path**
  - `sync_block`: 2‑FF synchronizers for async inputs (`start`, `emergency_stop`, `overcurrent`)
  - `protection_unit`: detects/latched faults
  - `control_fsm`: `IDLE → RUN → FAULT` state machine
  - PWM is gated via: `pwm_enable = pwm_enable_fsm & ~fault_detect`

- **Data Path**
  - `register_bank`: holds duty/freq/deadtime/control
  - `pwm_engine`: counter + compare + deadtime blocks (three phases)

---

## Diagrams / Proof (Images)
These images help reviewers understand the design quickly:

### Control vs Data Path Overview
![Control vs Data Path](Images/Control_Path_vs_Data_Path.jpeg)

### Data Path — PWM Generation Chain
![Data Path](Images/data_path.jpeg)

### Control Path — FSM + Protection
![Control Path](Images/control_path.jpeg)

> Tip: Keep these images updated when you modify the RTL—reviewers will trust the repo more.

---

## Top Module
- **Top:** `motor_control_top`
- **RTL:** `Codes/Motor_Control_Top`
- **Parameter:** `WIDTH` (default: `12`)

### Main Inputs (demo-style)
- `clk`, `rst`
- `start`, `emergency_stop`, `overcurrent`
- `sw[15:0]` (demo controls)

### Debug Outputs (helpful on FPGA LEDs)
- `system_on`  → start latched / system running
- `pwm_debug`  → PWM enable after safety gating
- `fault_debug` → raw fault detect (protection layer)
- `fault_flag` → FSM fault indication

---

## Demo Controls (from RTL)
From the current top-level integration:
- `sw[7:0]` sets the **duty command** (mapped into a duty target)
- `sw[11]` selects **PWM frequency preset** (demo mode)
- `sw[14]` selects **deadtime preset**

Also included:
- **Safe-start duty ramp**: duty smoothly moves toward the target instead of stepping (reduces sudden torque/current surges in real motor systems).

---

## Repository Layout
```
Codes/
  Motor_Control_Top
  Control_path/
    Control_Fsm
    Protection_Unit
    Sync_Block
  Data_path/
    PWM_Engine
    Register_Bank
    Sub_Modules/
      Compare_Logic
      Deadtime_Block
      PWM_Counter
Constraints_Files/
Images/
Testbench
README.md
```

> Note: Some files may intentionally have **no `.v` extension** (still valid Verilog modules when compiled explicitly).

---

## Quick Simulation (Icarus Verilog)
> You may need to list files explicitly depending on extensions and folder structure.

```sh
iverilog -g2012 -o sim.out \
  Codes/Motor_Control_Top \
  Codes/Control_path/* \
  Codes/Data_path/* \
  Codes/Data_path/Sub_Modules/* \
  Testbench

vvp sim.out
# If VCD dumping is enabled in the testbench:
# gtkwave *.vcd
```

---

## Roadmap (nice next steps)
- Add a standard register interface (**AXI‑Lite / APB / Wishbone**) instead of demo switches
- Add sticky fault codes + explicit fault clear sequencing
- Add motor-control algorithms (current loop / speed loop / FOC) on top of this timing + safety base

---

## License
MIT (see `LICENSE` if present in this repository).
