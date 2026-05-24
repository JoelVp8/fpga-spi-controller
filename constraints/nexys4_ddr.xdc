# Nexys4 DDR - SPI Master Constraints
# System clock: 100 MHz

set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

# Reset (active low) - CPU_RESET button
set_property PACKAGE_PIN C12 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]

# Start trigger - BTN0
set_property PACKAGE_PIN N17 [get_ports start]
set_property IOSTANDARD LVCMOS33 [get_ports start]

# SPI signals - PMOD JA
set_property PACKAGE_PIN C17 [get_ports o_cs_n]
set_property PACKAGE_PIN D18 [get_ports o_mosi]
set_property PACKAGE_PIN E18 [get_ports i_miso]
set_property PACKAGE_PIN G17 [get_ports o_sclk]
set_property IOSTANDARD LVCMOS33 [get_ports {o_cs_n o_mosi i_miso o_sclk}]

# Status LEDs
set_property PACKAGE_PIN H17 [get_ports busy]
set_property PACKAGE_PIN K15 [get_ports done]
set_property IOSTANDARD LVCMOS33 [get_ports {busy done}]

# False path on async inputs
set_false_path -from [get_ports {rst_n start i_miso}]
