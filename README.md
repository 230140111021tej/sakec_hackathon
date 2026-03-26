# Motor Control IP (Hackathon MVP) — 3-Phase PWM + Protection + FPGA Proof

## Description
This project is a motor control IP designed as a hackathon MVP.  
It generates 3-phase PWM signals for motor driving and includes basic protection features.  
The design is implemented using Verilog and tested on FPGA hardware.

## Features
- 3-phase PWM signal generation  
- Control path and datapath design  
- Basic protection mechanisms (like fault handling)  
- FPGA-based implementation and testing  

## Folder Structure
- Codes  
  - Data_Path : Contains datapath modules  
  - Control_Path : Contains control logic modules  
- Images : Contains block diagrams and results  
- Testbench : Simulation test files  
- Constraints_File : FPGA constraint files  

## Files
- datapath.v : Handles data processing and PWM generation  
- controlpath.v : Controls the operation of the system  

## How to Run
1. Open the project in a Verilog simulator (e.g., ModelSim/Xilinx Vivado)  
2. Run the testbench files  
3. Observe PWM outputs and behavior  
4. For hardware, program the FPGA using constraint files  

## Applications
- Motor control systems  
- Embedded systems  
- Industrial automation  

