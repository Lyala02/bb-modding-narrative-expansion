'use strict';
// Focused native-widget proof plus exact-base presentation-adapter comparison.
const fs=require('fs'),path=require('path'),assert=require('assert');
const config=JSON.parse(fs.readFileSync(process.argv[2],'utf8')),{chromium}=require(config.playwrightModule);
(async()=>{let browser,context;const report={status:'failed',scope:'Native TacticalScreen/widget rendering with explicit actor/world stand-ins; no game execution',nativeGameplayAccepted:false,cases:[],runtimeErrors:[]};
 try{
  browser=await chromium.launch({headless:true,executablePath:config.browser,args:['--disable-background-networking','--disable-breakpad','--disable-crash-reporter']});
  context=await browser.newContext({serviceWorkers:'block'});context.on('page',p=>p.on('pageerror',e=>report.runtimeErrors.push(e.stack||e.message)));
  await context.route('**/*',r=>r.abort());
  for(const mode of ['production','base0151-preview-adapter']){
   const phase={cases:[]},output=path.join(config.output,mode);fs.mkdirSync(output,{recursive:true});
   const options={...config,output};if(mode==='base0151-preview-adapter')Object.assign(options,config.adapterInputs);
   await require('./echo-markers.cjs').runEchoMarkers(context,options,phase);
   report.cases.push(...phase.cases.map(row=>({...row,name:mode+'-'+row.name})));
  }
  assert.strictEqual(report.cases.length,2);assert(report.cases.every(c=>c.status==='passed'));assert.deepStrictEqual(report.runtimeErrors,[]);report.status='passed';
 }catch(error){report.error=error.stack;}
 finally{if(context)await context.close();if(browser)await browser.close();report.checks=report.cases.reduce((n,c)=>n+(c.checks||0),0);fs.writeFileSync(path.join(config.output,'browser-report.json'),JSON.stringify(report,null,2)+'\n');console.log(JSON.stringify(report,null,2));process.exitCode=report.status==='passed'?0:1;}
})().catch(e=>{console.error(e);process.exitCode=1;});
