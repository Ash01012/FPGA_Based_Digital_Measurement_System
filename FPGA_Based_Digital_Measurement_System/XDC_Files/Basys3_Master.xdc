## =========================================
## BASYS 3 - FPGA MEASUREMENT SYSTEM
## =========================================

## 1. SYSTEM CLOCK - 100 MHz
set_property -dict { PACKAGE_PIN W5 IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]


## 2. RESET - CENTRE PUSH BUTTON
set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports reset]


## 3. XADC - VAUX CHANNEL 6
## XA1_P = J3
## XA1_N = K3

set_property -dict { PACKAGE_PIN J3 IOSTANDARD LVCMOS33 } [get_ports vauxp6]
set_property -dict { PACKAGE_PIN K3 IOSTANDARD LVCMOS33 } [get_ports vauxn6]


## 4. UART TRANSMIT - FPGA TO LAPTOP
## USB-RS232 TX = A18

set_property -dict { PACKAGE_PIN A18 IOSTANDARD LVCMOS33 } [get_ports uart_tx]