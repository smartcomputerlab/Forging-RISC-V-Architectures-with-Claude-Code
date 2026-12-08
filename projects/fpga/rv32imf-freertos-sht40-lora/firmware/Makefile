# FreeRTOS firmware for the RV32IMF system on the iCESugar-Pro.
#
#   make            build freertos.elf, freertos.hex (one 32-bit word per line, loaded into the FPGA's RAM) and
#                   freertos.lst (disassembly)
#   make clean
#
# Toolchain: clang + ld.lld (LLVM 14 or newer, with the RISC-V target; Ubuntu: sudo apt install clang lld llvm),
# or a GNU RISC-V toolchain: make GCC=1 (riscv64-unknown-elf-gcc, any multilib with rv32imf/ilp32f).

K := FreeRTOS-Kernel
P := $(K)/portable/GCC/RISC-V

ifeq ($(GCC),1)
CROSS   ?= riscv64-unknown-elf-
CC      := $(CROSS)gcc
OBJCOPY := $(CROSS)objcopy
OBJDUMP := $(CROSS)objdump
ARCH    := -march=rv32imf_zicsr -mabi=ilp32f
LDFLAGS := -nostdlib -nostartfiles -Wl,--gc-sections -T link.ld
else
CC      := clang
OBJCOPY := llvm-objcopy
OBJDUMP := llvm-objdump
ARCH    := --target=riscv32-unknown-elf -march=rv32imf -mabi=ilp32f -mno-relax
LDFLAGS := -nostdlib -fuse-ld=lld -Wl,--gc-sections -T link.ld
endif

CFLAGS  := $(ARCH) -Os -g -ffp-contract=off -ffreestanding -fno-common -ffunction-sections -fdata-sections -Wall \
           -I. -Iinclude -I$(K)/include -I$(P) -I$(P)/chip_specific_extensions/RISCV_MTIME_CLINT_rv32f
SRCS    := start.S main.c lib.c $(K)/tasks.c $(K)/list.c $(K)/queue.c $(K)/portable/MemMang/heap_4.c \
           $(P)/port.c $(P)/portASM.S

.PHONY: all clean
all: freertos.hex freertos.lst freertos_nolcd.hex

# the same firmware without LCD drawing (prvLcdStart and prvRedraw return at once) and with a 20 times shorter I2C bit
# time: only for FpgaFreeRtosSpec, which reads the sensor on the simulated hardware (drawing one screen takes 0.8
# million clock cycles there)
freertos_nolcd.elf: $(SRCS) FreeRTOSConfig.h link.ld
	$(CC) $(CFLAGS) -DNO_LCD -DI2C_HALF=25u -DI2C_HOLD=5u $(LDFLAGS) -o $@ $(SRCS)

freertos_nolcd.hex: freertos_nolcd.elf
	$(OBJCOPY) -O binary $< freertos_nolcd.bin
	python3 tohex.py freertos_nolcd.bin $@

freertos.elf: $(SRCS) FreeRTOSConfig.h link.ld
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(SRCS)

freertos.bin: freertos.elf
	$(OBJCOPY) -O binary $< $@

freertos.hex: freertos.bin
	python3 tohex.py $< $@

freertos.lst: freertos.elf
	$(OBJDUMP) -d -S $< > $@

clean:
	rm -f freertos.elf freertos.bin freertos.hex freertos.lst freertos_nolcd.*
