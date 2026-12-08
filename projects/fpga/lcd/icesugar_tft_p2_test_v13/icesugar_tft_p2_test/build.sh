#!/usr/bin/env bash
set -euo pipefail
CLOCK_PIN="${CLOCK_PIN:-P6}"
ECP5_DEVICE="${ECP5_DEVICE:-25k}"
ECP5_PACKAGE="${ECP5_PACKAGE:-CABGA256}"
command -v yosys >/dev/null
command -v nextpnr-ecp5 >/dev/null
command -v ecppack >/dev/null
printf 'LOCATE COMP "clk_25m" SITE "%s";\nIOBUF PORT "clk_25m" IO_TYPE=LVCMOS33;\n' "$CLOCK_PIN" > clock.lpf
cat tft_p2.lpf clock.lpf > combined.lpf
yosys -p 'read_verilog -sv tft_spi_test.v; synth_ecp5 -top tft_spi_test -json tft_spi_test.json'
nextpnr-ecp5 --"${ECP5_DEVICE}" --package "${ECP5_PACKAGE}" --json tft_spi_test.json --lpf combined.lpf --textcfg tft_spi_test.config --freq 25
ecppack tft_spi_test.config tft_spi_test.bit
echo 'Created tft_spi_test.bit; do NOT program until pinout is physically verified.'
