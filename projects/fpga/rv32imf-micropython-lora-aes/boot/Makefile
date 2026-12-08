# The boot ROM: boot.hex (one 32-bit word per line), read by EmitMpy into the bitstream.
ARCH := --target=riscv32-unknown-elf -march=rv32imf -mabi=ilp32f -mno-relax
all: boot.hex boot_sim.hex
boot.elf: boot.c start.S link.ld
	clang $(ARCH) -Os -ffreestanding -nostdlib -fuse-ld=lld -Wl,--gc-sections -ffunction-sections -T link.ld -o $@ start.S boot.c
	llvm-size $@
boot.hex: boot.elf
	llvm-objcopy -O binary $< boot.bin
	python3 ../tools/tohex.py boot.bin $@
clean:
	rm -f boot.elf boot.bin boot.hex boot_sim.*

# the same with a 1 KiB data test: only for MpySocSpec (the cycle-by-cycle simulation of the whole system)
boot_sim.elf: boot.c start.S link.ld
	clang $(ARCH) -Os -DTEST_WORDS=256u -ffreestanding -nostdlib -fuse-ld=lld -Wl,--gc-sections -ffunction-sections -T link.ld -o $@ start.S boot.c
boot_sim.hex: boot_sim.elf
	llvm-objcopy -O binary $< boot_sim.bin
	python3 ../tools/tohex.py boot_sim.bin $@
