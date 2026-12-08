#!/bin/sh
# The receiver tested against the real sender firmware in the two-board simulator (rvsim.c).
#   tools/run_tests.sh path/to/sender_icesugar_pro_micropython.bin
# Writes test/scenario.log and the LCD snapshots test/*.ppm. Needs gcc, python3 and the "cryptography" package.
set -e
SENDER=$1; cd "$(dirname "$0")/.."
gcc -O2 -o tools/rvsim tools/rvsim.c -lm
eval "$(python3 tools/mkpkt.py)"                       # WRONGKEY, NAN10, SHORT: packets made on the PC
P1=8bd7dd00d1f2f407d56846052162a9eab94bb6ad782dfa960850b734fff1bd56   # the sender's packet #1 (for the replay)
tools/rvsim -t 100000 -i A "$SENDER" icesugar_pro_lora_receiver.bin \
  -p B:4000:$WRONGKEY -e B:6000:$P1 -s B:6500:test/t_crc.ppm -p B:13000:$P1 -p B:14000:$SHORT -s B:15500:test/t_size.ppm \
  -p B:25000:$NAN10 -s B:26000:test/t_nan.ppm -u A:32000:'\x03' -s B:62500:test/t_late.ppm \
  -u A:66000:'\x04' -s B:68000:test/t_restart.ppm -d B:72000 -s B:75000:test/t_nosx.ppm -D B:80000 \
  -s B:96000:test/t_back.ppm -u B:97000:'\x03' -u B:98000:'print(app.got, app.lost, app.bad, app.last)\r' > test/scenario.log
grep "^B|" test/scenario.log
