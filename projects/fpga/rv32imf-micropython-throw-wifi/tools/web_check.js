// End-to-end check of the web page (Node.js + Playwright, headless Chromium), against tools/esp32_mock.py started
// with --test (the page of esp32/throw_ap/throw_ap.ino, the MicroPython system in the instruction-level simulator):
//
//   python3 tools/esp32_mock.py boot/boot.hex <flash file> --port 8765 --test &
//   node tools/web_check.js 8765 [screenshot.png]
// or, for the MicroPython program of the ESP32-C3 (tools/upy_check.py):
//   python3 tools/upy_check.py boot/boot.hex <flash file> --port 8767 --test-port 8768 &
//   node tools/web_check.js 8767 screenshot.png 8768
//
// Checks: the FPGA shown as connected; a throw from the form (20 m/s, 45 deg) with the model's R, T, H, in the
// table as "web", on the LCD and on the USB terminal as "[web] 20 45"; a throw typed on the USB terminal (10 m/s,
// 30 deg) in the table as "usb"; A = 95 refused by the FPGA; V = 12x refused by the ESP32.
const { chromium } = require('playwright');
const port = process.argv[2] || '8765';
const shot = process.argv[3];
const base = 'http://127.0.0.1:' + port;
const testBase = 'http://127.0.0.1:' + (process.argv[4] || port);   // the /_test requests (tools/upy_check.py: another port)
const problems = [];
function expect(cond, what) { console.log((cond ? 'ok    ' : 'FAIL  ') + what); if (!cond) problems.push(what); }
const get = async (path) => (await fetch((path.startsWith('/_test') ? testBase : base) + path)).text();
const getJson = async (path) => JSON.parse(await get(path));
const LONG = 600000;   // the simulated FPGA is slow

(async () => {
  const b = await chromium.launch();
  const page = await b.newPage({ viewport: { width: 420, height: 860 }, deviceScaleFactor: 2 });
  await page.goto(base + '/');
  await page.waitForFunction(() => document.getElementById('fpga').textContent.includes('connected'), null, { timeout: LONG });
  expect(true, 'the page shows the FPGA as connected (HELLO received)');

  // 1. a throw from the form
  const [r, t, h] = await getJson('/_test/expected?v100=2000&a100=4500');
  await page.fill('#v', '20'); await page.fill('#a', '45'); await page.click('button');
  await page.waitForFunction(() => document.getElementById('out').textContent.includes('distance'), null, { timeout: LONG });
  const out = await page.innerText('#out');
  expect(out.includes(`R = ${r} m`) && out.includes(`T = ${t} s`) && out.includes(`H = ${h} m`),
    `the form's throw 20 m/s, 45 deg returns R = ${r} m, T = ${t} s, H = ${h} m`);
  await page.waitForFunction(() => document.querySelectorAll('#hist tr').length >= 1, null, { timeout: LONG });
  let row = (await page.innerText('#hist tr:first-child')).split(/\s+/);
  expect(row.slice(0, 6).join(' ') === ['web', '20.00', '45.00', r, t, h].join(' '), `the table lists it as web: ${row.join(' ')}`);
  // the FPGA answers the ESP32 first, then draws the LCD (56 ms on the board): wait for the drawing
  let lcd = await getJson('/_test/lcd?v100=2000&a100=4500');
  for (let k = 0; k < 600 && !lcd.ok; k++) { await page.waitForTimeout(500); lcd = await getJson('/_test/lcd?v100=2000&a100=4500'); }
  expect(lcd.ok, 'the LCD shows it, once drawn (read back from the model\'s pixels) ' + lcd.problems.join('; '));
  expect((await get('/_test/terminal')).includes('[web] 20 45'), 'the USB terminal shows it as "[web] 20 45"');

  // 2. a throw typed on the USB terminal
  const [r2, t2, h2] = await getJson('/_test/expected?v100=1000&a100=3000');
  await get('/_test/usb?line=' + encodeURIComponent('10 30'));
  await page.waitForFunction(() => { const tr = document.querySelector('#hist tr'); return tr && tr.textContent.startsWith('usb'); },
    null, { timeout: LONG });
  row = (await page.innerText('#hist tr:first-child')).split(/\s+/);
  expect(row.slice(0, 6).join(' ') === ['usb', '10.00', '30.00', r2, t2, h2].join(' '), `a terminal throw appears as usb: ${row.join(' ')}`);

  // 3. refused by the FPGA
  await page.fill('#v', '20'); await page.fill('#a', '95'); await page.click('button');
  await page.waitForFunction(() => document.getElementById('out').textContent.includes('must'), null, { timeout: LONG });
  expect((await page.innerText('#out')) === 'A must be 0 to 90 degrees', 'A = 95: the FPGA\'s error is shown');

  // 4. refused by the ESP32
  await page.fill('#v', '12x'); await page.fill('#a', '30'); await page.click('button');
  await page.waitForFunction(() => document.getElementById('out').textContent.includes('numbers'), null, { timeout: LONG });
  expect((await page.innerText('#out')).includes('up to 4 digits'), 'V = 12x: refused by the ESP32');

  // a good result for the screenshot
  await page.fill('#v', '25.5'); await page.fill('#a', '60'); await page.click('button');
  await page.waitForFunction(() => document.getElementById('out').textContent.includes('25.50'), null, { timeout: LONG });
  await page.waitForTimeout(2500);
  if (shot) await page.screenshot({ path: shot, fullPage: true });
  await b.close();
  console.log(problems.length ? `FAIL: ${problems.length} problem(s)` : 'PASS');
  process.exit(problems.length ? 1 : 0);
})().catch(e => { console.log('FAIL  ' + e.message.split('\n')[0]); process.exit(1); });
