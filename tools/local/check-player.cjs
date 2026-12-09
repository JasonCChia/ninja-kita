// Browser smoke test. Run with --login to submit the isolated local test account.
const { chromium } = require('playwright-core');
const fs = require('node:fs');
const path = require('node:path');

(async () => {
  const browser = await chromium.launch({
    executablePath: process.env.CHROME_PATH || '/usr/bin/google-chrome',
    headless: true,
    args: ['--no-sandbox', '--enable-unsafe-swiftshader'],
  });
  const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
  const log = [];
  page.on('console', m => log.push(`${m.type()}: ${m.text()}`));
  page.on('pageerror', e => log.push(`ERROR: ${e.message}`));
  page.on('response', r => { if (r.status() >= 400) log.push(`HTTP ${r.status()} ${r.url()}`); });
  page.on('websocket', ws => {
    log.push(`WS OPEN ${ws.url()}`);
    ws.on('framesent', e => log.push(`WS SENT ${e.payload.length} bytes`));
    ws.on('framereceived', e => log.push(`WS RECEIVED ${e.payload.length} bytes`));
    ws.on('socketerror', e => log.push(`WS ERROR ${e}`));
    ws.on('close', () => log.push('WS CLOSED'));
  });
  try {
    await page.goto('http://127.0.0.1:18100');
    await page.waitForFunction(() => !!window.gamePlayer, null, { timeout: 120000 });
    await page.waitForTimeout(35000);
    if (process.argv.includes('--login')) {
      await page.waitForFunction(async () => {
        const health = await (await fetch('/health')).json();
        return health.gateway?.ready && health.game01?.ready;
      }, null, { timeout: 180000, polling: 1000 });
      await page.mouse.click(625, 545);
      await page.keyboard.type('localninja', { delay: 80 });
      await page.mouse.click(625, 575);
      await page.keyboard.type('localninja', { delay: 80 });
      await page.mouse.click(578, 610);
      await page.waitForTimeout(20000);
    }
    const label = process.argv.includes('--login') ? 'login' : 'player';
    await page.screenshot({ path: path.join(__dirname, `state/${label}.png`) });
    fs.writeFileSync(path.join(__dirname, `state/${label}-browser.log`), log.join('\n'));
    console.log(log.filter(x => /ERROR|error:|HTTP 4|WS /.test(x)).slice(-25).join('\n'));
    if (process.argv.includes('--interactive')) {
      const readline = require('node:readline');
      const commands = readline.createInterface({ input: process.stdin });
      console.log('PLAYER_READY');
      for await (const line of commands) {
        const action = JSON.parse(line);
        if (action.exit) {
          commands.close();
          process.stdin.pause();
          break;
        }
        if (action.viewport) await page.setViewportSize(action.viewport);
        if (action.playerSize) await page.evaluate(([w, h]) => {
          const player = document.querySelector('ruffle-player');
          player.style.width = w + 'px';
          player.style.height = h + 'px';
        }, action.playerSize);
        if (action.reload) await page.reload();
        if (action.move) await page.mouse.move(...action.move);
        if (action.click) await page.mouse.click(...action.click);
        if (action.type) await page.keyboard.type(action.type, { delay: 70 });
        if (action.key) await page.keyboard.press(action.key);
        await page.waitForTimeout(Math.min(action.wait || 1000, 30000));
        const name = path.basename(action.screenshot || 'interactive.png');
        await page.screenshot({ path: path.join(__dirname, 'state', name) });
        fs.writeFileSync(path.join(__dirname, 'state/interactive-browser.log'), log.join('\n'));
        console.log(`DONE ${name}`);
      }
    }
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
