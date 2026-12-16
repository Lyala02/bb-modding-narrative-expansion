"""Source-bound artifact story, illustration, inventory art and native tooltip review.

The World/DCD/battle/stash edges are the explicit acquisition harness fixtures.
Chromium executes the installed native event/tooltip frontend, never the game.
All generated drivers, private native resources, failures and screenshots stay
inside a fresh owning artifacts/browser-tests directory. No server is started.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import struct
import subprocess
import artifact_content
import compile_content as content_api

ROOT = Path(__file__).resolve().parents[1]
KEYS = artifact_content.KEYS
PROFILES = ('Rumor', 'Investigation', 'Approach', 'Victory', 'Defeat', 'Reward',
            'FullStash', 'NoSurvivor', 'Blocked', 'Pending', 'Uncertain', 'Closed',
            'PendingSettlement', 'CompanyBusy', 'RecordsUnavailable', 'RecordsCapacity',
            'PlacedReceipt', 'WithdrawReceipt')
RECEIPTS = ('rumor_accept', 'rumor_decline', 'investigation_accept',
            'investigation_decline', 'keep', 'leave')
SIZES = [{'scale': 8, 'width': 1024, 'height': 768},
         {'scale': 10, 'width': 1280, 'height': 800},
         {'scale': 12, 'width': 1600, 'height': 1000},
         {'scale': 14, 'width': 1920, 'height': 1080},
         {'scale': 16, 'width': 2560, 'height': 1440},
         {'scale': 20, 'width': 3840, 'height': 2160}]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def source():
    return {p.relative_to(ROOT).as_posix(): digest(p)
            for name in ('mod', 'content', 'tools', 'tests', 'assets-source')
            for p in sorted((ROOT / name).rglob('*'))
            if p.is_file() and '__pycache__' not in p.parts}


def one_prefixed(stdout, prefix):
    values = [line[len(prefix):] for line in stdout.splitlines() if line.startswith(prefix)]
    if len(values) != 1:
        raise ValueError('Expected exactly one exporter record: ' + prefix)
    return json.loads(values[0])


def checked_events(export, items):
    rows = json.loads((ROOT / 'content/artifact_stories.json').read_text(encoding='utf-8-sig'))['stories']
    definitions = {r['key']: r for r in rows}
    if tuple(definitions) != KEYS or set(items) != set(KEYS):
        raise ValueError('The eleven source stories and actual production item catalogue must agree')
    if export['native_gameplay_accepted'] or export['human_taste_accepted']:
        raise ValueError('Offline fixtures cannot grant native gameplay or human taste acceptance')
    expected = {(key, profile) for key in KEYS for profile in (*PROFILES, *RECEIPTS)}
    expected |= {(key,'alternate') for key,row in definitions.items() if 'alternate' in row}
    expected |= {(key,profile) for key,row in definitions.items() if 'followup' in row for profile in ('Followup','followup_receipt')}
    events = export['events']
    actual = [(e['source_event'], e['profile']) for e in events]
    if len(actual) != len(expected) or len(set(actual)) != len(actual) or set(actual) != expected:
        raise ValueError('Missing, duplicated or unexpected artifact presentation profile')
    if export['literal_boundary_checks'] != len(expected):
        raise ValueError('Every production presentation must cross the actual literal boundary')
    reward_profiles = ('Reward', 'FullStash', 'NoSurvivor', 'CompanyBusy', 'RecordsUnavailable', 'RecordsCapacity')
    blocked_claims = ('FullStash', 'CompanyBusy', 'RecordsUnavailable', 'RecordsCapacity')
    fallback_text = {
        'Blocked': 'You call the men back. This will have to wait until the company is ready.',
        'Pending': 'The company cannot find a way to the place from here. You keep the directions and return to the road.',
        'PendingSettlement': 'There is still business to settle over the recovery. You leave it until the company can attend to it.',
        'Uncertain': 'You gather the company and take your leave.',
        'Closed': 'You have no further business here today. The company moves on.'}
    warnings = {
        'Blocked': 'Not ready. Bring six deployed brothers; finish contracts and escorts, and dismiss guests. Nothing awarded.',
        'Pending': 'No reachable site. Investigate later; nothing spent or recovered.',
        'PendingSettlement': 'Return after one day to settle the recovery. Nothing issued yet.',
        'Uncertain': 'Recovery unconfirmed. Keep anything received; further claims are suspended.',
        'FullStash': 'No room in the stash. Free one slot to collect; nothing issued.',
        'CompanyBusy': 'Cannot collect yet. Return when the company is ready; nothing issued.',
        'RecordsUnavailable': "Cannot collect yet. The surviving participants' records are unavailable. Nothing issued.",
        'RecordsCapacity': "Cannot collect yet. The surviving participants' records are unavailable. Nothing issued."}
    for event in events:
        key, profile = event['source_event'], event['profile']
        row, item = definitions[key], items[key]
        if event['id'] != 'event.ne_artifact_' + key + '.' + profile or event['title'] != row['name']:
            raise ValueError('Artifact identity/title drift: ' + event['id'])
        if item['Name'] != row['name'] or not item['Rule'] or 'measured item-specific' in item['Rule']:
            raise ValueError('The presentation must use the real production item rule: ' + key)
        prefix = '[img]gfx/ui/events/ne_artifact_' + key + '.png[/img]'
        prompt = event['prompt']
        if not prompt.startswith(prefix):
            raise ValueError('Artifact presentation lost its source-owned illustration: ' + event['id'])
        body = prompt[len(prefix):]
        stage_text = {'Rumor': 'rumor', 'Investigation': 'investigation', 'Approach': 'approach',
                      'Victory': 'victory', 'Defeat': 'defeat', 'Reward': 'reward',
                      'FullStash': 'reward', 'NoSurvivor': 'reward', 'CompanyBusy': 'reward',
                      'RecordsUnavailable': 'reward', 'RecordsCapacity': 'reward'}
        if profile in stage_text:
            expected_text = row['text'][stage_text[profile]]
            if body != expected_text:
                raise ValueError('Generated narrative differs from current authored JSON: ' + event['id'])
        elif profile in fallback_text and body != fallback_text[profile]:
            raise ValueError('Plain fallback narrative drift: ' + event['id'])
        elif profile == 'PlacedReceipt' and body != row['text']['investigation_accept'] + '\n\nYou mark ' + row['site_name'] + ' on the company map.':
            raise ValueError('Actual placement receipt mixed gameplay instructions into narrative')
        elif profile == 'WithdrawReceipt' and body != 'The company leaves ' + row['site_name'] + ' without entering the occupied ground.':
            raise ValueError('Actual withdrawal receipt mixed award metadata into narrative')
        elif profile in RECEIPTS and body != row['text'][profile]:
            raise ValueError('Configured receipt drift: ' + event['id'])
        elif profile == 'alternate' and body != row['alternate']['text']:
            raise ValueError('Configured alternate receipt drift')
        elif profile in ('Followup','followup_receipt') and body != row['followup']['text' if profile=='Followup' else 'receipt']:
            raise ValueError('Configured earned recollection drift')
        expected_list = [{'id': 10+i, 'icon': 'ui/icons/'+icon+'.png', 'text': text}
                         for i,(icon,text) in enumerate(item['Stats'])] if profile in reward_profiles else []
        if profile in reward_profiles:
            expected_list.insert(0, {'id': 9, 'icon': 'ui/icons/special.png', 'text': item['Rule']})
        if profile in warnings:
            expected_list.append({'id': 90, 'icon': 'ui/icons/warning.png', 'text': warnings[profile]})
        if event.get('list',[]) != expected_list or any(choice.get('list',[]) != expected_list for choice in event['choices']):
            raise ValueError('Production stat rows lost their native list structure: '+event['id'])
        labels = row['choices']
        wanted = {'Rumor': [('AcceptRumor', labels['rumor_accept']), ('DeclineRumor', labels['rumor_decline'])],
                  'Investigation': [('Place', labels['investigation_accept']), ('DeclineInvestigation', labels['investigation_decline'])],
                  'Approach': [('Fight', labels['fight']), ('Withdraw', labels['withdraw'])]}.get(profile)
        if profile=='Followup':wanted=[('Remember',row['followup']['label'])]
        if profile in reward_profiles:
            wanted = [] if profile in blocked_claims else [('Keep', labels['keep'])]
            if 'alternate' in row:
                wanted.append(('Alternate', row['alternate']['label']))
            wanted += [('Leave', labels['leave']), ('Close', 'Decide later.')]
        if wanted is None:
            wanted = [('Close', 'Back to the road.')]
        if [(c['id'], c['label']) for c in event['choices']] != wanted:
            raise ValueError('Actual production option admission differs: ' + event['id'])
        for choice in event['choices']:
            if choice['text'] != prompt or choice['next'] or choice['variants']:
                raise ValueError('Browser choice fixture does not preserve its exported presentation')
        if any(re.search(r'%[A-Za-z][A-Za-z0-9_]*%', text)
               for text in [prompt, *[c['label'] for c in event['choices']]]):
            raise ValueError('Unresolved authored formatting token: ' + event['id'])
    return events


def resources(items, allow_missing):
    records = []
    for key in KEYS:
        icon = items[key]['Icon']
        if '..' in icon or not re.fullmatch(r'(armor|weapons/(melee|ranged)|shields|accessory)/ne_[a-z_]+', icon):
            raise ValueError('Unexpected production inventory icon path')
        for relative in ('gfx/ui/events/ne_artifact_' + key + '.png',
                         'gfx/ui/items/' + icon + '.png', 'gfx/ui/items/' + icon + '_70x70.png'):
            path = ROOT / 'mod' / relative
            record = {'artifact': key, 'path': 'mod/' + relative, 'exists': path.is_file()}
            if path.is_file():
                data = path.read_bytes()
                if data[:8] != b'\x89PNG\r\n\x1a\n' or data[12:16] != b'IHDR':
                    raise ValueError('Invalid PNG header: ' + relative)
                record.update(sha256=digest(path), width=struct.unpack('>I', data[16:20])[0],
                              height=struct.unpack('>I', data[20:24])[0])
                if not record['width'] or not record['height']:
                    raise ValueError('Empty PNG dimensions: ' + relative)
                if relative.endswith('_70x70.png') and (record['width'], record['height']) != (70, 70):
                    raise ValueError('Small inventory icon must be 70x70: ' + relative)
            elif not allow_missing:
                raise ValueError('Missing current artifact artwork: ' + relative)
            records.append(record)
    return records


# The semantic harness intentionally has a fake catalogue. Reload only the real
# item adapter after those tests, before the existing browser exporter renders.
# No production files or prior fixtures are rewritten to make the review pass.
EXPORTER = r'''
local root=vargv[0], originalDofile=::dofile;
::dofile=function(file,retval=false){
    local result=originalDofile(file,retval);
    if(file==root+"/tests/012-artifact-stories-harness.nut")
        originalDofile(root+"/mod/narrative_expansion_stage1/integration/artifacts.nut");
    return result;
};
loadfile(root+"/tests/browser-artifact-stories.nut").acall([getroottable(),root,vargv[1]]);
print("ARTIFACT_ITEMS_JSON:"+::json(::NarrativeExpansion.Artifacts.Items)+"\n");
local tips={};
foreach(key,item in ::NarrativeExpansion.Artifacts.Items)
    tips[key] <- ::NarrativeExpansion.Artifacts.tooltip({m={NEArtifactKey=key}},[]);
print("ARTIFACT_TOOLTIPS_JSON:"+::json(tips)+"\n");
'''


BROWSER = r'''
'use strict';
const fs=require('fs'),path=require('path'),assert=require('assert'),Module=require('module');
const config=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));
const {chromium}=require(config.playwrightModule);
const events=JSON.parse(fs.readFileSync(path.join(config.output,'events.json'),'utf8'));
const items=JSON.parse(fs.readFileSync(path.join(config.output,'items.json'),'utf8'));
const tips=JSON.parse(fs.readFileSync(path.join(config.output,'tooltips.json'),'utf8'));
const report={status:'failed',nativeGameplayAccepted:false,humanTasteAccepted:false,
 mode:'native-event-and-tooltip-frontend-artifact-fixtures',cases:[],runtimeErrors:[],sizes:config.sizes};
const origin='http://127.0.0.1:49828';
async function inventory(context){
 const page=await context.newPage(),errors=[];
 page.setDefaultTimeout(5000);page.on('pageerror',e=>errors.push(e.stack||e.message));
 page.on('console',m=>{if(m.type()==='error')errors.push(m.text());});
 await page.route('**/*',async route=>{
  const url=new URL(route.request().url());
  if(url.origin!==origin){errors.push('Unexpected network request '+url.href);return route.abort();}
  const name=decodeURIComponent(url.pathname).replace(/^\/+/, '').replace(/^data\//,'');
  if(name==='__inventory')return route.fulfill({contentType:'text/html',body:'<style>body{margin:0;background:#211c15}.root-screen{position:absolute;inset:0}</style><div class="root-screen"><div id="slot" style="position:absolute;left:45%;top:45%;width:70px;height:70px"><img id="small" width="70" height="70"></div><img id="large" style="position:absolute;left:12px;bottom:12px;max-width:140px;max-height:140px"></div>'});
  const base=name.startsWith('gfx/ui/items/')&&name.includes('/ne_')?path.join(config.root,'mod'):path.join(config.reference,'vanilla');
  const file=path.resolve(base,name);
  if(!file.startsWith(path.resolve(base)+path.sep)||!fs.existsSync(file)){errors.push('Missing tooltip resource '+name);return route.fulfill({status:404,body:'Missing'});}
  let body=fs.readFileSync(file);
  if(/\.(css|js)$/.test(file))body=body.toString().replace(/coui:\/\/(?:data\/)?/g,origin+'/').replace(/@import\s+url\([^)]*H:[^)]*\);/g,'');
  return route.fulfill({body,contentType:{'.css':'text/css','.js':'text/javascript','.png':'image/png','.ttf':'font/ttf'}[path.extname(file)]||'application/octet-stream'});
 });
 await page.goto(origin+'/__inventory');
 for(const f of ['globals.css','colors.css','controls.css','fonts.css','screens/tooltip/modules/tooltip_module.css'])await page.addStyleTag({url:origin+'/ui/'+f});
 for(const f of ['extern/jquery-2.1.4.min.js','helper.js','extern/xbbcode/xbbcode.js','extern/velocity.min.js','screens/tooltip/modules/tooltip_module.js'])await page.addScriptTag({url:origin+'/ui/'+f});
 await page.evaluate(origin=>{window.Path={GFX:origin+'/gfx/',ITEMS:origin+'/gfx/ui/items/'};window.artifactTooltip=new TooltipModule();artifactTooltip.register($('.root-screen'));},origin);
 await page.evaluate(async()=>{await document.fonts.load('16px "FreeUniversal-Regular"');await document.fonts.load('22px "Cinzel-Bold"');});
 for(const [key,item] of Object.entries(items))for(const size of config.sizes){
  const name='artifact-tooltip-'+key+'-'+size.scale,started=Date.now();let checks=0;
  try{
   await page.setViewportSize({width:size.width,height:size.height});
   await page.evaluate(({item,tip,size,origin})=>{
    document.documentElement.style.fontSize=size.scale+'px';
    document.getElementById('small').src=origin+'/gfx/ui/items/'+item.Icon+'_70x70.png';
    document.getElementById('large').src=origin+'/gfx/ui/items/'+item.Icon+'.png';
    const rows=[{id:1,type:'title',text:item.Name},{id:2,type:'image',image:item.Icon+'.png',isLarge:false},...tip];
    artifactTooltip.buildFromData(rows,false,'ui-item');
    artifactTooltip.setupUITooltip($('#slot'),{});artifactTooltip.mContainer.velocity('finish',true);
   },{item,tip:tips[key],size,origin});
   await page.evaluate(async()=>{await Promise.all(Array.from(document.querySelectorAll('img')).map(img=>img.decode()));});
   const result=await page.evaluate(()=>{
    function box(el){let b=el.getBoundingClientRect();return {left:b.left,right:b.right,top:b.top,bottom:b.bottom,width:b.width,height:b.height};}
    return {container:box(artifactTooltip.mContainer[0]),title:document.querySelector('#tooltip-module-title-1').textContent,
     rule:document.querySelector('#tooltip-module-content-text-91').textContent,
     ruleBox:box(document.querySelector('#tooltip-module-content-text-91')),
     ruleScroll:document.querySelector('#tooltip-module-content-text-91').scrollWidth,
     ruleClient:document.querySelector('#tooltip-module-content-text-91').clientWidth,
     images:Array.from(document.querySelectorAll('img')).map(i=>({path:new URL(i.src).pathname,width:i.naturalWidth,height:i.naturalHeight,ready:i.complete&&i.naturalWidth>0})),
     small:box(document.querySelector('#small'))};
   });
   assert.strictEqual(result.title,item.Name);checks++;
   assert.strictEqual(result.rule,item.Rule);checks++;
   assert(result.container.left>=-1&&result.container.top>=-1&&result.container.right<=size.width+1&&result.container.bottom<=size.height+1,'native item tooltip fits viewport');checks++;
   assert(result.ruleBox.left>=result.container.left-1&&result.ruleBox.right<=result.container.right+1&&result.ruleBox.bottom<=result.container.bottom+1,'artifact rule stays inside native tooltip');checks++;
   assert(result.ruleScroll<=result.ruleClient+1,'artifact rule has no horizontal text clipping');checks++;
   assert(result.images.every(i=>i.ready),'all actual inventory/icon pixels decode');checks++;
   assert(result.images.some(i=>i.path.endsWith(item.Icon+'.png'))&&result.images.some(i=>i.path.endsWith(item.Icon+'_70x70.png')),'both production inventory variants are displayed');checks++;
   const small=result.images.find(i=>i.path.endsWith('_70x70.png'));assert.strictEqual(small.width,70);assert.strictEqual(small.height,70);checks+=2;
   assert.strictEqual(result.small.width,70);assert.strictEqual(result.small.height,70);checks+=2;
   assert.deepStrictEqual(errors,[]);checks++;
   if([10,20].includes(size.scale))await page.screenshot({path:path.join(config.output,name+'.png')});
   report.cases.push({name,status:'passed',checks,elapsedMs:Date.now()-started});
  }catch(e){report.cases.push({name,status:'failed',checks,error:e.stack,elapsedMs:Date.now()-started});await page.screenshot({path:path.join(config.output,'failure-'+name+'.png')});}
 }
 report.tooltipBrowserErrors=errors;await page.close();
}
async function main(){let browser,context;
 try{
  browser=await chromium.launch({headless:true,executablePath:config.browser,args:['--mute-audio','--disable-background-networking','--disable-breakpad','--disable-crash-reporter']});
  report.browserVersion=browser.version();context=await browser.newContext({serviceWorkers:'block'});
  context.on('page',p=>p.on('pageerror',e=>report.runtimeErrors.push(e.stack||e.message)));
  await context.route('**/*',r=>r.abort());
  // Reuse the existing reviewed native event renderer. Its sole harness-only
  // change admits two additional viewport/scale pairs; all assertions stay intact.
  const filename=path.join(config.root,'tests/browser/events.cjs');let text=fs.readFileSync(filename,'utf8');
  const pattern=/const sizes=\[\{scale:8,width:1024,height:768\},\{scale:10,width:1280,height:800\},\{scale:12,width:1600,height:1000\},\{scale:14,width:1920,height:1080\}\];/g;
  assert.strictEqual((text.match(pattern)||[]).length,1,'reviewed event viewport declaration remains recognizable');
  text=text.replace(pattern,'const sizes='+JSON.stringify(config.sizes)+';');
  const eventModule=new Module(filename,module);eventModule.filename=filename;eventModule.paths=Module._nodeModulePaths(path.dirname(filename));eventModule._compile(text,filename);
  await eventModule.exports.runEvents(context,config,report);
  await inventory(context);
  const expected=events.flatMap(e=>config.sizes.map(s=>'ne-event-'+e.id.replace(/[^a-zA-Z0-9_-]/g,'-')+'-'+s.scale))
   .concat(Object.keys(items).flatMap(k=>config.sizes.map(s=>'artifact-tooltip-'+k+'-'+s.scale)));
  report.plannedCases=expected;
  assert.deepStrictEqual(report.cases.map(c=>c.name).sort(),expected.slice().sort(),'all declared profiles/items/scales, no duplicate cases');
  assert(report.cases.every(c=>c.status==='passed'),'every artifact frontend case passes');
  assert.deepStrictEqual(report.runtimeErrors,[]);assert.deepStrictEqual(report.narrativeBrowserErrors,[]);assert.deepStrictEqual(report.tooltipBrowserErrors,[]);
  report.status='passed';
 }catch(e){report.error=e.stack;}
 finally{
  if(context)await context.close();if(browser)await browser.close();
  fs.writeFileSync(path.join(config.output,'browser-report.json'),JSON.stringify(report,null,2)+'\n');
  console.log(JSON.stringify({status:report.status,cases:report.cases.length,checks:report.cases.reduce((n,c)=>n+(c.checks||0),0),failures:report.cases.filter(c=>c.status!=='passed'),error:report.error},null,2));
  process.exitCode=report.status==='passed'?0:1;
 }
}
main();
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('sq', 'node', 'reference', 'playwright-module', 'browser', 'output'):
        parser.add_argument('--' + key, type=Path, required=True)
    parser.add_argument('--prepare-only', action='store_true', help='Check production export; report missing art without granting browser acceptance')
    args = parser.parse_args()
    out = args.output.resolve()
    if not out.is_relative_to((ROOT / 'artifacts/browser-tests').resolve()) or out.exists():
        parser.error('Choose a fresh owning artifacts/browser-tests directory')
    out.mkdir(parents=True)
    before = source()
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
    for key in ('TEMP', 'TMP', 'TMPDIR', 'APPDATA', 'LOCALAPPDATA', 'XDG_CACHE_HOME'):
        folder = out / key.lower()
        folder.mkdir()
        env[key] = str(folder)
    receipt = {'passed': False, 'native_gameplay_accepted': False, 'human_taste_accepted': False,
               'browser_accepted': False, 'prepare_only': args.prepare_only, 'sources': before,
               'sizes': SIZES, 'fixture_event_count': 268, 'artifact_count': 11,
               'scope': 'Production artifact render/literal boundary, JSON text/options and real artifact catalogue/rule rows. Explicit fake World, DCD, battle and stash edges. Native event and TooltipModule JS/CSS in local Chromium; no game engine, acquisition effects, full inherited item tooltip/stats or human taste acceptance.'}
    try:
        # The authoring compiler takes an explicit resource inventory. This is
        # its bounded declaration fixture, not a claim about installed battles.
        # Actual event/item PNG bytes are checked separately below and decoded
        # by Chromium. Full runs also require the production generated file.
        declared = artifact_content.NATIVE_RESOURCES | {'gfx/ui/events/ne_artifact_' + k + '.png' for k in KEYS}
        code, _, _ = artifact_content.compile_catalog(ROOT, vars(content_api), declared)
        production_catalogue = ROOT / artifact_content.TARGET
        if not args.prepare_only and (not production_catalogue.is_file() or production_catalogue.read_text(encoding='utf-8') != code):
            raise ValueError('Regenerate the production artifact catalogue from current JSON before full browser acceptance')
        catalogue = out / 'artifact-catalogue.nut'
        catalogue.write_text(code, encoding='utf-8')
        receipt['catalogue_sha256'] = digest(catalogue)
        receipt['installed_native_encounters_verified'] = False
        bootstrap = out / 'export-artifacts.nut'
        bootstrap.write_text(EXPORTER, encoding='utf-8')
        result = subprocess.run([str(args.sq.resolve()), str(bootstrap), ROOT.as_posix(),
                                 catalogue.as_posix()],
                                capture_output=True, text=True, encoding='utf-8', env=env, timeout=120)
        log = result.stdout + result.stderr
        (out / 'catalogue.log').write_text(log, encoding='utf-8')
        if result.returncode or re.search(r'AN ERROR|COMPILE ERROR|\bFAIL\b', log):
            raise ValueError('Production export failed; retained catalogue.log')
        exported = one_prefixed(result.stdout, 'ARTIFACT_BROWSER_JSON:')
        items = one_prefixed(result.stdout, 'ARTIFACT_ITEMS_JSON:')
        tips = one_prefixed(result.stdout, 'ARTIFACT_TOOLTIPS_JSON:')
        events = checked_events(exported, items)
        expected_tips = {k: [{'id': 91, 'type': 'text', 'icon': 'ui/icons/special.png', 'text': items[k]['Rule']}] +
                        [{'id': 92+i, 'type': 'text', 'icon': 'ui/icons/'+icon+'.png', 'text': text}
                         for i, (icon, text) in enumerate(items[k]['Stats'])] for k in KEYS}
        if set(tips) != set(KEYS) or tips != expected_tips:
            raise ValueError('Actual production artifact tooltip adapter differs from catalogue')
        for name, value in (('events', events), ('items', items), ('tooltips', tips)):
            (out / (name + '.json')).write_text(json.dumps(value, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
        receipt['literal_boundary_checks'] = exported['literal_boundary_checks']
        receipt['resources'] = resources(items, args.prepare_only)
        receipt['missing_resources'] = [r['path'] for r in receipt['resources'] if not r['exists']]
        if args.prepare_only:
            receipt['export_passed'] = True
            receipt['status'] = 'prepared; browser acceptance pending'
            return 0
        driver = out / 'artifact-browser.cjs'
        driver.write_text(BROWSER, encoding='utf-8')
        config = {'root': str(ROOT), 'narrativeRoot': str(ROOT), 'oldCraftOnly': True,
                  'expectedEventCount': len(events), 'output': str(out), 'sizes': SIZES,
                  'reference': str(args.reference.resolve()), 'playwrightModule': str(args.playwright_module.resolve()),
                  'browser': str(args.browser.resolve())}
        (out / 'config.json').write_text(json.dumps(config, indent=2) + '\n', encoding='utf-8')
        receipt['native_reference_sources'] = {p.relative_to(args.reference.resolve()).as_posix(): digest(p)
                                               for p in sorted((args.reference.resolve() / 'vanilla/ui').rglob('*')) if p.is_file()}
        result = subprocess.run([str(args.node.resolve()), str(driver), str(out / 'config.json')],
                                capture_output=True, text=True, encoding='utf-8', env=env, timeout=2400)
        (out / 'execution.log').write_text(result.stdout + result.stderr, encoding='utf-8')
        report = json.loads((out / 'browser-report.json').read_text(encoding='utf-8'))
        receipt.update(browser_accepted=result.returncode == 0 and report['status'] == 'passed',
                       cases=len(report['cases']), checks=sum(c.get('checks', 0) for c in report['cases']))
        receipt['passed'] = receipt['browser_accepted'] and before == source()
        return 0 if receipt['passed'] else 1
    except Exception as error:
        receipt['error'] = str(error)
        return 1
    finally:
        receipt['source_unchanged'] = before == source()
        if not receipt['source_unchanged']:
            receipt['passed'] = False
            receipt['browser_accepted'] = False
        (out / 'workflow-report.json').write_text(json.dumps(receipt, indent=2) + '\n', encoding='utf-8')
        print(json.dumps({k: v for k, v in receipt.items() if k not in ('sources', 'native_reference_sources', 'resources')}, indent=2))


if __name__ == '__main__':
    raise SystemExit(main())
