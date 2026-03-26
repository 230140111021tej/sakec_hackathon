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
  - Data_Path : Contains datapath modules. 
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

## Architecture of Data_path vs Control_path
<img width="1228" height="868" alt="Control_Path vs Data_Path" src="https://github.com/user-attachments/assets/f1f1edf9-133d-4919-85e3-88c97551ec86" />

## Flowchart of Control_path
<img width="987" height="701" alt="Control_Path" src="https://github.com/user-attachments/assets/5e1cc413-4fc0-47c3-bf53-3f1ca77ae00e" />

## Flowchart of Data_path
<img width="1237" height="868" alt="Data_Path" src="https://github.com/user-attachments/assets/e605b477-2fc6-4394-b443-ce34505aefc1" />

##  FPGA Implementation Proof (Vivado)

### Design Runs (Synthesis + Implementation complete)
![Design Runs](Images/design_runs.png)

### Timing Summary
![Timing Report](Images/Timing_report.png)

### Power Summary
![Power Report](Images/Power_report.png)
