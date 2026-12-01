TOP = jtag_test
SRC = jtag_test.sv
CCF = jtag_constraints.ccf
SDC = jtag_timing_constraints.sdc

all:
	mkdir -p build
	yosys -p "read_verilog -sv $(SRC); synth_gatemate -top $(TOP) -luttree -nomx8 -json build/$(TOP).json"
	nextpnr-himbaechel --device CCGM1A1 --json build/$(TOP).json -o ccf=$(CCF) --sdc $(SDC) -o out=build/$(TOP)_00.txt
	gmpack build/$(TOP)_00.txt build/$(TOP).bit

prog:
	openFPGALoader -b gatemate_evb_jtag build/$(TOP).bit

clean:
	rm -rf build Impl Logs Synth