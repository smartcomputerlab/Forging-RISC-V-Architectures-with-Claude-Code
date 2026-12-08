// End-to-end check of the loan web page (Node.js + Playwright, headless Chromium), against tools/upy_check.py: the
// ESP32-C3 program (esp32c3_micropython/main.py, unchanged) on the PC, wired to the MicroPython system of the
// iCESugar-Pro in the instruction-level simulator:
//
//   python3 tools/upy_check.py boot/boot.hex <flash file> --port 8767 --test-port 8768 &
//   node tools/web_check.js 8767 screenshot.png 8768
//
// Checks: the FPGA shown as connected; a loan from the form (200000, 3.5 %, 20 years) with the model's M, T, C, in
// the table as "web", on the LCD and on the USB terminal as "[web] 200000 3.5 20"; a loan typed on the USB terminal
// (10000, 5 %, 3 years) in the table as "usb"; N = 60 refused by the FPGA; A = 12x refused by the ESP32.
const { chromium } = require('playwright');
const port = process.argv[2] || '8767';
const shot = process.argv[3];
const base = 'http://127.0.0.1:' + port;
const testBase = 'http://127.0.0.1:' + (process.argv[4] || port);
const problems = [];
function expect(cond, what) { console.log((cond ? 'ok    ' : 'FAIL  ') + what); if (!cond) problems.push(what); }
const get = async (path) => (await fetch((path.startsWith('/_test') ? testBase : base) + path)).text();
const getJson = async (path) => JSON.parse(await get(path));
const LONG = 600000;   // the simulated board is slow

async function compute(page, a, i, n) {
  await page.fill('#a', a); await page.fill('#i', i); await page.fill('#n', n); await page.click('button');
}

(async () => {
  const b = await chromium.launch();
  const page = await b.newPage({ viewport: { width: 420, height: 900 }, deviceScaleFactor: 2 });
  await page.goto(base + '/');
  await page.waitForFunction(() => document.getElementById('fpga').textContent.includes('connected'), null, { timeout: LONG });
  expect(true, 'the page shows the FPGA as connected (HELLO received)');

  // 1. a loan from the form
  const [m, t, c] = await getJson('/_test/expected?a100=20000000&i100=350&n=20');
  await compute(page, '200000', '3.5', '20');
  await page.waitForFunction(() => document.getElementById('out').textContent.includes('monthly'), null, { timeout: LONG });
  const out = await page.innerText('#out');
  expect(out.includes(`monthly payment M = ${m}`) && out.includes(`total paid T = ${t}`) && out.includes(`total interest C = ${c}`),
    `the form's loan 200000 at 3.5 % for 20 years returns M = ${m}, T = ${t}, C = ${c}`);
  await page.waitForFunction(() => document.querySelectorAll('#hist tr').length >= 1, null, { timeout: LONG });
  let row = (await page.innerText('#hist tr:first-child')).split(/\s+/);
  expect(row.slice(0, 7).join(' ') === ['web', '200000.00', '3.50', '20', m, t, c].join(' '), `the table lists it as web: ${row.join(' ')}`);
  let lcd = await getJson('/_test/lcd?a100=20000000&i100=350&n=20');
  for (let k = 0; k < 600 && !lcd.ok; k++) { await page.waitForTimeout(500); lcd = await getJson('/_test/lcd?a100=20000000&i100=350&n=20'); }
  expect(lcd.ok, 'the LCD shows it, once drawn (read back from the model\'s pixels) ' + lcd.problems.join('; '));
  expect((await get('/_test/terminal')).includes('[web] 200000 3.5 20'), 'the USB terminal shows it as "[web] 200000 3.5 20"');

  // 2. a loan typed on the USB terminal
  const [m2, t2, c2] = await getJson('/_test/expected?a100=1000000&i100=500&n=3');
  await get('/_test/usb?line=' + encodeURIComponent('10000 5 3'));
  await page.waitForFunction(() => { const tr = document.querySelector('#hist tr'); return tr && tr.textContent.startsWith('usb'); },
    null, { timeout: LONG });
  row = (await page.innerText('#hist tr:first-child')).split(/\s+/);
  expect(row.slice(0, 7).join(' ') === ['usb', '10000.00', '5.00', '3', m2, t2, c2].join(' '), `a terminal loan appears as usb: ${row.join(' ')}`);

  // 3. refused by the FPGA
  await compute(page, '1000', '5', '60');
  await page.waitForFunction(() => document.getElementById('out').textContent.includes('must'), null, { timeout: LONG });
  expect((await page.innerText('#out')) === 'N must be 1 to 50 years', 'N = 60: the FPGA\'s error is shown');

  // 4. refused by the ESP32
  await compute(page, '12x', '5', '10');
  await page.waitForFunction(() => document.getElementById('out').textContent.includes('digits'), null, { timeout: LONG });
  expect((await page.innerText('#out')).includes('up to 7 digits'), 'A = 12x: refused by the ESP32');

  // a good result for the screenshot
  await compute(page, '250000', '2.75', '25');
  await page.waitForFunction(() => document.getElementById('out').textContent.includes('250000.00'), null, { timeout: LONG });
  await page.waitForTimeout(2500);
  if (shot) await page.screenshot({ path: shot, fullPage: true });
  await b.close();
  console.log(problems.length ? `FAIL: ${problems.length} problem(s)` : 'PASS');
  process.exit(problems.length ? 1 : 0);
})().catch(e => { console.log('FAIL  ' + e.message.split('\n')[0]); process.exit(1); });
