# MicroPython for the RV32IMF system on the iCESugar-Pro (runs from the SDRAM).
#
#   make MICROPY_TOP=/path/to/micropython      (the MicroPython source, v1.24.1: git clone --depth 1 --branch v1.24.1
#                                               https://github.com/micropython/micropython)
# builds build/firmware.elf, build/firmware.bin and build/mpy.img (the image with the header the boot ROM checks).
# Toolchain: clang + ld.lld with the RISC-V target, Python 3. No C library is needed (include/ has the few headers).

MICROPY_TOP ?= ../../micropython-src
include $(MICROPY_TOP)/py/mkenv.mk
QSTR_DEFS = qstrdefsport.h
MICROPY_ROM_TEXT_COMPRESSION = 0           # with clang it makes the code much bigger
include $(TOP)/py/py.mk

CC = clang
LD = ld.lld
SIZE = llvm-size
OBJCOPY = llvm-objcopy
ARCH = --target=riscv32-unknown-elf -march=rv32imf -mabi=ilp32f -mno-relax
AS = clang $(ARCH) -c
INC += -I. -Iinclude -I$(TOP) -I$(BUILD)
CFLAGS += $(INC) $(ARCH) -Wall -std=c99 -ffreestanding -nostdlib -fno-common -Oz -DNDEBUG -fdata-sections -ffunction-sections
CFLAGS += -Wno-unknown-warning-option -Wno-gnu-variable-sized-type-not-at-end -Wno-unused-but-set-variable
CSUPEROPT = -Oz
LDFLAGS += -T link.ld --gc-sections -Map=$(BUILD)/firmware.map

SRC_C = main.c uart_core.c modboard.c modrv.c libextra.c \
	shared/libc/printf.c shared/libc/string0.c shared/libc/__errno.c \
	shared/readline/readline.c shared/runtime/pyexec.c shared/runtime/stdout_helpers.c \
	shared/runtime/gchelper_native.c
SRC_S = start.S
SRC_S_SHARED = shared/runtime/gchelper_rv32i.s
QSTR_GLOBAL_DEPENDENCIES += $(BUILD)/lab_py.h
SRC_QSTR += main.c modboard.c modrv.c shared/readline/readline.c shared/runtime/pyexec.c

SRC_C += $(addprefix lib/libm/, math.c fmodf.c nearbyintf.c ef_sqrt.c kf_rem_pio2.c kf_sin.c kf_cos.c kf_tan.c \
	ef_rem_pio2.c sf_sin.c sf_cos.c sf_tan.c sf_frexp.c sf_modf.c sf_ldexp.c asinfacosf.c atanf.c atan2f.c roundf.c \
	acoshf.c asinhf.c atanhf.c log1pf.c sf_erf.c wf_lgamma.c wf_tgamma.c erf_lgamma.c)

OBJ += $(PY_CORE_O)
OBJ += $(addprefix $(BUILD)/, $(SRC_C:.c=.o))
OBJ += $(addprefix $(BUILD)/, $(SRC_S:.S=.o))
OBJ += $(addprefix $(BUILD)/, $(SRC_S_SHARED:.s=.o))

all: $(BUILD)/mpy.img

# lab.py and asm.py, compiled to MicroPython bytecode on the PC (mpy-cross, from the same MicroPython source: build it
# once with "make -C $(MICROPY_TOP)/mpy-cross"), kept in the image as C arrays: "import lab" loads the bytecode at once
MPY_CROSS ?= $(TOP)/mpy-cross/build/mpy-cross
$(BUILD)/%.mpy: %.py
	$(MKDIR) -p $(BUILD)
	$(MPY_CROSS) -o $@ $<
$(BUILD)/lab_py.h: $(BUILD)/lab.mpy $(BUILD)/asm.mpy ../tools/pystr.py
	python3 ../tools/pystr.py $@ lab_mpy=$(BUILD)/lab.mpy asm_mpy=$(BUILD)/asm.mpy
$(BUILD)/main.o: $(BUILD)/lab_py.h

$(BUILD)/firmware.elf: $(OBJ)
	$(ECHO) "LINK $@"
	$(Q)$(LD) $(LDFLAGS) -o $@ $^
	$(Q)$(SIZE) $@

$(BUILD)/firmware.bin: $(BUILD)/firmware.elf
	$(Q)$(OBJCOPY) -O binary -j .text -j .rodata -j .data $< $@

$(BUILD)/mpy.img: $(BUILD)/firmware.bin
	python3 ../tools/mkimage.py $< $@

include $(TOP)/py/mkrules.mk
