import Phaser from 'phaser';
import {World,type HeroMotion} from './world';
import {SAVE_KEY,initialSave,restore,reduce,simulateBattle,REWARD,type Save,type BattleResult} from './model';
import quest from './first-quest.json';
import './style.css';

const $=<T extends HTMLElement=HTMLElement>(selector:string)=>document.querySelector<T>(selector)!;
let save:Save;
try{save=restore(localStorage.getItem(SAVE_KEY));}catch{save=initialSave();}
let location:'village'|'outskirts'='village',busy=false,ready=false,replay=false;
let current:BattleResult|null=null;
const app=$('#app');
app.innerHTML=`
<header class="topbar"><a class="brand" href="./"><span class="crest">火</span><span>NINJA KITA<small>THE VILLAGE CHRONICLES</small></span></a><div class="edition"><i></i> Web native · prototipe 01</div><button class="quiet" id="reset">Mulai ulang</button></header>
<main class="shell">
<section class="journey-heading"><div><p class="eyebrow">BAB PERTAMA</p><h1>Langkah pertama seorang ninja.</h1><p class="intro">Kembali ke Desa Api. Temui Ketua Desa, terima tugasmu, dan uji keberanianmu.</p></div><div class="chapter-mark">01<span>DESA API</span></div></section>
<div class="play-layout">
<section class="world-panel" aria-label="Dunia permainan"><div class="world-top"><div><span class="live-dot"></span><strong id="place">Desa Api</strong><span class="muted"> / Tanah Api</span></div><span class="save-status" id="save-status">Progres tersimpan di browser</span></div><div id="game" aria-label="Peta interaktif Desa Api"></div><div class="world-bottom"><span id="scene-caption">Aula Ketua Desa · klik penanda untuk berbicara</span><span class="controls-hint">KLIK UNTUK BERINTERAKSI</span></div><div class="animation-tools"><span>PRATINJAU GERAK</span><button data-motion="idle">Diam</button><button data-motion="walk">Lari</button><button data-motion="attack">Serang</button><button data-motion="hit">Terkena hit</button><button data-motion="knockdown">Jatuh</button></div></section>
<aside class="sidebar"><section class="profile card"><div class="avatar">忍</div><div><span class="eyebrow">NINJA BARU</span><h2>Petualang Desa Api</h2><p>Level 1 <span class="dot">·</span> <span data-testid="exp" id="exp">0</span> EXP</p></div></section>
<section class="wallet card"><div><span>BATU</span><strong id="stones" data-testid="stones">0</strong></div><div><span>GIFT COUPON</span><strong id="coupons" data-testid="coupons">0</strong></div><div><span>PAKET PEMULA</span><strong id="packs">0</strong></div></section>
<section class="quest card"><div class="card-label"><span>MISI UTAMA</span><span class="step" id="quest-step">01 / 03</span></div><h2>${quest.title}</h2><p id="quest-goal"></p><div class="quest-track"><i id="quest-progress"></i></div><div class="reward-chips"><span>+${REWARD.exp} EXP</span><span>+${REWARD.stones} Batu</span><span>+${REWARD.coupons} Gift</span></div><button class="primary" id="quest-action" data-testid="quest-action">Bicara dengan Ketua Desa <span>↗</span></button></section>
<section class="travel card"><p class="card-label">JELAJAHI</p><button class="travel-link selected" id="village">Desa Api <span>⌂</span></button><button class="travel-link" id="outskirts">Tambang Batu <span id="travel-state">Terkunci</span></button><button class="primary battle-start" id="battle" data-testid="battle-start">Lawan Sunflower <span>⚔</span></button><button class="quiet replay-link" id="replay">Lihat hasil pertarungan terakhir</button></section>
</aside></div>
<div class="below-world"><p><span class="accent">✦</span> Sebuah perjalanan dimulai dari satu percakapan.</p><p>Versi native awal · progres lokal · pertarungan simulasi</p></div>
</main>
<section class="welcome" id="welcome"><div class="welcome-inner"><span class="eyebrow">SELAMAT DATANG DI TANAH API</span><h2>Desamu menunggu.</h2><p>Mulai perjalanan singkat: bertemu Ketua Desa, menyelesaikan misi pertama, lalu menghadapi Sunflower.</p><button class="primary" id="enter" data-testid="enter-village">Masuk Desa Api <span>→</span></button><small>Tanpa Flash, instalasi server, atau akun tambahan.</small></div></section>
<dialog id="npc-dialog" aria-labelledby="npc-title"><button class="dialog-close" id="npc-close" aria-label="Tutup percakapan">×</button><div class="npc-portrait"><img src="/assets/chief.png" alt="Ketua Desa Api"><span>PENJAGA DESA API</span></div><div class="npc-content"><p class="eyebrow">PERCAKAPAN</p><h2 id="npc-title">Ketua Desa Api</h2><p id="npc-text"></p><div id="npc-reward" class="reward-chips"></div><button class="primary" id="npc-next" data-testid="npc-next"></button></div></dialog>
<div class="battle-strip" id="battle-strip" hidden><div><span class="eyebrow">PERTARUNGAN BERLANGSUNG</span><p id="battle-round" aria-live="polite">Bersiap menghadapi Sunflower…</p></div><button class="secondary" id="skip" data-testid="skip-battle">Lihat hasil →</button></div>
<dialog id="result-dialog" aria-labelledby="result-title"><div class="result-medal">✦</div><p class="eyebrow">HASIL PERTARUNGAN</p><h2 id="result-title">Latihan selesai.</h2><p id="result-copy"></p><div class="result-stats"><div><span>RONDE</span><strong id="result-rounds"></strong></div><div><span>SISA HP</span><strong id="result-hp"></strong></div></div><p class="result-note">Simulasi lokal untuk prototipe. Rumus tempur server asli belum dipindahkan.</p><button class="primary" id="result-close" data-testid="close-result">Kembali ke Tambang Batu →</button></dialog>
<dialog id="reset-dialog"><p class="eyebrow">PERJALANAN BARU</p><h2>Mulai dari awal?</h2><p>Hanya progres prototipe di browser ini yang dihapus.</p><div class="dialog-actions"><button class="secondary" id="reset-cancel">Lanjutkan perjalanan</button><button class="primary" id="reset-confirm">Mulai ulang</button></div></dialog>
<div id="toast" role="status" aria-live="polite"></div>`;

function persist(){try{localStorage.setItem(SAVE_KEY,JSON.stringify(save));}catch{$('#save-status').textContent='Penyimpanan browser tidak tersedia';}}
function commit(action:Parameters<typeof reduce>[1]){save=reduce(save,action);persist();render();}
function toast(text:string){const box=$('#toast');box.textContent=text;box.classList.add('visible');setTimeout(()=>box.classList.remove('visible'),4000);}
function render(){
  $('#welcome').hidden=save.entered;
  document.querySelectorAll<HTMLButtonElement>('[data-motion]').forEach(button=>button.disabled=busy||!ready);
  $('#exp').textContent=String(save.exp);$('#stones').textContent=String(save.stones);$('#coupons').textContent=String(save.coupons);$('#packs').textContent=String(save.packs);
  const goals={available:'Ketua Desa ingin bertemu denganmu di aula. Dengarkan tugas pertamamu.',accepted:'Tugas diterima. Sampaikan bahwa kamu siap melindungi Desa Api.',complete:'Percakapan selesai. Ambil hadiah misi dari Ketua Desa.',claimed:'Misi selesai. Perjalanan berikutnya menantimu di Tambang Batu.'};
  $('#quest-goal').textContent=goals[save.quest];$('#quest-step').textContent=save.quest==='claimed'?'SELESAI':save.quest==='available'?'01 / 03':save.quest==='accepted'?'02 / 03':'03 / 03';
  $('#quest-progress').style.width=({available:8,accepted:40,complete:75,claimed:100}[save.quest])+'%';
  $('#quest-action').textContent=save.quest==='complete'?'Ambil hadiah misi ↗':save.quest==='claimed'?'Bicara lagi dengan Ketua Desa ↗':'Bicara dengan Ketua Desa ↗';
  $('#travel-state').textContent=save.quest==='claimed'?'→':'Terkunci';
  $<HTMLButtonElement>('#outskirts').disabled=save.quest!=='claimed'||busy;
  $<HTMLButtonElement>('#village').disabled=busy;
  $<HTMLButtonElement>('#quest-action').disabled=busy||!ready;
  $('#battle').hidden=save.quest!=='claimed'||location!=='outskirts';
  $<HTMLButtonElement>('#battle').disabled=busy;
  $('#replay').hidden=!save.lastBattle;$<HTMLButtonElement>('#replay').disabled=busy;
  $('#village').classList.toggle('selected',location==='village');$('#outskirts').classList.toggle('selected',location==='outskirts');
  $('#place').textContent=location==='village'?'Desa Api':'Tambang Batu';
  $('#scene-caption').textContent=location==='village'?'Aula Ketua Desa · klik penanda untuk berbicara':'Area latihan · Sunflower Lv. 2';
}
function travel(place:'village'|'outskirts'){
  if(!ready||busy||(!save.entered)||(place==='outskirts'&&save.quest!=='claimed'))return;
  location=place;place==='village'?world.showVillage():world.showOutskirts();render();
}
function npcContent(){
  const copy={available:'Selamat datang, ninja muda. Desa Api adalah rumah kita. Sebelum memulai perjalanan, datanglah dan dengarkan pesan pertamaku.',accepted:'Tugas setiap ninja adalah menjaga rumahnya. Katakan bahwa kamu siap melindungi desa dan membantu sesama.',complete:'Itulah semangat yang kami butuhkan. Terima hadiah kecil ini sebagai bekal perjalananmu. Gunakan dengan bijak.',claimed:'Kamu sudah mengambil langkah pertama. Pergilah ke Tambang Batu dan uji kemampuanmu melawan Sunflower.'};
  $('#npc-text').textContent=copy[save.quest];$('#npc-reward').textContent=save.quest==='complete'?`Hadiah: ${REWARD.exp} EXP · ${REWARD.stones} Batu · ${REWARD.coupons} Gift · 1 Paket Pemula`:'';
  $('#npc-next').textContent=({available:'Terima misi →',accepted:'Saya siap melindungi desa →',complete:'Klaim hadiah →',claimed:'Ke Tambang Batu →'}[save.quest]);
}
function openNpc(){if(!ready||busy||!save.entered)return;travel('village');npcContent();if(!$<HTMLDialogElement>('#npc-dialog').open)$<HTMLDialogElement>('#npc-dialog').showModal();}
function closeNpc(){$<HTMLDialogElement>('#npc-dialog').close();}
function startBattle(last?:BattleResult){
  if(!ready||busy||save.quest!=='claimed')return;
  location='outskirts';$('.world-panel').scrollIntoView({block:'center',behavior:matchMedia('(prefers-reduced-motion: reduce)').matches?'instant':'smooth'});busy=true;replay=!!last;current=last||simulateBattle(111+save.battles);$('#battle-strip').hidden=false;render();
  world.playBattle(current,round=>{$('#battle-round').textContent=`Ronde ${round.turn} · ${round.actor==='player'?'Ninja Baru':'Sunflower'} menyerang · ${round.damage} damage`;},()=>{
    if(!busy)return;
    busy=false;$('#battle-strip').hidden=true;if(!replay)commit({type:'battle',result:current!});else render();
    const result=current!,end=result.rounds.at(-1)!;
    $('#result-title').textContent=result.winner==='player'?'Kemenangan pertamamu.':'Satu pelajaran berharga.';
    $('#result-copy').textContent=result.winner==='player'?'Sunflower berhasil dikalahkan. Desa Api punya seorang ninja yang pantang menyerah.':'Sunflower menang kali ini. Siapkan perlengkapanmu dan coba lagi.';
    $('#result-rounds').textContent=String(result.rounds.length);$('#result-hp').textContent=String(end.playerHp)+' / 80';
    $<HTMLDialogElement>('#result-dialog').showModal();
  });
}
const world=new World({npc:openNpc,monster:()=>startBattle(),ready:()=>{ready=true;document.documentElement.dataset.gameReady='true';render();}});
const game=new Phaser.Game({type:Phaser.CANVAS,parent:'game',width:1280,height:720,backgroundColor:'#1b3037',scene:world,
  scale:{mode:Phaser.Scale.FIT,autoCenter:Phaser.Scale.CENTER_BOTH},fps:{target:30},render:{antialias:true},audio:{noAudio:true}});
document.querySelectorAll<HTMLButtonElement>('[data-motion]').forEach(button=>button.addEventListener('click',()=>{
  if(!ready||busy||!save.entered)return;
  location='village';world.showAnimation(button.dataset.motion as HeroMotion);render();
  $('#scene-caption').textContent='Pratinjau gerak karakter · animasi asli + transisi native';
  $('.world-panel').scrollIntoView({block:'center',behavior:'smooth'});
}));
$('#enter').addEventListener('click',()=>commit({type:'enter'}));
$('#quest-action').addEventListener('click',openNpc);$('#npc-close').addEventListener('click',closeNpc);
$('#npc-next').addEventListener('click',()=>{
  if(save.quest==='available'){commit({type:'accept'});npcContent();}
  else if(save.quest==='accepted'){commit({type:'talk'});npcContent();}
  else if(save.quest==='complete'){commit({type:'claim'});closeNpc();toast('Misi selesai · +5 EXP · +100 Batu · +10 Gift Coupon');}
  else{closeNpc();travel('outskirts');}
});
$('#village').addEventListener('click',()=>travel('village'));$('#outskirts').addEventListener('click',()=>travel('outskirts'));
$('#battle').addEventListener('click',()=>startBattle());$('#skip').addEventListener('click',()=>world.skipBattle());
$('#replay').addEventListener('click',()=>{if(save.lastBattle)startBattle(save.lastBattle);});
function closeResult(){$<HTMLDialogElement>('#result-dialog').close();world.showOutskirts();}
$('#result-close').addEventListener('click',closeResult);
$<HTMLDialogElement>('#result-dialog').addEventListener('cancel',event=>{event.preventDefault();closeResult();});
$('#reset').addEventListener('click',()=>{if(!busy)$<HTMLDialogElement>('#reset-dialog').showModal();});
$('#reset-cancel').addEventListener('click',()=>$<HTMLDialogElement>('#reset-dialog').close());
$('#reset-confirm').addEventListener('click',()=>{$<HTMLDialogElement>('#reset-dialog').close();save=initialSave();persist();location='village';world.showVillage();render();});
window.addEventListener('pagehide',()=>game.destroy(true),{once:true});
render();
