# Build the FreeRTOS system (RV32IMF 5-stage core + timer interrupt, SHT40 on I2C, SX1278 LoRa on SPI) for the iCESugar-Pro with the open-source flow:
#   firmware (clang, FreeRTOS) -> Chisel -> Verilog with the firmware in the RAM (sbt) -> Yosys (synthesis)
#   -> nextpnr-ecp5 (place and route) -> ecppack (bitstream)
#
#   make            build build/IceSugarProTop.bit (rebuilds the firmware and the Verilog first when needed)
#   make prog       program over USB: copy the .bit onto the iCELink drive (set ICELINK=/path/to/drive),
#                   or use: icesprog build/IceSugarProTop.bit
#   make report     show resource use and the maximum frequency from the last run
#   make clean
#
# Tools: Yosys, nextpnr-ecp5, ecppack (e.g. the YosysHQ oss-cad-suite), Java and sbt for the Chisel step.
# YOWASP=1 uses the yowasp-yosys / yowasp-nextpnr-ecp5 / yowasp-ecppack Python packages instead.

TOP     := IceSugarProTop
BUILD   := build
ICELINK ?= /media/$(USER)/iCELink
SEED    ?= 6          # nextpnr placement seed: the timing margin depends on it (seed 6: 27.20 MHz)

ifeq ($(YOWASP),1)
YOSYS    := yowasp-yosys
NEXTPNR  := yowasp-nextpnr-ecp5
ECPPACK  := yowasp-ecppack
else
YOSYS    := yosys
NEXTPNR  := nextpnr-ecp5
ECPPACK  := ecppack
endif

.PHONY: all verilog prog report clean
all: $(BUILD)/$(TOP).bit

SCALA    := $(shell find ../src/main/scala -name '*.scala')
FIRMWARE := ../firmware/freertos.hex
FWSRC    := $(shell find ../firmware -name '*.c' -o -name '*.h' -o -name '*.S' -o -name '*.ld')

$(FIRMWARE): $(FWSRC)
	$(MAKE) -C ../firmware

$(BUILD)/$(TOP).v: $(SCALA) $(FIRMWARE)
	cd .. && sbt "runMain rv32i.EmitFpga"
verilog: $(BUILD)/$(TOP).v

$(BUILD)/$(TOP).json: $(BUILD)/$(TOP).v pll25to12p5.v
	$(YOSYS) -q -l $(BUILD)/yosys.log -p "read_verilog $< pll25to12p5.v; synth_ecp5 -top $(TOP) -json $@"

$(BUILD)/$(TOP).config: $(BUILD)/$(TOP).json icesugar_pro.lpf
	$(NEXTPNR) --25k --package CABGA256 --speed 6 --seed $(SEED) --json $< --lpf icesugar_pro.lpf --textcfg $@ \
	  --log $(BUILD)/nextpnr.log   # clk_i is 25 MHz (lpf): the system clock

$(BUILD)/$(TOP).bit: $(BUILD)/$(TOP).config
	$(ECPPACK) --compress $< $@

prog: $(BUILD)/$(TOP).bit
	cp $< $(ICELINK)/ && sync && echo "copied to $(ICELINK): the iCELink programs the FPGA in a few seconds"

report:
	@grep -A30 "Device utilisation" $(BUILD)/nextpnr.log | head -30
	@grep "Max frequency" $(BUILD)/nextpnr.log | tail -2

clean:
	rm -rf $(BUILD)/*.json $(BUILD)/*.config $(BUILD)/*.bit $(BUILD)/*.log
