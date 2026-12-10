// End-to-end check: Flash Daftar -> local form -> account creation -> game login.
const { chromium } = require('playwright-core');
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
(async () => {
  const browser = await chromium.launch({ executablePath: process.env.CHROME_PATH || '/usr/bin/google-chrome',
    headless: true, args: ['--no-sandbox', '--enable-unsafe-swiftshader'] });
  const username = `regtest_${Date.now()}`;
  const password = 'LocalTest42';
  let page;
  const logs=[];
  try {
    const context = await browser.newContext({ viewport: {width:1280,height:900} });
    page = await context.newPage();
    page.on("console", m=>logs.push(m.text()));
    await page.goto('http://127.0.0.1:18100');
    await page.waitForFunction(async () => (await (await fetch('/health')).json()).gateway?.ready,
      null, {timeout:180000,polling:1000});
    await page.waitForTimeout(35000);
    await page.screenshot({path:path.join(__dirname,'state/registration-before-click.png')});
    let form;
    page.on('popup', popup => { form = popup; });
    for (const [x,y] of [[715,550],[705,550],[725,550],[715,548]]) {
      await page.mouse.click(x,y,{delay:100});
      await page.waitForTimeout(750);
      if (form) break;
    }
    assert.ok(form, 'Flash Daftar did not open registration');
    await form.waitForLoadState();
    assert.equal(new URL(form.url()).origin, 'http://127.0.0.1:18100');
    assert.equal(new URL(form.url()).pathname, '/register');
    await form.locator('[name=username]').fill(username);
    await form.locator('[name=password]').fill(password);
    await form.locator('[name=confirm]').fill(password);
    await Promise.all([form.waitForNavigation(), form.locator('button').click()]);
    assert.match(await form.locator('#message').innerText(), /berhasil dibuat/);
    const token = await form.locator('[name=token]').inputValue();
    const data = {token,username,password,confirm:password};
    for (const [body, status] of [[data,409], [{...data,username:"bad' OR 1=1"},400],
      [{...data,confirm:'different'},400], [{...data,token:'invalid'},403]]) {
      const response = await context.request.post('http://127.0.0.1:18100/register', {form:body});
      assert.equal(response.status(), status);
    }
    await form.screenshot({path:path.join(__dirname,'state/registration-success.png')});
    await form.close();
    await page.mouse.click(625,545);
    await page.keyboard.press('Control+A');
    await page.keyboard.type(username);
    await page.mouse.click(625,575);
    await page.keyboard.press('Control+A');
    await page.keyboard.type(password);
    await page.mouse.click(578,610);
    const logfile = path.join(__dirname,'state/logs/game01.log');
    const deadline = Date.now()+30000;
    while (!fs.readFileSync(logfile,'utf8').includes(`${username} login success!`)) {
      if (Date.now()>deadline) throw new Error('New account did not log into game');
      await page.waitForTimeout(500);
    }
    await page.waitForTimeout(5000);
    await page.screenshot({path:path.join(__dirname,'state/registered-login.png')});
    console.log(`PASS: Daftar opens local registration, account ${username} created and logged in; duplicate/invalid/token checks passed.`);
  } catch (error) {
    if(page) await page.screenshot({path:path.join(__dirname,'state/registration-failure.png')});
    fs.writeFileSync(path.join(__dirname,'state/registration-browser.log'),logs.join('\n'));
    throw error;
  } finally { await browser.close(); }
})().catch(error => { console.error(error); process.exitCode=1; });
