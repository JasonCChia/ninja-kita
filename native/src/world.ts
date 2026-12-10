import Phaser from 'phaser';
import type {BattleResult, Round} from './model';

export type HeroMotion='idle'|'walk'|'attack'|'hit'|'knockdown';
type Clip={start:number;end:number;frameRate:number;repeat:number};
type MotionData={frameWidth:number;frameHeight:number;originY:number;animations:Record<string,Clip>};

export class World extends Phaser.Scene {
  private layer!: Phaser.GameObjects.Container;
  private timer?: Phaser.Time.TimerEvent;
  private finish?: () => void;
  private done=true;
  private mode='';
  private activeHero?: Phaser.GameObjects.Container;
  private motionData!: MotionData;
  constructor(private callbacks:{npc:()=>void;monster:()=>void;ready:()=>void}){super('world');}
  preload(){
    this.load.image('village','/assets/village.jpg');this.load.image('outskirts','/assets/outskirts.jpg');
    this.load.json('hero-motion','/assets/hero.json');
    this.load.spritesheet('hero','/assets/hero.png',{frameWidth:256,frameHeight:192});
  }
  create(){
    this.motionData=this.cache.json.get('hero-motion') as MotionData;
    for(const [name,clip] of Object.entries(this.motionData.animations))this.anims.create({key:'hero-'+name,frames:this.anims.generateFrameNumbers('hero',{start:clip.start,end:clip.end}),frameRate:clip.frameRate,repeat:clip.repeat});
    this.layer=this.add.container();this.showVillage();this.callbacks.ready();
  }
  update(){
    // Render diagnostics let browser tests distinguish playback from a state change.
    const sprite=this.activeHero?.getData('sprite') as Phaser.GameObjects.Sprite|undefined;
    if(sprite?.active){this.game.canvas.dataset.actorFrame=String(sprite.frame.name);this.game.canvas.dataset.actorMotion=String(this.activeHero?.getData('motion'));}
  }
  private clear(){
    this.timer?.remove();this.timer=undefined;this.time.removeAllEvents();this.tweens.killAll();this.layer.removeAll(true);this.activeHero=undefined;
  }
  private background(key:string){
    this.layer.add(this.add.image(640,360,key).setDisplaySize(1280,720));
    this.layer.add(this.add.rectangle(640,360,1280,720,0x0c2530,0.09));
    const shade=this.add.graphics();for(let i=0;i<10;i++){shade.fillStyle(0x102027,i*0.025);shade.fillRect(0,520+i*20,1280,20);}this.layer.add(shade);
  }
  private label(x:number,y:number,text:string,small=false){
    const label=this.add.text(x,y,text,{fontFamily:'system-ui',fontSize:small?'16px':'20px',color:'#fff4d5',backgroundColor:'#162b32',padding:{x:15,y:8}}).setOrigin(0.5);this.layer.add(label);return label;
  }
  private hero(x:number,y:number,scale=1){
    const actor=this.add.container(x,y).setScale(scale);
    const sprite=this.add.sprite(0,0,'hero',0).setOrigin(0.5,this.motionData.originY).setFlipX(true);
    actor.add(sprite);actor.setData('sprite',sprite);this.layer.add(actor);this.activeHero=actor;this.playHero(actor,'idle');return actor;
  }
  private playHero(actor:Phaser.GameObjects.Container,motion:HeroMotion,fast=false){
    const sprite=actor.getData('sprite') as Phaser.GameObjects.Sprite;
    sprite.removeAllListeners(Phaser.Animations.Events.ANIMATION_COMPLETE);this.tweens.killTweensOf(sprite);
    sprite.setScale(1).setAngle(0).setAlpha(1);sprite.anims.timeScale=fast?2.5:1;
    actor.setData('motion',motion);
    if(motion==='knockdown'){
      sprite.play('hero-hit');this.tweens.add({targets:sprite,angle:82,y:18,duration:fast?100:350,ease:'Cubic.easeIn'});return;
    }
    sprite.setY(0).play('hero-'+motion);
    if(motion==='attack'||motion==='hit')sprite.once(Phaser.Animations.Events.ANIMATION_COMPLETE,()=>{if(actor.active)this.playHero(actor,'idle',fast);});
    if(motion==='idle'&&!matchMedia('(prefers-reduced-motion: reduce)').matches)this.tweens.add({targets:sprite,scaleY:1.025,duration:950,yoyo:true,repeat:-1,ease:'Sine.easeInOut'});
  }
  private sunflower(x:number,y:number,scale=1){
    const container=this.add.container(x,y).setScale(scale),g=this.add.graphics();
    g.fillStyle(0x000000,0.17);g.fillEllipse(0,58,86,18);g.lineStyle(12,0x467d55);g.lineBetween(0,12,0,55);
    g.fillStyle(0x56935d);g.fillEllipse(-20,30,44,18);g.fillEllipse(20,43,46,18);
    for(let i=0;i<12;i++){const a=i*Math.PI/6;g.fillStyle(i%2?0xf0bd50:0xffd775);g.fillEllipse(Math.cos(a)*28,Math.sin(a)*28-15,24,26);}
    g.fillStyle(0x76532f);g.fillCircle(0,-15,24);g.fillStyle(0x3d3024);g.fillCircle(-8,-19,3);g.fillCircle(8,-19,3);
    g.lineStyle(2,0xf9d89a);g.beginPath();g.arc(0,-13,9,0.2,2.9);g.strokePath();container.add(g);this.layer.add(container);
    if(!matchMedia('(prefers-reduced-motion: reduce)').matches)this.tweens.add({targets:container,angle:3,duration:850,yoyo:true,repeat:-1,ease:'Sine.easeInOut'});
    return container;
  }
  showVillage(){
    if(!this.layer)return;this.mode='village';this.clear();this.background('village');
    const ring=this.add.circle(667,484,34,0xf6d389,0.2).setStrokeStyle(2,0xf6d389,0.9);
    const actor=this.hero(565,600,1.2);let walking=false;
    const zone=this.add.zone(667,484,150,130).setInteractive({useHandCursor:true});
    zone.on('pointerup',()=>{if(walking)return;walking=true;this.playHero(actor,'walk');this.tweens.add({targets:actor,x:645,duration:500,onComplete:()=>{this.playHero(actor,'idle');walking=false;this.callbacks.npc();}});});
    this.layer.add([ring,zone]);this.label(667,425,'!  Ketua Desa Api');this.label(640,665,'DESA API  /  AULA KETUA DESA',true);
    if(!matchMedia('(prefers-reduced-motion: reduce)').matches)this.tweens.add({targets:ring,alpha:0.4,scale:1.2,duration:1200,yoyo:true,repeat:-1});
  }
  showOutskirts(){
    this.mode='outskirts';this.clear();this.background('outskirts');this.hero(425,580,1.25);
    const flower=this.sunflower(850,520,1.3);flower.setSize(125,155).setInteractive({useHandCursor:true});flower.on('pointerup',()=>this.callbacks.monster());
    this.label(850,410,'Sunflower  ·  Lv. 2');this.label(640,665,'TAMBANG BATU  /  AREA LATIHAN',true);
  }
  showAnimation(motion:HeroMotion){
    this.mode='animation';this.clear();this.background('village');this.layer.add(this.add.rectangle(640,360,1280,720,0x102027,0.25));
    const actor=this.hero(640,565,3);this.playHero(actor,motion);
    const names={idle:'Diam',walk:'Lari',attack:'Serang',hit:'Terkena hit',knockdown:'Jatuh'};
    this.label(640,150,names[motion]+'  /  MODEL 19',false);
    this.label(640,665,motion==='knockdown'?'TRANSISI JATUH NATIVE':'FRAME ASLI SWF  /  12 FPS',true);
    if(motion==='walk')this.tweens.add({targets:actor,x:800,duration:1200,yoyo:true,repeat:-1,ease:'Linear',onYoyo:()=>{(actor.getData('sprite') as Phaser.GameObjects.Sprite).setFlipX(false);},onRepeat:()=>{(actor.getData('sprite') as Phaser.GameObjects.Sprite).setFlipX(true);}});
  }
  playBattle(result:BattleResult,onRound:(round:Round)=>void,onDone:()=>void){
    this.mode='battle';this.clear();this.background('outskirts');this.done=false;
    this.layer.add(this.add.rectangle(640,360,1280,720,0x091c24,0.25));
    const player=this.hero(350,575,1.9),enemy=this.sunflower(920,520,1.65);
    this.label(350,170,'Ninja Baru');this.label(920,170,'Sunflower  ·  Lv. 2');this.label(640,100,'LATIHAN PERTARUNGAN',true);
    const bars=this.add.graphics();this.layer.add(bars);
    const health=(playerHp:number,enemyHp:number)=>{bars.clear();bars.fillStyle(0x102027,0.8);bars.fillRoundedRect(200,208,300,13,6);bars.fillRoundedRect(770,208,300,13,6);bars.fillStyle(0x7dc5a6);bars.fillRoundedRect(200,208,300*playerHp/80,13,6);bars.fillStyle(0xeda260);bars.fillRoundedRect(770,208,300*enemyHp/52,13,6);};health(80,52);
    const fast=matchMedia('(prefers-reduced-motion: reduce)').matches,duration=fast?460:1500;
    this.finish=()=>{
      if(this.done)return;this.done=true;this.time.removeAllEvents();this.tweens.killAll();
      const last=result.rounds.at(-1)!;health(last.playerHp,last.enemyHp);onRound(last);
      this.playHero(player,result.winner==='player'?'idle':'knockdown',fast);
      if(result.winner==='player')this.tweens.add({targets:enemy,angle:82,alpha:0.35,y:enemy.y+35,duration:350});
      onDone();
    };
    let index=0;
    this.timer=this.time.addEvent({delay:duration,repeat:result.rounds.length-1,callback:()=>{
      if(this.done)return;const round=result.rounds[index++];onRound(round);
      if(round.actor==='player'){
        this.playHero(player,'walk',fast);
        this.tweens.add({targets:player,x:770,duration:duration*.19,onComplete:()=>this.playHero(player,'attack',fast)});
        this.time.delayedCall(duration*.76,()=>{this.playHero(player,'walk',fast);const s=player.getData('sprite') as Phaser.GameObjects.Sprite;s.setFlipX(false);this.tweens.add({targets:player,x:350,duration:duration*.21,onComplete:()=>{s.setFlipX(true);this.playHero(player,'idle',fast);}});});
      }else{
        this.tweens.killTweensOf(enemy);this.tweens.add({targets:enemy,x:player.x+140,duration:duration*.23,yoyo:true,hold:duration*.1});
        this.time.delayedCall(duration*.25,()=>this.playHero(player,'hit',fast));
      }
      this.time.delayedCall(duration*.43,()=>{
        health(round.playerHp,round.enemyHp);const target=round.actor==='player'?enemy:player;
        const text=this.add.text(target.x,target.y-120,'−'+round.damage,{fontFamily:'Georgia',fontSize:'35px',color:'#ffe8b1',stroke:'#2c3029',strokeThickness:4}).setOrigin(.5);this.layer.add(text);
        this.tweens.add({targets:text,y:text.y-60,alpha:0,duration:duration*.4,onComplete:()=>text.destroy()});
        this.tweens.add({targets:target,alpha:0.4,duration:70,yoyo:true,repeat:1});
      });
      if(index===result.rounds.length)this.time.delayedCall(duration*.98,()=>this.finish?.());
    }});
  }
  skipBattle(){this.finish?.();}
  get currentMode(){return this.mode;}
}
