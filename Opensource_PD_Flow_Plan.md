## ASIC / PD Flow Plan (Next Phase — Open‑Source SKY130)

Current status: RTL verified + FPGA demo done.  
If we qualify for tapeout, we will take the same Verilog and run an open‑source ASIC flow on SKY130.

**Plan**
- Make a clean ASIC top wrapper + pin list and add clock constraints (SDC)
- Synthesize RTL → gate‑level netlist
- Run PD: floorplan → placement → CTS → routing
- Run checks: timing (STA) + DRC + LVS, iterate until clean

**Deliverables**
- Final GDS, gate‑level netlist, and summary reports (timing + DRC/LVS clean logs)
