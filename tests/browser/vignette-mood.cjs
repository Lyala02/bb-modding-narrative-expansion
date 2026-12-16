'use strict';
// Focused native event/font rendering of production result-writer rows.
// Events/effects/world are explicit fixtures; this never runs the game.
const fs=require('fs'),path=require('path'),assert=require('assert');
const config=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));
const {chromium}=require(config.playwrightModule);
(async()=>{let browser,context;
 const report={status:'failed',scope:'Production native-mood result rows with actual native event controls/fonts; six declared engine fixtures, not game execution',nativeGameplayAccepted:false,cases:[],runtimeErrors:[]};
 try{
  browser=await chromium.launch({headless:true,executablePath:config.browser,args:['--disable-background-networking','--disable-breakpad','--disable-crash-reporter']});
  context=await browser.newContext({serviceWorkers:'block'});
  context.on('page',p=>p.on('pageerror',e=>report.runtimeErrors.push(e.stack||e.message)));
  await context.route('**/*',r=>r.abort());
  await require('./events.cjs').runEvents(context,config,report);
  assert.strictEqual(report.cases.length,24,'six mood states/changes at four native font scales');
  assert(report.cases.every(c=>c.status==='passed'),'all native mood rows fit');
  assert.deepStrictEqual(report.runtimeErrors,[]);assert.deepStrictEqual(report.narrativeBrowserErrors,[]);
  report.status='passed';
 }catch(error){report.error=error.stack;}
 finally{
  if(context)await context.close();if(browser)await browser.close();
  report.checks=report.cases.reduce((n,c)=>n+(c.checks||0),0);
  fs.writeFileSync(path.join(config.output,'browser-report.json'),JSON.stringify(report,null,2)+'\n');
  console.log(JSON.stringify({status:report.status,cases:report.cases.length,checks:report.checks,failures:report.cases.filter(c=>c.status!=='passed'),error:report.error},null,2));
  process.exitCode=report.status==='passed'?0:1;
 }
})().catch(e=>{console.error(e);process.exitCode=1;});
