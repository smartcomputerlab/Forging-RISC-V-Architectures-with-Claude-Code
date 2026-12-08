# Build the MicroPython system (RV32IMF 5-stage core with memory waits, SDRAM with caches, boot ROM, SHT40 on I2C,
# PMOD-LCD 0.96 on P3) for the iCESugar-Pro with the open-source flow:
#   boot ROM (clang) -> Chisel -> Verilog with the ROM inside (sbt) -> Yosys -> nextpnr-ecp5 -> ecppack
# and the flash file: the bitstream, padded to 1 MiB, then the MicroPython image (../micropython/build/mpy.img).
#
#   make            build/MpyTop.bit and build/icesugar_pro_micropython.bin (bitstream + MicroPython, for the flash)
#   make prog       copy build/icesugar_pro_micropython.bin onto the iCELink drive (set ICELINK=/path/to/drive)
#   make report     resource use and the maximum frequency of the last run
#   make clean
#
# Tools: Yosys, nextpnr-ecp5 and ecppack (e.g. the oss-cad-suite), Java and sbt, clang/ld.lld (RISC-V), Python 3.
# YOWASP=1 uses the yowasp-yosys / yowasp-nextpnr-ecp5 / yowasp-ecppack Python packages instead.
# MicroPython itself: make -C ../micropython MICROPY_TOP=/path/to/micropython (v1.24.1).

TOP     := MpyTop
BUILD   := build
ICELINK ?= /media/$(USER)/iCELink
SEED    ?= 2          # nextpnr placement seed: the timing margin depends on it (seed 2: 27.16 MHz)
MPY_IMG := ../micropython/build/mpy.img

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
all: $(BUILD)/icesugar_pro_micropython.bin

SCALA := $(shell find ../src/main/scala -name '*.scala')
ROM   := ../boot/boot.hex

$(ROM): ../boot/boot.c ../boot/start.S ../boot/link.ld
	$(MAKE) -C ../boot

$(BUILD)/$(TOP).v: $(SCALA) $(ROM)
	cd .. && sbt "runMain rv32i.EmitMpy"
verilog: $(BUILD)/$(TOP).v

$(BUILD)/$(TOP).json: $(BUILD)/$(TOP).v
	$(YOSYS) -q -l $(BUILD)/yosys.log -p "read_verilog $<; synth_ecp5 -top $(TOP) -json $@"

$(BUILD)/$(TOP).config: $(BUILD)/$(TOP).json icesugar_pro.lpf
	$(NEXTPNR) --25k --package CABGA256 --speed 6 --seed $(SEED) --json $< --lpf icesugar_pro.lpf --textcfg $@ \
	  --log $(BUILD)/nextpnr.log

$(BUILD)/$(TOP).bit: $(BUILD)/$(TOP).config
	$(ECPPACK) --compress $< $@

$(BUILD)/icesugar_pro_micropython.bin: $(BUILD)/$(TOP).bit $(MPY_IMG)
	python3 ../tools/mkimage.py --combine $< $(MPY_IMG) $@

prog: $(BUILD)/icesugar_pro_micropython.bin
	cp $< $(ICELINK)/ && sync && echo "copied to $(ICELINK): the iCELink writes it into the flash"

report:
	@grep -A30 "Device utilisation" $(BUILD)/nextpnr.log | head -30
	@grep "Max frequency" $(BUILD)/nextpnr.log | tail -2

clean:
	rm -f $(BUILD)/*.json $(BUILD)/*.config $(BUILD)/*.bit $(BUILD)/*.log $(BUILD)/*.bin
