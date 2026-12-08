# FreeRTOS firmware for the RV32IM system on the iCESugar-Pro.
#
#   make            build freertos.elf, freertos.hex (one 32-bit word per line, loaded into the FPGA's RAM) and
#                   freertos.lst (disassembly)
#   make clean
#
# Toolchain: clang + ld.lld (LLVM 14 or newer, with the RISC-V target; Ubuntu: sudo apt install clang lld llvm),
# or a GNU RISC-V toolchain: make GCC=1 (riscv64-unknown-elf-gcc, any multilib with rv32im/ilp32).

K := FreeRTOS-Kernel
P := $(K)/portable/GCC/RISC-V

ifeq ($(GCC),1)
CROSS   ?= riscv64-unknown-elf-
CC      := $(CROSS)gcc
OBJCOPY := $(CROSS)objcopy
OBJDUMP := $(CROSS)objdump
ARCH    := -march=rv32im_zicsr -mabi=ilp32
LDFLAGS := -nostdlib -nostartfiles -Wl,--gc-sections -T link.ld
else
CC      := clang
OBJCOPY := llvm-objcopy
OBJDUMP := llvm-objdump
ARCH    := --target=riscv32-unknown-elf -march=rv32im -mabi=ilp32 -mno-relax
LDFLAGS := -nostdlib -fuse-ld=lld -Wl,--gc-sections -T link.ld
endif

CFLAGS  := $(ARCH) -Os -g -ffreestanding -fno-common -ffunction-sections -fdata-sections -Wall \
           -I. -Iinclude -I$(K)/include -I$(P) -I$(P)/chip_specific_extensions/RISCV_MTIME_CLINT_no_extensions
SRCS    := start.S main.c lib.c $(K)/tasks.c $(K)/list.c $(K)/queue.c $(K)/portable/MemMang/heap_4.c \
           $(P)/port.c $(P)/portASM.S

.PHONY: all clean
all: freertos.hex freertos.lst

freertos.elf: $(SRCS) FreeRTOSConfig.h link.ld
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(SRCS)

freertos.bin: freertos.elf
	$(OBJCOPY) -O binary $< $@

freertos.hex: freertos.bin
	python3 tohex.py $< $@

freertos.lst: freertos.elf
	$(OBJDUMP) -d -S $< > $@

clean:
	rm -f freertos.elf freertos.bin freertos.hex freertos.lst
