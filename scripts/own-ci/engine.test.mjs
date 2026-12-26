import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, writeFile, mkdir, readFile, rm, realpath, copyFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { execFileSync } from 'node:child_process';
import { captureSource, confirmGroupExit, execute, runGate, verifyGate, validatePlan, assertPortFree } from './engine.mjs';
import { createServer } from 'node:net';
const git=(root,args)=>execFileSync('git',args,{cwd:root,encoding:'utf8',env:{...process.env,GIT_CONFIG_GLOBAL:'/dev/null',GIT_CONFIG_NOSYSTEM:'1'}}).trim();
async function fixture(){const root=await mkdtemp(join(tmpdir(),'own-ci-test-'));git(root,['init','-q']);git(root,['config','user.name','Fixture']);git(root,['config','user.email','fixture@example.invalid']);git(root,['config','core.hooksPath','/dev/null']);await writeFile(join(root,'source.txt'),'original\n');await mkdir(join(root,'scripts/own-ci'),{recursive:true});await copyFile(new URL('./network.mjs',import.meta.url),join(root,'scripts/own-ci/network.mjs'));git(root,['add','source.txt','scripts/own-ci/network.mjs']);git(root,['commit','-qm','fixture']);return root;}
const plan={schema:1,project:'fixture',steps:[{id:'test',cwd:'.',command:'{{node}}',args:['-e','console.log("real execution")'],timeoutMs:10000}],artifacts:[],ports:[],env:{}};
test('full execution creates a verifiable proof for a clean exact source',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const proof=await runGate({root,state,plan});assert.equal(proof.status,'passed');assert.equal((await verifyGate({root,state,plan})).status,'passed');assert.equal(await readFile(join(root,'source.txt'),'utf8'),'original\n');});
test('a failing command invalidates any previous successful proof',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));await runGate({root,state,plan});const broken={...plan,steps:[{...plan.steps[0],args:['-e','process.exit(7)']}]};assert.equal((await runGate({root,state,plan:broken})).status,'failed');await assert.rejects(verifyGate({root,state,plan:broken}));});
test('changed source, head and plan cannot reuse the proof',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));await runGate({root,state,plan});await writeFile(join(root,'source.txt'),'changed\n');await assert.rejects(verifyGate({root,state,plan}));git(root,['add','source.txt']);git(root,['commit','-qm','new source']);await assert.rejects(verifyGate({root,state,plan}));await assert.rejects(verifyGate({root,state,plan:{...plan,project:'different'}}));});
test('an empty or merge commit with the proven tree reuses the proof',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));await runGate({root,state,plan});git(root,['commit','-q','--allow-empty','-m','same tree']);assert.equal((await verifyGate({root,state,plan})).status,'passed');await writeFile(join(root,'source.txt'),'changed\n');git(root,['commit','-qam','new tree']);await assert.rejects(verifyGate({root,state,plan}));});
test('a scoped plan records its base in the proof and must match on verify',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const scoped={...plan,scope:{base:'a'.repeat(40),tests:['Tests/A.swift']}};const proof=await runGate({root,state,plan:scoped});assert.deepEqual(proof.scope,scoped.scope);assert.equal((await verifyGate({root,state,plan:scoped})).status,'passed');await assert.rejects(verifyGate({root,state,plan}));await assert.rejects(verifyGate({root,state,plan:{...scoped,scope:{...scoped.scope,tests:[]}}}));});
test('tampered log is rejected',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const proof=await runGate({root,state,plan});const pointer=JSON.parse(await readFile(join(state,'latest.json'),'utf8'));await writeFile(join(state,pointer.run,proof.steps[0].log),'forged\n');await assert.rejects(verifyGate({root,state,plan}),/hash/i);});
test('time expiry and future timestamps are rejected',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const proof=await runGate({root,state,plan});await assert.rejects(verifyGate({root,state,plan,now:Date.parse(proof.finishedAt)+21600001}),/expir/i);await assert.rejects(verifyGate({root,state,plan,now:Date.parse(proof.startedAt)-60000}),/future/i);});
test('manifest cannot escape the isolated workspace or omit required steps',()=>{assert.throws(()=>validatePlan({...plan,steps:[]}));assert.throws(()=>validatePlan({...plan,steps:[{...plan.steps[0],cwd:'../real'}]}));assert.throws(()=>validatePlan({...plan,artifacts:[{path:'../secret'}]}));});
test('timeout fails the real child process',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const logFile=join(root,'timeout.log');const result=await execute({command:process.execPath,args:['-e','setTimeout(()=>{},10000)'],timeoutMs:50},{cwd:root,env:{PATH:process.env.PATH},logFile});assert.equal(result.timedOut,true);assert.notEqual(result.exitCode,0);});
test('wildcard listeners cannot be mistaken for a free loopback port',async()=>{const server=createServer();await new Promise(r=>server.listen({host:'0.0.0.0',port:0},r));const port=server.address().port;try{await assert.rejects(assertPortFree(port));}finally{await new Promise(r=>server.close(r));}await assertPortFree(port);});
test('missing steps, failed cleanup and incomplete reports cannot verify',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));await runGate({root,state,plan});const pointer=JSON.parse(await readFile(join(state,'latest.json'),'utf8'));const file=join(state,pointer.run,'proof.json');const good=await readFile(file,'utf8');for(const mutate of [p=>{p.steps=[];},p=>{p.cleanup.passed=false;},p=>{p.steps[0].exitCode=7;},p=>{p.status='running';}]){const p=JSON.parse(good);mutate(p);await writeFile(file,JSON.stringify(p));await assert.rejects(verifyGate({root,state,plan}));}await writeFile(file,good);assert.equal((await verifyGate({root,state,plan})).status,'passed');});
test('bad and tampered required unit artifacts are rejected',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const report={success:true,numPassedTests:2,numFailedTests:0,numPendingTests:0,testResults:[{name:'fixture.test.ts',assertionResults:[{status:'passed',fullName:'first'},{status:'passed',fullName:'second'}]}]};const full={...plan,steps:[{...plan.steps[0],args:['-e',`require('fs').writeFileSync('result.json',JSON.stringify(${JSON.stringify(report)}))`]}],artifacts:[{path:'result.json',type:'vitest',minimumPassed:2}]};const proof=await runGate({root,state,plan:full});assert.equal(proof.status,'passed');await verifyGate({root,state,plan:full});const pointer=JSON.parse(await readFile(join(state,'latest.json'),'utf8'));await writeFile(join(state,pointer.run,proof.artifacts[0].stored),'{}');await assert.rejects(verifyGate({root,state,plan:full}),/hash/i);const bad={...full,steps:[{...full.steps[0],args:['-e',`require('fs').writeFileSync('result.json',JSON.stringify({...${JSON.stringify(report)},numFailedTests:1}))`]}]};assert.equal((await runGate({root,state,plan:bad})).status,'failed');});
test('a lock for an active process prevents verification',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));await runGate({root,state,plan});await writeFile(join(state,'running.json'),JSON.stringify({pid:process.pid}));await assert.rejects(verifyGate({root,state,plan}),/running|interrupted/i);await assert.rejects(runGate({root,state,plan}),/running/i);});
test('tracked private environment files block execution',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));await writeFile(join(root,'.env'),'SYNTHETIC_VALUE=fixture\n');git(root,['add','.env']);git(root,['commit','-qm','fixture env']);const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const proof=await runGate({root,state,plan});assert.equal(proof.status,'failed');assert.match(proof.errors.join(' '),/environment file/);assert.equal(proof.steps.length,0);});
test('external HTTP and raw TCP are denied in guarded steps',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));for(const script of ["require('node:http').get('http://example.com')","require('node:net').connect({host:'8.8.8.8',port:53})"]){const proof=await runGate({root,state,plan:{...plan,steps:[{...plan.steps[0],args:['-e',script]}]}});assert.equal(proof.status,'failed');assert.equal(proof.steps[0].exitCode,1);}});
test('skip identity cannot change while retaining the same count',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const make=name=>({...plan,steps:[{...plan.steps[0],args:['-e',`require('fs').writeFileSync('result.json',JSON.stringify({success:true,numPassedTests:2,numFailedTests:0,numPendingTests:1,testResults:[{name:'tests/example.test.ts',assertionResults:[{status:'passed',fullName:'first'},{status:'passed',fullName:'second'},{status:'pending',fullName:${JSON.stringify(name)}}]}]}))`]}],artifacts:[{path:'result.json',type:'vitest',minimumPassed:2,allowedSkipped:1,allowedSkips:[{file:'tests/example.test.ts',title:'existing exclusion'}]}]});assert.equal((await runGate({root,state,plan:make('existing exclusion')})).status,'passed');assert.equal((await runGate({root,state,plan:make('newly skipped regression')})).status,'failed');});
test('zero discovered TAP cases cannot pass a required test step',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const proof=await runGate({root,state,plan:{...plan,steps:[{...plan.steps[0],args:['--test','--test-reporter=tap'],tapMinimum:1}]}});assert.equal(proof.status,'failed');assert.match(proof.errors.join(' '),/TAP/);});
test('altering tracked source inside isolated checkout cannot certify the original commit',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const proof=await runGate({root,state,plan:{...plan,steps:[{...plan.steps[0],args:['-e',"require('fs').writeFileSync('source.txt','altered')"]}]}});assert.equal(proof.status,'failed');assert.match(proof.errors.join(' '),/workspace|source/i);assert.equal(await readFile(join(root,'source.txt'),'utf8'),'original\n');});
test('ambient git environment cannot redirect source capture',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const expected=git(root,['rev-parse','HEAD']);const previous=process.env.GIT_DIR;process.env.GIT_DIR=join(root,'nonexistent.git');try{const actual=await captureSource(root);assert.equal(actual.head,expected);}finally{if(previous===undefined)delete process.env.GIT_DIR;else process.env.GIT_DIR=previous;}});
test('tracked symlinks cannot expose paths outside the snapshot',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const outside=await mkdtemp(join(tmpdir(),'own-ci-outside-'));t.after(()=>rm(outside,{recursive:true,force:true}));await writeFile(join(outside,'private'),'synthetic\n');execFileSync('ln',['-s',join(outside,'private'),join(root,'external')]);git(root,['add','external']);git(root,['commit','-qm','fixture link']);const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const proof=await runGate({root,state,plan});assert.equal(proof.status,'failed');assert.match(proof.errors.join(' '),/symlink/i);});
test('stale locks fail closed without removing another attempt lock',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const lock=JSON.stringify({pid:2147483647});await writeFile(join(state,'running.json'),lock);await assert.rejects(runGate({root,state,plan}),/interrupted|stale/i);assert.equal(await readFile(join(state,'running.json'),'utf8'),lock);});
test('Playwright expected status requires an actual completed attempt',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const report={config:{projects:[{name:'desktop'}]},errors:[],suites:[{specs:[{id:'case-1',file:'fixture.spec.ts',title:'must run',tests:[{projectName:'desktop',status:'expected',results:[]}]}]}]};const fake={...plan,steps:[{...plan.steps[0],args:['-e',`require('fs').writeFileSync('result.json',JSON.stringify(${JSON.stringify(report)}))`]}],artifacts:[{path:'result.json',type:'playwright',projects:['desktop'],minimumPassed:1}]};const proof=await runGate({root,state,plan:fake});assert.equal(proof.status,'failed');});
test('a preexisting test report cannot certify a fresh run',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const report={success:true,numPassedTests:1,numFailedTests:0,numPendingTests:0,testResults:[{name:'old.test.ts',assertionResults:[{status:'passed',fullName:'old result'}]}]};await writeFile(join(root,'result.json'),JSON.stringify(report));git(root,['add','result.json']);git(root,['commit','-qm','old report']);const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const proof=await runGate({root,state,plan:{...plan,artifacts:[{path:'result.json',type:'vitest',minimumPassed:1}]}});assert.equal(proof.status,'failed');assert.match(proof.errors.join(' '),/preexisting|fresh/i);});
test('a skipped browser attempt cannot count as a passed scenario',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const report={config:{projects:[{name:'desktop'}]},errors:[],suites:[{specs:[{id:'case-1',file:'fixture.spec.ts',title:'must run',tests:[{projectName:'desktop',status:'expected',results:[{status:'skipped',retry:0}]}]}]}]};const fake={...plan,steps:[{...plan.steps[0],args:['-e',`require('fs').writeFileSync('result.json',JSON.stringify(${JSON.stringify(report)}))`]}],artifacts:[{path:'result.json',type:'playwright',projects:['desktop'],minimumPassed:1}]};assert.equal((await runGate({root,state,plan:fake})).status,'failed');});

test('Darwin post-exit cleanup recognizes only an empty or fully zombie process group', async()=>{
  const {processGroupHasNoLiveMembers}=await import('./engine.mjs');
  assert.equal(processGroupHasNoLiveMembers('',12345),true);
  assert.equal(processGroupHasNoLiveMembers(' 99 12345 501 Z\n 100 12345 501 ZN',12345),true);
  assert.equal(processGroupHasNoLiveMembers(' 99 12345 501 S',12345),false);
  assert.equal(processGroupHasNoLiveMembers(' 99 12345 0 R',12345),false);
  assert.equal(processGroupHasNoLiveMembers(' 99 12346 501 S',12345),true);
  assert.throws(()=>processGroupHasNoLiveMembers('unexpected ps format',12345));
});

test('post-exit cleanup waits for an observed transient process, never treats it as dead',async()=>{
 const {confirmGroupExit}=await import('./engine.mjs');let probes=0,pauses=0;
 assert.equal(confirmGroupExit(12345,{snapshot:()=>++probes<3?'99 12345 501 ?E':'',pause:()=>pauses++}),true);
 assert.equal(probes,3);assert.equal(pauses,2);
});
test('post-exit cleanup remains fail-closed for a live or uninspectable process group',async()=>{
 const {confirmGroupExit}=await import('./engine.mjs');let probes=0;
 assert.equal(confirmGroupExit(12345,{snapshot:()=>{probes++;return '99 12345 501 S';},pause:()=>{}}),false);assert.equal(probes,20);
 assert.throws(()=>confirmGroupExit(12345,{snapshot:()=>{throw Error('ps denied');},pause:()=>{}}),/ps denied/);
 assert.throws(()=>confirmGroupExit(12345,{snapshot:()=>'?E unknown',pause:()=>{}}),/Cannot verify/);
});

test('guarded fetch preserves Promise rejection semantics for best-effort side effects',async t=>{
 const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));
 const script="const assert=require('node:assert/strict');let pending;assert.doesNotThrow(()=>{pending=fetch('https://example.invalid/never-send')});assert(pending instanceof Promise);pending.then(()=>{throw Error('External request escaped')},error=>{assert.match(error.message,/EXTERNAL_NETWORK_BLOCKED/);console.log('Promise rejection preserved; no request sent')});";
 const result=await runGate({root,state,plan:{...plan,steps:[{...plan.steps[0],args:['-e',script]}]}});assert.equal(result.status,'passed');
});

test('owned run payload is removed while completed and failed evidence stays readable', async t => {
  const root = await fixture();
  t.after(() => rm(root, { recursive: true, force: true }));
  const state = await realpath(await mkdtemp(join(tmpdir(), 'own-ci-proof-')));
  t.after(() => rm(state, { recursive: true, force: true }));
  const make = exitCode => ({
    ...plan,
    steps: [{
      ...plan.steps[0],
      args: ['-e', `require('fs').writeFileSync('result.json','{"result":1}'); process.exit(${exitCode});`],
    }],
    artifacts: [{ path: 'result.json', type: 'json' }],
  });
  const latest = async () => join(state, JSON.parse(await readFile(join(state, 'latest.json'), 'utf8')).run);
  const passed = await runGate({ root, state, plan: make(0) });
  const success = await latest();
  assert.equal(passed.status, 'passed');
  await assert.rejects(readFile(join(success, 'workspace', 'source.txt')), { code: 'ENOENT' });
  assert.equal((await verifyGate({ root, state, plan: make(0) })).status, 'passed');
  const failed = await runGate({ root, state, plan: make(7) });
  const failure = await latest();
  assert.equal(failed.status, 'failed');
  await assert.rejects(readFile(join(failure, 'workspace', 'result.json')), { code: 'ENOENT' });
  assert.equal(await readFile(join(failure, 'artifacts', 'diagnostic-0-result.json'), 'utf8'), '{"result":1}');
  assert.equal(await readFile(join(failure, failed.steps[0].log), 'utf8'), '');
  assert.equal(await readFile(join(success, passed.artifacts[0].stored), 'utf8'), '{"result":1}');
  assert.equal(await readFile(join(root, 'source.txt'), 'utf8'), 'original\n');
});

test('failed runs preserve the workspace while a detached build can still write', async t => {
  const root = await fixture();
  const state = await realpath(await mkdtemp(join(tmpdir(), 'own-ci-build-groups-')));
  let pgid;
  t.after(async () => {
    if (pgid) {
      try { process.kill(-pgid, 'SIGKILL'); }
      catch (error) { if (error.code !== 'ESRCH') throw error; }
      assert.ok(confirmGroupExit(pgid));
    }
    await rm(state, { recursive: true, force: true });
    await rm(root, { recursive: true, force: true });
  });
  const code = `
    const { spawn } = require('node:child_process');
    const { writeFileSync } = require('node:fs');
    const { join } = require('node:path');
    const groups = process.env.HOP_BUILD_GROUP_DIRECTORY;
    const build = spawn(process.execPath, ['-e', 'setTimeout(() => {}, 60000)'], { detached: true, stdio: 'ignore' });
    build.unref();
    writeFileSync(join(groups, 'group-fixture'), String(build.pid) + '\\n');
    console.log(build.pid);
    process.exitCode = 1;
  `;
  const runPlan = { ...plan, steps: [{ ...plan.steps[0], args: ['-e', code] }] };
  const proof = await runGate({ root, state, plan: runPlan });
  const pointer = JSON.parse(await readFile(join(state, 'latest.json'), 'utf8'));
  const directory = join(state, pointer.run);
  pgid = Number(await readFile(join(directory, proof.steps[0].log), 'utf8'));
  assert.ok(pgid > 0);
  assert.equal(proof.status, 'failed');
  assert.equal(proof.cleanup.payloadRemoved, undefined);
  assert.match(proof.errors.join(' '), /Detached build process cleanup/);
  assert.equal(await readFile(join(directory, 'workspace', 'source.txt'), 'utf8'), 'original\n');
});

test('an incomplete detached build receipt blocks workspace deletion', async t => {
  const root = await fixture();
  const state = await realpath(await mkdtemp(join(tmpdir(), 'own-ci-build-receipt-')));
  t.after(() => rm(root, { recursive: true, force: true }));
  t.after(() => rm(state, { recursive: true, force: true }));
  const code = `require('fs').writeFileSync(require('path').join(process.env.HOP_BUILD_GROUP_DIRECTORY, 'group-fixture'), '');`;
  const runPlan = { ...plan, steps: [{ ...plan.steps[0], args: ['-e', code] }] };
  const proof = await runGate({ root, state, plan: runPlan });
  assert.equal(proof.status, 'failed');
  assert.equal(proof.cleanup.payloadRemoved, undefined);
  assert.match(proof.errors.join(' '), /Incomplete build group receipt/);
});
test('steps do not see an rm wrapper put first in PATH',async t=>{const root=await fixture();t.after(()=>rm(root,{recursive:true,force:true}));const state=await realpath(await mkdtemp(join(tmpdir(),'own-ci-proof-')));t.after(()=>rm(state,{recursive:true,force:true}));const original=process.env.PATH;t.after(()=>{process.env.PATH=original;});process.env.PATH='/Users/someone/.tools/rm-guard/0123abcd:/Users/someone/.tools/rm-guard/:'+original;const check='const dirs=process.env.PATH.split(":");if(dirs.some(d=>d.includes("/.tools/rm-guard"))||!dirs.includes("/usr/bin"))process.exit(9)';const proof=await runGate({root,state,plan:{...plan,steps:[{...plan.steps[0],args:['-e',check]}]}});assert.equal(proof.status,'passed');});
