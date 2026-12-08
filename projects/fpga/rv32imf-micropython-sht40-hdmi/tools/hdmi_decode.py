#!/usr/bin/env python3
"""Plays the monitor for the RTL simulation (hwsim): reads the TMDS words recorded at each pixel clock
(hwsim/build/hdmi.dump: 3 x 10 bits and the video's own DE/HSYNC/VSYNC, 8 bytes a pixel clock), decodes them as a
DVI receiver does (control symbols -> HSYNC/VSYNC, data words -> 8 bits, using the 9th and 10th bits) and checks:

  - every word is a valid TMDS word (a control symbol in blanking, a data word in the picture)
  - the syncs and the picture decoded from the symbols are the video's own (no word out of step)
  - the timing of 1280 x 720 at 60 Hz (CEA-861): 1650 clocks a line, 750 lines, HSYNC 40 and VSYNC 5 wide, positive,
    the picture 1280 x 720 at the right place
  - the DC balance: the running disparity of each lane stays small
  - the picture is the 320 x 180 framebuffer scaled 4 times (every 4 x 4 block one colour)

then writes the decoded frame as a PNG (1280 x 720) and reads its text (the sensor cards: tools/videomodel.py).

    python3 tools/hdmi_decode.py hwsim/build/hdmi.dump [screen.png]
"""
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import videomodel  # noqa: E402

CTRL = {0x354: 0, 0x0AB: 1, 0x154: 2, 0x2AB: 3}
H_TOTAL, V_TOTAL, H_ACT, V_ACT = 1650, 750, 1280, 720


def decode(w):
    """(True, byte) for a data word, (False, c1c0) for a control symbol"""
    if w in CTRL:
        return False, CTRL[w]
    d0 = (~w & 0xFF) if (w >> 9) & 1 else w & 0xFF
    xor = (w >> 8) & 1
    d = d0 & 1
    for i in range(1, 8):
        b = ((d0 >> i) ^ (d0 >> (i - 1))) & 1
        d |= (b if xor else 1 - b) << i
    return True, d


def main():
    raw = open(sys.argv[1], "rb").read()
    n = len(raw) // 8
    P = []
    recs = struct.iter_unpack("<4H", raw[:8 * n])
    de, hs, vs, rgb = [], [], [], []
    disp = [0, 0, 0]
    maxdisp = [0, 0, 0]
    bad = 0
    mismatch = 0
    started = False
    for k, (b, g, r, flags) in enumerate(recs):
        if flags & 8:                                 # (still in reset)
            continue
        db, vb = decode(b)
        dg, vg = decode(g)
        dr, vr = decode(r)
        if not started:                               # the pipeline's first words: from before the reset ended
            if not (db or dg or dr):
                started = True
            else:
                continue
        if not (db == dg == dr):
            bad += 1
        e = db
        h_sync, v_sync = (False, False) if e else (bool(vb & 1), bool(vb & 2))
        if e != bool(flags & 1) or (not e and (h_sync != bool(flags & 2) or v_sync != bool(flags & 4))):
            mismatch += 1
        if not e and (vg != 0 or vr != 0):
            bad += 1
        for lane, (w, isd) in enumerate(((b, db), (g, dg), (r, dr))):
            if isd:
                disp[lane] += 2 * bin(w).count("1") - 10
                maxdisp[lane] = max(maxdisp[lane], abs(disp[lane]))
            else:
                disp[lane] = 0
        de.append(e)
        hs.append(h_sync)
        vs.append(v_sync)
        rgb.append((vr << 16) | (vg << 8) | vb if e else 0)
    N = len(de)
    print("%d pixel clocks decoded" % N)
    if bad:
        P.append("%d words that are not valid TMDS (or lanes out of step)" % bad)
    if mismatch:
        P.append("%d clocks where the decoded syncs / picture differ from the video's own" % mismatch)
    # timing: HSYNC rising edges, VSYNC rising edge
    hrise = [i for i in range(1, N) if hs[i] and not hs[i - 1]]
    periods = {hrise[i + 1] - hrise[i] for i in range(len(hrise) - 1)}
    widths = set()
    for i in hrise[:-1]:
        w = 0
        while hs[i + w]:
            w += 1
        widths.add(w)
    print("lines: %d HSYNC pulses, period %s clocks, width %s" % (len(hrise), sorted(periods), sorted(widths)))
    if periods != {H_TOTAL} or widths != {40}:
        P.append("HSYNC: period %s, width %s (want 1650, 40)" % (sorted(periods), sorted(widths)))
    vrise = [i for i in range(1, N) if vs[i] and not vs[i - 1]]
    if not vrise:
        P.append("no VSYNC")
        print("\n".join("FAIL: " + p for p in P))
        sys.exit(1)
    v0 = vrise[0]
    vw = 0
    while v0 + vw < N and vs[v0 + vw]:
        vw += 1
    print("VSYNC at clock %d, %d clocks wide (%.1f lines)" % (v0, vw, vw / H_TOTAL))
    if vw != 5 * H_TOTAL:
        P.append("VSYNC %d clocks wide (want 5 lines)" % vw)
    # the frame after this VSYNC: the back porch (20 lines) - the first picture line is 25 lines after VSYNC starts
    top = v0 + (5 + 20) * H_TOTAL
    # the line starts: the picture begins 260 clocks after HSYNC starts (sync 40 + back porch 220)
    first_h = min((h for h in hrise if h >= top - H_TOTAL), default=None)
    if top + V_TOTAL * H_TOTAL > N + 2 * H_TOTAL:
        P.append("the recording ends before a whole frame after VSYNC (%d clocks)" % N)
    frame = []
    starts = [i for i in range(1, N) if de[i] and not de[i - 1] and i >= top - 5]
    lines = starts[:V_ACT]
    if len(lines) < V_ACT:
        P.append("only %d picture lines after VSYNC" % len(lines))
    for s in lines:
        w = 0
        while s + w < N and de[s + w]:
            w += 1
        if w != H_ACT:
            P.append("a picture line of %d clocks" % w)
            break
        frame.append(rgb[s:s + H_ACT])
    if lines:
        h_of = [h for h in hrise if h < lines[0]][-1]
        print("picture: %d lines of %d clocks; the first starts %d clocks after VSYNC begins (%.0f lines), %d after "
              "HSYNC" % (len(frame), H_ACT, lines[0] - v0, (lines[0] - v0) / H_TOTAL, lines[0] - h_of))
        if lines[0] - h_of != 260 or (lines[0] - v0) // H_TOTAL != 25:
            P.append("picture misplaced: %d after HSYNC (want 260), line %d after VSYNC (want 25)"
                     % (lines[0] - h_of, (lines[0] - v0) // H_TOTAL))
    print("DC balance: largest running disparity per lane (blue, green, red): %s" % maxdisp)
    if max(maxdisp) > 20:
        P.append("running disparity %s" % maxdisp)
    # 4 x 4 blocks
    small = []
    if len(frame) == V_ACT:
        uneven = 0
        for y in range(180):
            row = []
            for x in range(320):
                c = frame[4 * y][4 * x]
                if any(frame[4 * y + i][4 * x + j] != c for i in range(4) for j in range(4)):
                    uneven += 1
                row.append(c)
            small.append(row)
        print("framebuffer: 320 x 180 blocks of 4 x 4 pixels, %d not of one colour" % uneven)
        if uneven:
            P.append("%d blocks not uniform" % uneven)
        colours = sorted({c for row in small for c in row})
        print("colours on the screen: %s" % " ".join("%06x" % c for c in colours))
        if len(sys.argv) > 2:
            videomodel.save_png(small, sys.argv[2])
            print("wrote %s (1280 x 720)" % sys.argv[2])
        t = videomodel.read_text
        videomodel.read_char([[0] * 8 for _ in range(16)], 0, 0, 1)   # (loads the font)
        videomodel.lcdmodel.FONT["\x7f"] = [0x00, 0x00, 0x30, 0x48, 0x48, 0x30] + [0] * 10   # the degree sign
        print("the screen reads: %s; values %s; units %s; status %r" % (
            " | ".join(t(small, x + 6, 28, 1, 11) for x in (4, 110, 216)),
            " | ".join(t(small, x + 2, 44, 2, 6) for x in (4, 110, 216)),
            " | ".join(t(small, x, 80, 1, 4) for x in (70, 176, 282)), t(small, 8, 162, 1, 38)))
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    sys.exit(1 if P else 0)


if __name__ == "__main__":
    main()
