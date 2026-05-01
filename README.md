# Team Name: WIZARD

# 3‑Phase Motor Control IP Core (Verilog) — PWM + Deadtime + Protection 

A fully synthesizable **3‑phase PWM Motor Control IP** written in **Verilog HDL**, built as a hackathon MVP for industrial/automotive motor-drive subsystems. The core generates complementary PWM for phases **A/B/C**, adds **deadtime** to prevent shoot‑through, and includes **hardware protection** (**overcurrent** + **emergency stop**) that safely gates PWM OFF and raises a fault.

---

## Outputs
This IP produces **six PWM gate‑drive signals** suitable for a 3‑phase inverter (via external gate drivers):

- Phase A: `pwm_a_high`, `pwm_a_low`  
- Phase B: `pwm_b_high`, `pwm_b_low`  
- Phase C: `pwm_c_high`, `pwm_c_low`

**Expected behavior**
- **Complementary switching** per phase (high/low outputs are never ON at the same time).
- **Deadtime insertion** between transitions to prevent shoot‑through in half‑bridge power stages.
- **Fault response**: on `overcurrent` or `emergency_stop`, PWM is **immediately disabled** and `fault_flag` indicates FAULT state.

---

## Why this is useful in the real world
Real motor drives (BLDC/PMSM/AC) require **deterministic PWM timing** plus **hard safety gating**:
- Deadtime prevents destructive cross‑conduction in MOSFET/IGBT inverter legs.
- Hardware fault handling is faster and more reliable than software-only protection.
- This IP is a clean base to extend toward **closed-loop control** (current/speed loops, FOC) and **standard register buses** (AXI‑Lite/APB).

---

## FPGA Hardware Demo (Video)
A short hardware demo video (FPGA run) is available here:

- **FPGA Demo Folder (Google Drive):** https://drive.google.com/drive/folders/13KKaeJRcdZNS7lTbdTgg7lg7CIwy7mvR?usp=sharing

**What to look for in the demo:** PWM activity on outputs/LEDs during RUN, and immediate PWM shutdown + fault indication when emergency stop or overcurrent is triggered.

---

## Architecture (Control Path vs Data Path)
The design is split into a **Control Path** (safety + enable sequencing) and a **Data Path** (PWM generation).

![Control vs Data Path](Images/Control_Path_vs_Data_Path.png)

**What this diagram conveys:** The Control Path decides *when PWM is allowed to run* (start/stop/fault), while the Data Path generates the actual phase PWM waveforms when enabled. This separation keeps safety logic simple, testable, and independent from the PWM timing chain.

---

## Control Path (Synchronization + Protection + FSM)
The Control Path ensures asynchronous inputs are safe, faults are handled deterministically, and PWM enable is glitch‑free.

![Control Path](Images/Control_Path.png)

**What this diagram conveys:** External signals (buttons/fault inputs) are synchronized to the clock domain, protection logic raises `fault_detect`, and the FSM transitions `IDLE → RUN → FAULT`. The output `pwm_enable` is only asserted in RUN and is deasserted immediately on a detected fault.

---

## Data Path (Registering + PWM Engine + Deadtime)
The Data Path converts configuration (duty/freq/deadtime) into three complementary PWM phase pairs.

![Data Path](Images/Data_Path.png)

**What this diagram conveys:** Config registers feed a PWM engine that counts up to a programmable period, compares the counter against duty reference for each phase, and then applies deadtime logic to create safe complementary high/low outputs.

---

## FPGA Proof (Vivado Artifacts)
These screenshots provide implementation proof (synthesis/implementation completion and quality metrics).

### Design Runs
![Design Runs](Images/design_runs.png)

**What this shows:** The project successfully completes synthesis and implementation, indicating the RTL is valid and implementable on FPGA.

### Timing Report
![Timing Report](Images/Timing_report.png)

**What this shows:** Setup/hold timing margins (WNS/WHS) that demonstrate the design meets timing at the chosen clock constraints.

### Power Report
![Power Report](Images/power_report.png)

**What this shows:** Estimated on‑chip power for the implemented design; useful for validating feasibility in resource/power constrained FPGA targets.

---

## Simulation / Verification (Waveform)
A testbench is included to validate start, PWM behavior, duty/frequency updates, and fault response.

![Testbench Waveform](Images/Testbench%20Waveform.png)

**What this shows:** The waveform should clearly demonstrate (1) PWM outputs toggling when enabled, (2) complementary behavior with deadtime, and (3) PWM being forced OFF when `overcurrent` or `emergency_stop` is asserted.

---

## Top Module
- **Top:** `motor_control_top`
- **RTL:** `Codes/Motor_Control_Top`
- **Parameter:** `WIDTH` (default: `12`)

### Main Inputs (demo-style)
- `clk`, `rst`
- `start`, `emergency_stop`, `overcurrent`
- `sw[7:0]` (demo controls)

### Debug Outputs (helpful on FPGA LEDs)
- `system_on` → start latched / system running
- `pwm_debug` → PWM enable after safety gating
- `fault_debug` → raw fault detect (protection layer)
- `fault_flag` → FSM fault indication

---

## Demo Controls (from RTL integration)
- `sw[7:0]` sets the **duty command** (mapped into a duty target)
- `sw[11]` selects **PWM frequency preset** (demo mode)
- Includes **safe‑start duty ramp** (smoothly approaches the target duty to reduce sudden current/torque steps).

---

## Repository Structure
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
  basys3_constraints.xdc
Images/
  Control_Path.png
  Control_Path_vs_Data_Path.png
  Data_Path.png
  Testbench Waveform.png
  Timing_report.png
  design_runs.png
  power_report.png
Testbench
```

> Note: Some RTL modules may intentionally have **no `.v` extension**. They are still Verilog modules and compile correctly when explicitly included.

---

## Replicating the Simulation (VS Code + Icarus Verilog + GTKWave)

This simulation flow was tested using **Visual Studio Code (VS Code)** with **Icarus Verilog** for compilation/simulation and **GTKWave** for waveform viewing. The output waveform is generated as a **VCD file** and opened in **GTKWave**.

### Step 1 — Create a single RTL file (`main.v`)
The RTL is split across multiple modules under `Codes/` (some may not have a `.v` extension). To make the run reproducible:

1. Create a new file named **`main.v`** in your working directory (VS Code).
2. Copy/paste **all Verilog modules** from the repository’s `Codes/` folder into `main.v`, including:
   - `Codes/Motor_Control_Top`
   - `Codes/Control_path/*`
   - `Codes/Data_path/*`
   - `Codes/Data_path/Sub_Modules/*`

> Tip: If compilation complains about missing definitions, paste lower-level modules first and `motor_control_top` last.

### Step 2 — Create the testbench file (`tb.v`)
1. Create a new file named **`tb.v`** in the same directory.
2. **MANDATORY:** Add this as the **very first line** of `tb.v`:
   ```verilog
   `include "main.v"
   ```
   This is required so the testbench can “see” all RTL module definitions.

   If you rename `main.v` to something else (example: `rtl_all.v`), you must update the include line to match:
   ```verilog
   `include "rtl_all.v"
   ```
   If you don’t do this, Icarus Verilog will fail with errors like **“Unknown module type …”** / **“module not found”**.
3. Copy the **testbench content** from the repository’s `Testbench` file into `tb.v` (below the include line).
4. Ensure VCD dumping is enabled in the testbench, for example:
   - `$dumpfile("motor_control_tb.vcd");`
   - `$dumpvars(0, motor_control_tb);`

### Step 3 — Compile + Run + View Waveforms (VS Code Terminal)
Open the VS Code terminal (`Terminal → New Terminal`) and run the following commands **in order**:

```sh
iverilog -o tb.vvp tb.v main.v
vvp tb.vvp
gtkwave motor_control_tb.vcd
```

### Video Walkthrough (Simulation + Waveform View)
You can also follow the video steps here:
- https://drive.google.com/drive/folders/13KKaeJRcdZNS7lTbdTgg7lg7CIwy7mvR?usp=sharing

---

## ASIC / PD Flow Plan (Next Phase — Open‑Source SKY130)

Current status: RTL verified + FPGA demo done.  
If we qualify for tapeout, we will take the same Verilog and run an open‑source ASIC flow on SKY130.

**Plan**
- Make a clean ASIC top wrapper + pin list and add clock constraints (SDC)
- Synthesize RTL to a gate‑level netlist
- Run PD: floorplan → placement → CTS → routing
- Run checks: timing (STA) + DRC + LVS, iterate until clean

**Deliverables**
- Final GDS, gate‑level netlist, and summary reports (timing + DRC/LVS clean logs)

---

## Future Roadmap (Motor Control IP — planned enhancements)

These are planned improvements after the current MVP (not implemented yet):

- **Sensorless control strategy:** implement back‑EMF based position/speed estimation by adding an estimator/observer block and validating in simulation.
- **Torque estimation algorithm:** compute torque using a simple motor model (from current/speed signals) and expose it via debug/register output.
- **Closed‑loop control architecture:** add PI control (feedback loop) that updates PWM duty automatically to regulate speed/torque.
- **Fault detection and handling:** extend faults (more types), add fault latch + fault codes, and implement safe clear/restart logic.

---

## License
MIT (see `LICENSE` if present in this repository).
