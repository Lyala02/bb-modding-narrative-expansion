'use strict';
const fs=require('fs'),path=require('path'),assert=require('assert'),Module=require('module');
const config=JSON.parse(fs.readFileSync(process.argv[2],'utf8')),{chromium}=require(config.playwrightModule);
const report={status:'failed',cases:[],runtimeErrors:[],scope:'Two actual compiled event definitions, declared long-name layout fixtures, stock native controls/fonts in a modern browser. No effects or native game acceptance.'};
async function main(){let browser,context;
 try{
  browser=await chromium.launch({headless:true,executablePath:config.browser,args:['--mute-audio','--disable-background-networking']});context=await browser.newContext({serviceWorkers:'block'});
  context.on('page',p=>p.on('pageerror',e=>report.runtimeErrors.push(e.stack||e.message)));
  const filename=path.join(config.root,'tests/browser/events.cjs');let text=fs.readFileSync(filename,'utf8');
  const sizes=/const sizes=\[\{scale:8,width:1024,height:768\},\{scale:10,width:1280,height:800\},\{scale:12,width:1600,height:1000\},\{scale:14,width:1920,height:1080\}\];/g;
  assert.strictEqual((text.match(sizes)||[]).length,1);text=text.replace(sizes,'const sizes='+JSON.stringify(config.sizes)+';');
  const anchor='const button=geometry.buttons[i];assert(';assert.strictEqual(text.split(anchor).length-1,1);
  text=text.replace(anchor,`const button=geometry.buttons[i];
   const ink=await page.evaluate(index=>{var button=eventHost.mButtons[index],label=button.find('.label')[0],range=document.createRange();range.selectNodeContents(label);return range.getBoundingClientRect().toJSON();},i);
   assert(ink.left>=button.box.left-1&&ink.right<=button.box.right+1&&ink.top>=button.box.top-1&&ink.bottom<=button.box.bottom+1,'Full event button text fits its stock plate: '+button.text);checks++;
   assert(`);
  const module=new Module(filename);module.filename=filename;module.paths=Module._nodeModulePaths(path.dirname(filename));module._compile(text,filename);
  await module.exports.runEvents(context,config,report);
  assert.strictEqual(report.cases.length,12);assert(report.cases.every(c=>c.status==='passed'));assert.deepStrictEqual(report.runtimeErrors,[]);assert.deepStrictEqual(report.narrativeBrowserErrors,[]);
  report.status='passed';
 }catch(e){report.error=e.stack;}finally{if(context)await context.close();if(browser)await browser.close();fs.writeFileSync(path.join(config.output,'browser-report.json'),JSON.stringify(report,null,2)+'\n');}
 console.log(JSON.stringify({status:report.status,cases:report.cases.length,checks:report.cases.reduce((n,c)=>n+(c.checks||0),0),failures:report.cases.filter(c=>c.status!=='passed'),error:report.error},null,2));process.exitCode=report.status==='passed'?0:1;
}
main().catch(e=>{console.error(e);process.exitCode=1;});
