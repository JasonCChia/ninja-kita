import quest from './first-quest.json' with {type:'json'};
export type QuestStatus = 'available' | 'accepted' | 'complete' | 'claimed';
export interface Round { turn: number; actor: 'player' | 'sunflower'; damage: number; playerHp: number; enemyHp: number }
export interface BattleResult { version: 1; seed: number; winner: 'player' | 'sunflower'; rounds: Round[] }
export interface Save { version: 1; entered: boolean; quest: QuestStatus; exp: number; stones: number; coupons: number; packs: number; battles: number; lastBattle: BattleResult | null }
export const SAVE_KEY = 'ninja-kita-native:v1';
export const initialSave = (): Save => ({version:1, entered:false, quest:'available', exp:0, stones:0, coupons:0, packs:0, battles:0, lastBattle:null});
export const REWARD = {exp:quest.reward.exp, stones:quest.reward.stones, coupons:quest.reward.coupons, packs:quest.reward.itemCount} as const;
export type Action = {type:'enter' | 'accept' | 'talk' | 'claim'} | {type:'battle'; result:BattleResult};

// Prototype boundary: deterministic local battle fixture, not the Java combat formula.
export function simulateBattle(seed=111): BattleResult {
  let state = seed >>> 0, playerHp = 80, enemyHp = 52;
  const rounds: Round[] = [];
  const random = () => { state = (Math.imul(state,1664525)+1013904223)>>>0; return state / 4294967296; };
  for (let turn=1; turn<=40 && playerHp>0 && enemyHp>0; turn++) {
    const actor = turn%2 ? 'player' : 'sunflower';
    const damage = actor==='player' ? 9+Math.floor(random()*5) : 5+Math.floor(random()*4);
    if (actor==='player') enemyHp=Math.max(0,enemyHp-damage); else playerHp=Math.max(0,playerHp-damage);
    rounds.push({turn,actor,damage,playerHp,enemyHp});
  }
  return {version:1,seed,winner:enemyHp===0?'player':'sunflower',rounds};
}
export function reduce(save: Save, action: Action): Save {
  if (action.type==='enter') return {...save,entered:true};
  if (!save.entered) return save;
  if (action.type==='accept' && save.quest==='available') return {...save,quest:'accepted'};
  if (action.type==='talk' && save.quest==='accepted') return {...save,quest:'complete'};
  if (action.type==='claim' && save.quest==='complete') return {...save,quest:'claimed',exp:save.exp+REWARD.exp,stones:save.stones+REWARD.stones,coupons:save.coupons+REWARD.coupons,packs:save.packs+REWARD.packs};
  if (action.type==='battle' && save.quest==='claimed') return {...save,battles:save.battles+1,lastBattle:action.result};
  return save;
}
export function restore(raw: string | null): Save {
  if (!raw) return initialSave();
  try {
    const value: unknown = JSON.parse(raw);
    if (!value || typeof value!=='object') return initialSave();
    const s=value as Record<string,unknown>;
    if(s.version!==1 || typeof s.entered!=='boolean' || !['available','accepted','complete','claimed'].includes(String(s.quest))) return initialSave();
    for(const field of ['exp','stones','coupons','packs','battles']) if(!Number.isSafeInteger(s[field]) || Number(s[field])<0) return initialSave();
    // Reject inconsistent intermediate states; this is local prototype data, not server authority.
    if(s.quest!=='claimed' && ['exp','stones','coupons','packs','battles'].some(field=>s[field]!==0)) return initialSave();
    const result = {...initialSave(),...s,lastBattle:null} as Save;
    if(s.lastBattle && typeof s.lastBattle==='object') {
      const b=s.lastBattle as Record<string,unknown>;
      if(b.version===1 && Number.isSafeInteger(b.seed)) result.lastBattle=simulateBattle(Number(b.seed));
    }
    return result;
  } catch { return initialSave(); }
}
