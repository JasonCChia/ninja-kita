import {test} from 'node:test';
import assert from 'node:assert/strict';
import {initialSave,reduce,simulateBattle,restore} from './model.js';
test('quest rewards require dialogue and are awarded once',()=>{
  let save=initialSave();
  assert.equal(reduce(save,{type:'claim'}),save);
  save=reduce(save,{type:'enter'});
  save=reduce(save,{type:'accept'});
  assert.equal(reduce(save,{type:'claim'}),save);
  save=reduce(save,{type:'talk'});
  save=reduce(save,{type:'claim'});
  assert.deepEqual([save.exp,save.stones,save.coupons,save.packs],[5,100,10,1]);
  assert.equal(reduce(save,{type:'claim'}),save);
});
test('battle gate and deterministic replay survive save/load',()=>{
  const result=simulateBattle(111);
  assert.deepEqual(result,simulateBattle(111));
  assert.equal(result.rounds.at(-1)?.enemyHp,0);
  assert.ok(result.rounds.every(r=>r.playerHp>=0 && r.enemyHp>=0));
  const blocked=initialSave();assert.equal(reduce(blocked,{type:'battle',result}),blocked);
  let save=initialSave();for(const type of ['enter','accept','talk','claim'] as const)save=reduce(save,{type});
  save=reduce(save,{type:'battle',result});assert.deepEqual(restore(JSON.stringify(save)),save);
});
test('corrupt saves and unsupported versions reset safely',()=>{
  for(const value of ['no json','null','{"version":2}',JSON.stringify({...initialSave(),stones:-1})]) assert.deepEqual(restore(value),initialSave());
});
