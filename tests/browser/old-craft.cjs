'use strict';
// No DCD frontend or bridge is loaded in this mode. Only native event UI.
const fs=require('fs'),path=require('path'),assert=require('assert');
const config=JSON.parse(fs.readFileSync(process.argv[2],'utf8'));
const {chromium}=require(config.playwrightModule);
const events=JSON.parse(fs.readFileSync(path.join(config.output,'events.json'),'utf8'));
const planned=events.flatMap(e=>[8,10,12,14].map(s=>'ne-event-'+e.id.replace(/[^a-zA-Z0-9_-]/g,'-')+'-'+s));
const report={status:'failed',mode:'ne-native-event-ui-without-dcd-frontend',nativeGameplayAccepted:false,cases:[],plannedCases:planned,runtimeErrors:[]};
async function main(){let browser,context;
 try{
  browser=await chromium.launch({headless:true,executablePath:config.browser,args:['--disable-background-networking','--disable-breakpad','--disable-crash-reporter']});
  report.browserVersion=browser.version();context=await browser.newContext({serviceWorkers:'block'});
  context.on('page',p=>p.on('pageerror',e=>report.runtimeErrors.push(e.stack||e.message)));
  await context.route('**/*',r=>r.abort());
  await require('./events.cjs').runEvents(context,config,report);
  assert.strictEqual(events.length,config.expectedEventCount||38,'complete declared native-event fixture set');
  assert.deepStrictEqual(report.cases.map(c=>c.name).sort(),planned.slice().sort(),'no missing/duplicated browser cases');
  assert(report.cases.every(c=>c.status==='passed'),'all native event routes render');
  assert.deepStrictEqual(report.runtimeErrors,[]);assert.deepStrictEqual(report.narrativeBrowserErrors,[]);
  report.status='passed';
 }catch(error){report.error=error.stack;}
 finally{
  if(context)await context.close();if(browser)await browser.close();
  fs.writeFileSync(path.join(config.output,'browser-report.json'),JSON.stringify(report,null,2)+'\n');
  console.log(JSON.stringify({status:report.status,cases:report.cases.length,checks:report.cases.reduce((n,c)=>n+(c.checks||0),0),failures:report.cases.filter(c=>c.status!=='passed'),error:report.error},null,2));
  process.exitCode=report.status==='passed'?0:1;
 }
}
main();
