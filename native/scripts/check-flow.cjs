const {chromium}=require('playwright-core');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const output=path.resolve(__dirname,'../.playwright');fs.mkdirSync(output,{recursive:true});
const base=process.env.NATIVE_URL||'http://127.0.0.1:18120';
const key='ninja-kita-native:v1';
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME_PATH||'/usr/bin/google-chrome',headless:true,args:['--no-sandbox','--enable-unsafe-swiftshader']});
 const logs=[],failures=[],external=[],screens=[];
 const save=page=>page.evaluate(key=>JSON.parse(localStorage.getItem(key)),key);
 const screen=async(page,name)=>{await page.screenshot({path:path.join(output,name),fullPage:page.viewportSize().width>=780});screens.push(name);};
 const ready=async page=>page.waitForFunction(()=>document.documentElement.dataset.gameReady==='true',null,{timeout:30000});
 const watch=page=>{
  page.on('pageerror',error=>failures.push(error.message));
  page.on('response',response=>{if(response.status()>=400)failures.push('HTTP '+response.status()+' '+response.url());});
  page.on('console',msg=>logs.push(msg.type()+': '+msg.text()));
  page.on('request',request=>{const url=request.url();if(/^https?:/.test(url)&&!url.startsWith(base+'/'))external.push(url);if(/\.swf(?:\?|$)|1810[01]/.test(url))external.push(url);});
 };
 try {
  const context=await browser.newContext({viewport:{width:1440,height:1000},reducedMotion:'reduce'});
  const page=await context.newPage();watch(page);
  await page.goto(base);await ready(page);assert.equal(await page.locator('#game canvas').count(),1);
  await page.getByTestId('enter-village').click();await screen(page,'01-village.png');
  const beforeDemo=await save(page);
  await page.locator('[data-motion="walk"]').click();
  const frames=[],pixels=[];
  for(let i=0;i<8;i++){
   await page.waitForTimeout(120);
   const sample=await page.locator('#game canvas').evaluate(canvas=>{
    const bytes=canvas.getContext('2d').getImageData(400,250,600,400).data;
    let hash=2166136261;for(let j=0;j<bytes.length;j+=4)hash=Math.imul(hash^bytes[j],16777619);
    return {frame:canvas.dataset.actorFrame,hash};
   });frames.push(sample.frame);pixels.push(sample.hash);
  }
  assert.ok(new Set(frames).size>=2,'walk must advance original sprite frames');
  assert.ok(new Set(pixels).size>=2,'rendered animation pixels must change');
  await screen(page,'07-original-walk.png');
  await page.locator('[data-motion="attack"]').click();await page.waitForTimeout(400);
  await screen(page,'08-original-attack.png');
  assert.deepEqual(await save(page),beforeDemo);
  await page.locator('#village').click();
  await page.getByTestId('quest-action').click();await page.getByTestId('npc-next').click();
  assert.equal((await save(page)).quest,'accepted');
  await page.locator('#npc-close').click();await page.reload();await ready(page);
  assert.equal((await save(page)).quest,'accepted');
  await page.getByTestId('quest-action').click();await page.getByTestId('npc-next').click();
  assert.equal((await save(page)).quest,'complete');await screen(page,'02-npc-quest.png');
  await page.getByTestId('npc-next').click();
  assert.deepEqual([...(await page.locator('#stones').allTextContents()),...(await page.locator('#coupons').allTextContents())],['100','10']);
  let state=await save(page);assert.deepEqual([state.exp,state.stones,state.coupons,state.packs],[5,100,10,1]);
  await page.getByTestId('quest-action').click();await page.getByTestId('npc-next').click();
  assert.equal((await save(page)).stones,100);await page.getByTestId('battle-start').click();
  await page.waitForSelector('#result-dialog[open]',{timeout:15000});state=await save(page);
  assert.equal(state.battles,1);assert.equal(state.lastBattle.winner,'player');assert.equal(state.stones,100);
  await page.setViewportSize({width:1844,height:916});await screen(page,'03-battle-result-wide.png');
  await page.getByTestId('close-result').click();assert.equal(await page.locator('#result-dialog[open]').count(),0);
  await page.reload();await ready(page);await page.locator('#replay').click();
  await page.waitForSelector('#result-dialog[open]',{timeout:15000});assert.equal((await save(page)).battles,1);
  await page.getByTestId('close-result').click();await screen(page,'04-outskirts.png');
  await context.close();
  const mobile=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true,reducedMotion:'reduce'});
  const phone=await mobile.newPage();watch(phone);await phone.goto(base);await ready(phone);
  await phone.getByTestId('enter-village').click();await phone.getByTestId('quest-action').click();
  assert.equal(await phone.locator('#npc-dialog').evaluate(el=>{const r=el.getBoundingClientRect();return r.top>=0 && r.bottom<=innerHeight;}),true);
  await screen(phone,'05-mobile-dialog.png');
  for(let i=0;i<3;i++)await phone.getByTestId('npc-next').click();
  await phone.locator('#outskirts').click();await phone.getByTestId('battle-start').click();await phone.getByTestId('skip-battle').click();
  await phone.waitForSelector('#result-dialog[open]');assert.equal((await save(phone)).battles,1);
  await phone.getByTestId('close-result').click();assert.equal(await phone.locator('#result-dialog[open]').count(),0);
  assert.equal(await phone.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth),true);
  await screen(phone,'06-mobile-world.png');await mobile.close();
  assert.deepEqual(failures,[]);assert.deepEqual(external,[]);
  const summary={status:'passed',checks:['original sprite frames advance and rendered pixels change','desktop quest acceptance and dialogue','quest reward once','save/reload','deterministic Sunflower result','wide result close','replay without extra battle count','mobile quest and result close','no SWF or legacy backend requests'],screenshots:screens};
  fs.writeFileSync(path.join(output,'summary.json'),JSON.stringify(summary,null,2)+'\n');console.log(JSON.stringify(summary,null,2));
 } finally {fs.writeFileSync(path.join(output,'browser.log'),logs.join('\n'));await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
