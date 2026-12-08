#!/usr/bin/env python3
"""Checks the ESP32-C3 program's calendar and time zone (esp32c3_micropython/main.py: civil, days_from_civil, zone,
time_line) against Python's datetime and the IANA time-zone database (zoneinfo, Europe/Paris): 200,000 random
instants from 1996 to 2100 (the EU rule of today; until 1995 summer time ended in September), every summer-time change from 2000 to 2100 (the second before and the second after),
29 February and the turns of the years.

    python3 tools/tz_check.py
"""
import os
import random
import sys
import types
from datetime import datetime, timezone, timedelta
from zoneinfo import ZoneInfo

HERE = os.path.dirname(os.path.abspath(__file__))
for name in ("machine", "network"):                       # the program imports them; not used here
    m = types.ModuleType(name)
    m.UART = m.Pin = m.WLAN = None
    sys.modules[name] = m
sys.path.insert(0, os.path.join(HERE, "..", "esp32c3_micropython"))
import main as esp  # noqa: E402

PARIS = ZoneInfo("Europe/Paris")
DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]


def expected(t):
    lt = datetime.fromtimestamp(t, timezone.utc).astimezone(PARIS)
    off = int(lt.utcoffset() / timedelta(minutes=1))
    return "TIME %s %d %s %+d 0" % (lt.strftime("%Y-%m-%d %H:%M:%S"), lt.weekday(), lt.tzname(), off)


def main():
    bad = []
    rnd = random.Random(3)
    ts = [rnd.randrange(820454400, 4102444800) for _ in range(200000)]          # 1996 .. 2100
    for y in range(2000, 2101):                           # the summer-time changes: around each one
        for m in (3, 10):
            for d in range(25, 32):
                for h in (0, 1, 2):
                    t = int(datetime(y, m, d, h, 59, 59, tzinfo=timezone.utc).timestamp())
                    ts += [t, t + 1]
        for (mo, d) in ((1, 1), (2, 28), (2, 29), (3, 1), (12, 31)):
            try:
                t = int(datetime(y, mo, d, 23, 59, 59, tzinfo=timezone.utc).timestamp())
                ts += [t - 3600, t - 1800, t, t + 1]
            except ValueError:
                pass
    for t in ts:
        got, want = esp.time_line(t, 0), expected(t)
        if got != want:
            bad.append((t, got, want))
    for t, g, w in bad[:10]:
        print("FAIL %d: %s, expected %s" % (t, g, w))
    print("%d instants (random 1996-2100, the summer-time changes 2000-2100, 29 February, year ends): %d differ"
          % (len(ts), len(bad)))
    print("PASS" if not bad else "FAIL")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
