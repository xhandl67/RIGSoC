create_clock -name IO_CLK_0 -period 100 [get_ports IO_CLK]
create_clock -name jtag_clk_0 -period 10000 [get_ports TCK_I]