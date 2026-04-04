
# CLOCK (100 MHz)

set_property PACKAGE_PIN W5      [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000      [get_ports clk]


# SWITCHES sw[15:0]
# sw[7:0]  = duty cycle control
# sw[11]   = demo mode (freq 500→3000)
# sw[14]   = deadtime select

set_property PACKAGE_PIN V17     [get_ports {sw[0]}]
set_property PACKAGE_PIN V16     [get_ports {sw[1]}]
set_property PACKAGE_PIN W16     [get_ports {sw[2]}]
set_property PACKAGE_PIN W17     [get_ports {sw[3]}]
set_property PACKAGE_PIN W15     [get_ports {sw[4]}]
set_property PACKAGE_PIN V15     [get_ports {sw[5]}]
set_property PACKAGE_PIN W14     [get_ports {sw[6]}]
set_property PACKAGE_PIN W13     [get_ports {sw[7]}]
set_property PACKAGE_PIN V2      [get_ports {sw[8]}]
set_property PACKAGE_PIN T3      [get_ports {sw[9]}]
set_property PACKAGE_PIN T2      [get_ports {sw[10]}]
set_property PACKAGE_PIN R3      [get_ports {sw[11]}]
set_property PACKAGE_PIN W2      [get_ports {sw[12]}]
set_property PACKAGE_PIN U1      [get_ports {sw[13]}]
set_property PACKAGE_PIN T1      [get_ports {sw[14]}]
set_property PACKAGE_PIN R2      [get_ports {sw[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[*]}]


# BUTTONS - Basys3 active HIGH
# BTNC=rst  BTNU=start
# BTNL=emergency_stop  BTNR=overcurrent

set_property PACKAGE_PIN U18     [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]

set_property PACKAGE_PIN T18     [get_ports start]
set_property IOSTANDARD LVCMOS33 [get_ports start]

set_property PACKAGE_PIN W19     [get_ports emergency_stop]
set_property IOSTANDARD LVCMOS33 [get_ports emergency_stop]

set_property PACKAGE_PIN T17     [get_ports overcurrent]
set_property IOSTANDARD LVCMOS33 [get_ports overcurrent]


# LEDs - Basys3 LD0..LD15
# LD0  = fault_flag    (U16)
# LD1  = pwm_a_high    (E19) ← fixed
# LD2  = pwm_a_low     (U19)
# LD3  = pwm_b_high    (V19)
# LD4  = pwm_b_low     (W18)
# LD5  = pwm_c_high    (U15)
# LD6  = pwm_c_low     (U14)
# LD7  = system_on     (V14) ← fixed
# LD8  = pwm_debug     (V13) ← fixed
# LD9  = fault_debug   (V3)  ← fixed

set_property PACKAGE_PIN U16     [get_ports fault_flag]
set_property IOSTANDARD LVCMOS33 [get_ports fault_flag]

set_property PACKAGE_PIN E19     [get_ports pwm_a_high]
set_property IOSTANDARD LVCMOS33 [get_ports pwm_a_high]

set_property PACKAGE_PIN U19     [get_ports pwm_a_low]
set_property IOSTANDARD LVCMOS33 [get_ports pwm_a_low]

set_property PACKAGE_PIN V19     [get_ports pwm_b_high]
set_property IOSTANDARD LVCMOS33 [get_ports pwm_b_high]

set_property PACKAGE_PIN W18     [get_ports pwm_b_low]
set_property IOSTANDARD LVCMOS33 [get_ports pwm_b_low]

set_property PACKAGE_PIN U15     [get_ports pwm_c_high]
set_property IOSTANDARD LVCMOS33 [get_ports pwm_c_high]

set_property PACKAGE_PIN U14     [get_ports pwm_c_low]
set_property IOSTANDARD LVCMOS33 [get_ports pwm_c_low]

set_property PACKAGE_PIN V14     [get_ports system_on]
set_property IOSTANDARD LVCMOS33 [get_ports system_on]

set_property PACKAGE_PIN V13     [get_ports pwm_debug]
set_property IOSTANDARD LVCMOS33 [get_ports pwm_debug]

set_property PACKAGE_PIN V3      [get_ports fault_debug]
set_property IOSTANDARD LVCMOS33 [get_ports fault_debug]
