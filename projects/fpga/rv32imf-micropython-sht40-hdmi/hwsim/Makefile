# The whole system as hardware (CXXRTL): boot ROM, SDRAM test, flash copy, MicroPython, at ~50,000 cycles/s.
#   make run                    (FLASH=../fpga/icesugar_pro_micropython.bin CYCLES=40000000)
# Tools: sbt, Yosys (with its CXXRTL runtime headers; YOWASP=1: yowasp-yosys), clang++ or g++.
YOSYS  ?= yosys
CXX    ?= clang++
FLASH  ?= ../fpga/icesugar_pro_micropython.bin
CYCLES ?= 40000000
ifeq ($(YOWASP),1)
YOSYS := yowasp-yosys
endif
ifeq ($(YOWASP),1)
CXXRTL_INC ?= $(shell python3 -c "import yowasp_yosys, os; print(os.path.dirname(yowasp_yosys.__file__))")/share/include/backends/cxxrtl/runtime
else
CXXRTL_INC ?= $(shell $(YOSYS)-config --datdir 2>/dev/null)/include/backends/cxxrtl/runtime
endif

build/soc.v: $(shell find ../src/main/scala -name '*.scala') ../boot/boot.hex
	mkdir -p build && cd .. && sbt "runMain rv32i.EmitSocSim boot/boot.hex hwsim/build/soc.v"
build/soc.cc: build/soc.v
	$(YOSYS) -q -p "read_verilog $<; hierarchy -top MpySoC; proc; flatten; opt -fast; write_cxxrtl $@"
build/hwsim: hwsim.cc build/soc.cc
	$(CXX) -std=c++14 -O1 -w -I $(CXXRTL_INC) -o $@ hwsim.cc
run: build/hwsim
	build/hwsim $(FLASH) $(CYCLES)
clean:
	rm -rf build
.PHONY: run clean
