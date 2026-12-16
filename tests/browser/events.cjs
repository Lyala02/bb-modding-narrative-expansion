'use strict';
const fs=require('fs'),path=require('path'),assert=require('assert');
async function runEvents(context,config,report){
 const page=await context.newPage(),origin='http://127.0.0.1:49828';
 page.setDefaultTimeout(5000);
 const events=JSON.parse(fs.readFileSync(path.join(config.output,'events.json'),'utf8'));
 const errors=[];page.on('pageerror',error=>errors.push(error.message));
 page.on('console',message=>{if(message.type()==='error')errors.push(message.text());});
 await page.route('**/*',async route=>{
  const url=new URL(route.request().url());
  if(url.origin!==origin){errors.push('Unexpected network request: '+url.href);return route.abort();}
  const name=decodeURIComponent(url.pathname).replace(/^\/+/, '').replace(/^data\//,'');
  if(name==='__harness')return route.fulfill({contentType:'text/html',body:'<style>html{font-size:10px}body{margin:0;background:#211c15}.root-screen{position:absolute;inset:0}</style><div class="root-screen"></div>'});
  const base=/^gfx\/ui\/(events|skills|traits|backgrounds|items\/(?:consumables|armor_upgrades))\/ne_/.test(name)?path.join(config.narrativeRoot,'mod'):
   config.nativeAssetsRoot&&/^gfx\/skills\/status_effect_\d+\.png$/.test(name)?config.nativeAssetsRoot:path.join(config.reference,'vanilla');
  const file=path.resolve(base,name);
  if(!file.startsWith(path.resolve(base)+path.sep)||!fs.existsSync(file)){errors.push('Missing event asset: '+name);return route.fulfill({status:404,body:'Missing asset'});}
  let body=fs.readFileSync(file);if(/\.(css|js)$/.test(file))body=body.toString().replace(/coui:\/\/(?:data\/)?/g,origin+'/').replace(/@import\s+url\([^)]*H:[^)]*\);/g,'');
  return route.fulfill({body,contentType:{'.js':'text/javascript','.css':'text/css','.png':'image/png','.ttf':'font/ttf'}[path.extname(file)]||'application/octet-stream'});
 });
 await page.goto(origin+'/__harness');
 for(const file of ['globals.css','colors.css','controls.css','fonts.css','controls/dialog.css','controls/list.css','controls/button.css','extern/jquery-aciScrollBar/css/aciScrollBar.desk.css','screens/world/world_event_screen.css'])await page.addStyleTag({url:origin+'/ui/'+file});
 for(const file of ['extern/jquery-2.1.4.min.js','helper.js','keys.js','extern/jquery-aciScrollBar/js/jquery.mousewheel.js','extern/jquery-aciScrollBar/js/jquery.aciScrollBar.js','controls/list.js','controls/button.js','controls/dialog.js','controls/image.js','extern/xbbcode/xbbcode.js','extern/velocity.min.js','screens/world/world_event_identifiers.js','screens/world/world_event_screen.js'])await page.addScriptTag({url:origin+'/ui/'+file});
 await page.evaluate(origin=>{
  window.Path={GFX:origin+'/gfx/'};window.Asset={};window.Constants={SCREEN_SLIDE_IN_OUT_DELAY:1,SCREEN_FADE_IN_OUT_DELAY:1};
  window.Screens={Tooltip:{getModule:function(){return {add:function(){},remove:function(){},hide:function(){},isConnected:function(){return false;}};},isConnected:function(){return false;}}};
  window.eventCalls=[];window.SQ={call:function(handle,method,data){eventCalls.push({handle:handle,method:method,data:data});}};
  window.eventHost=new WorldEventScreen();eventHost.mSQHandle='event-handle';eventHost.register($('.root-screen'));
 },origin);
 await page.evaluate(async()=>{await document.fonts.load('16px "FreeUniversal-Regular"');await document.fonts.load('22px "Cinzel-Bold"');});
 const sizes=[{scale:8,width:1024,height:768},{scale:10,width:1280,height:800},{scale:12,width:1600,height:1000},{scale:14,width:1920,height:1080}];
 for(const event of events)for(const size of sizes){
  const name=event.id.replace(/[^a-zA-Z0-9_-]/g,'-')+'-'+size.scale,started=Date.now();let checks=0;
  console.log('RUN ne-event-'+name);
  try{
   await page.setViewportSize({width:size.width,height:size.height});
   const buttonsFor=step=>event.choices.filter(c=>(c.from||'A')===step).map((c,i)=>({id:i,text:c.label}));
   const screens=[{kind:'prompt',text:event.prompt,list:event.list||[],buttons:buttonsFor('A')}];
   if(event.id==='event.ne_ninth_court'){
    for(const text of ['Albrecht the Younger','Bertram of the Old Road','Dietrich the Mason','Eckbert the Patient','Falk the Grey','Gunnar the Hunter','Hartwig the Scarred','Ivar of the Ford','Konrad the Last Hand']){assert(event.prompt.includes(text),'production Court names include '+text);checks++;}
   }
   if(event.id==='event.ne_ninth_court'){
    for(const text of ['Melee Skill +32','At level 4','At level 8','Eight lives will end']){assert(!event.prompt.includes(text),'Court does not disclose unknown cost/inheritance: '+text);checks++;}
   }
   for(const choice of event.choices){screens.push({kind:choice.id,text:choice.text,list:choice.list||[],buttons:choice.next?buttonsFor(choice.id):[{id:0,text:choice.close}]});for(const variant of choice.variants)screens.push({kind:choice.id+'-'+variant.profile,text:variant.text,buttons:[{id:0,text:choice.close}]});}
   for(const screen of screens){
    await page.evaluate(({event,screen,size})=>{
     document.documentElement.style.fontSize=size.scale+'px';
     // Native event.m.HasBigButtons defaults false; NE does not change it.
     const content=[{id:1,type:'description',text:screen.text}];
     if(screen.list&&screen.list.length)content.push({id:2,type:'list',items:screen.list});
     eventHost.show({id:event.id,title:event.title,content,buttons:screen.buttons,hasBigButtons:false});
     eventHost.mContainer.velocity('finish',true);eventHost.mListContainer.trigger('update',true);eventHost.mListContainer.trigger('scroll',{top:0});
    },{event,screen,size});
    await page.waitForFunction(()=>eventHost.mIsVisible);
     await page.evaluate(async()=>{await Promise.all(Array.from(document.querySelectorAll('.world-event-content img, .world-event-buttons img')).map(img=>img.decode()));});
    if(screen.list&&screen.list.length){
     const sources=await page.locator('.world-event-content .list img').evaluateAll(images=>images.map(img=>new URL(img.src).pathname.replace(/^\/gfx\//,'')));
     assert.deepStrictEqual(sources,screen.list.map(item=>item.icon),'result rows preserve their stock icon paths');checks++;
     const rows=await page.locator('.world-event-content .row.list').evaluateAll(rows=>rows.map(row=>{const image=row.querySelector('img'),text=row.querySelector('.text');return image&&text?{image:image.getBoundingClientRect().toJSON(),text:text.getBoundingClientRect().toJSON()}:null;}));
     assert.strictEqual(rows.length,screen.list.length,'each native list entry owns one row');checks++;
     for(const row of rows){assert(row&&row.image.bottom>row.text.top&&row.image.top<row.text.bottom,'native stat icon stays beside its own text');checks++;}
    }
    const geometry=await page.evaluate(()=>{
     function r(el){var x=el.getBoundingClientRect();return {left:x.left,right:x.right,top:x.top,bottom:x.bottom,width:x.width,height:x.height};}
     return {dialog:r(eventHost.mDialogContainer[0]),list:r(eventHost.mListContainer.aciScrollBar('container')[0]),footer:r(eventHost.mButtonContainer[0]),content:eventHost.mContentContainer.text(),images:eventHost.mContentContainer.find('img').toArray().map(img=>({box:r(img),width:img.naturalWidth,height:img.naturalHeight})),buttons:eventHost.mButtons.map(button=>({box:r(button[0]),label:r(button.find('.label')[0]),text:button.find('.label')[0].textContent,scrollWidth:button.find('.label')[0].scrollWidth,clientWidth:button.find('.label')[0].clientWidth}))};
    });
    assert(geometry.list.height>12*size.scale,'event retains a usable native scrolling viewport');checks++;
    assert(geometry.list.bottom<=geometry.footer.top+1,'story content cannot overlap choice footer');checks++;
    assert(geometry.dialog.left>=-1 && geometry.dialog.right<=size.width+1 && geometry.dialog.top>=-1 && geometry.dialog.bottom<=size.height+1,'native event dialog fits the selected scale');checks++;
    assert.strictEqual(geometry.buttons.length,screen.buttons.length);checks++;
    for(const image of geometry.images){assert(image.width>0 && image.height>0 && image.box.width<=geometry.list.width+1,'event illustration resolves and fits content width');checks++;}
    for(let i=0;i<geometry.buttons.length;i++){
     const button=geometry.buttons[i];assert(button.label.left>=button.box.left-1 && button.label.right<=button.box.right+1 && button.label.top>=button.box.top-1 && button.label.bottom<=button.box.bottom+1,'native choice label stays inside button');checks++;
     assert(button.scrollWidth<=button.clientWidth+1,'authored event choice must be readable without truncation: '+button.text);checks++;
      const expectedIcons=Array.from(screen.buttons[i].text.matchAll(/\[img\]([^[]+)\[\/img\]/g),match=>match[1]);
      const actualIcons=await page.locator('.world-event-buttons #button-'+screen.buttons[i].id+' .label img').evaluateAll(images=>images.map(img=>({src:new URL(img.src).pathname.replace(/^\//,''),ready:img.complete&&img.naturalWidth>0})));
      assert.deepStrictEqual(actualIcons.map(img=>img.src),expectedIcons,'native choice preserves each authored stat icon');checks++;
      assert(actualIcons.every(img=>img.ready),'native choice stat icons load real pixels');checks++;
     const before=await page.evaluate(()=>eventCalls.filter(c=>c.method==='onButtonPressed').length);
     await page.locator('.world-event-buttons #button-'+screen.buttons[i].id+' .ui-control').click();
     const call=await page.evaluate(()=>eventCalls.filter(c=>c.method==='onButtonPressed').slice(-1)[0]);
     assert(call && call.data===screen.buttons[i].id,'real native event button sends its exact ID');checks++;
     assert.strictEqual(await page.evaluate(()=>eventCalls.filter(c=>c.method==='onButtonPressed').length),before+1);checks++;
    }
    if(size.scale===10 && screen.kind==='prompt')await page.screenshot({path:path.join(config.output,'ne-'+event.id.replace(/[^a-zA-Z0-9_-]/g,'-')+'.png')});
    if(config.resultScreenshots && size.scale===10 && screen.list && screen.list.length)await page.screenshot({path:path.join(config.output,'ne-result-'+event.id.replace(/[^a-zA-Z0-9_-]/g,'-')+'-'+screen.kind+'.png')});
   }
   assert.deepStrictEqual(errors,[]);checks++;
   report.cases.push({name:'ne-event-'+name,status:'passed',checks,screens:screens.length,elapsedMs:Date.now()-started});
  }catch(error){report.cases.push({name:'ne-event-'+name,status:'failed',checks,error:error.stack,elapsedMs:Date.now()-started});await page.screenshot({path:path.join(config.output,'failure-ne-'+name+'.png')});}
 }
 if(!config.oldCraftOnly){
  const name='ne-ninth-icons-at-native-size',started=Date.now();let checks=0;
  try{
   const icons=['traits/ne_ninth','backgrounds/ne_ninth','skills/ne_eight_keep_watch','skills/ne_lend_a_heartbeat','skills/ne_lend_a_heartbeat_disabled',...['war','hunt','labour','counsel'].map(f=>'skills/ne_memory_'+f)];
   await page.evaluate(({icons,origin})=>{
    const strip=document.createElement('div');strip.id='ninth-icon-preview';strip.style.cssText='position:fixed;left:8px;top:8px;z-index:99999;display:flex;gap:10px;padding:12px;background:#29231b';
    for(const icon of icons){const img=document.createElement('img');img.src=origin+'/gfx/ui/'+icon+'.png';img.width=56;img.height=56;img.alt=icon;strip.appendChild(img);}document.body.appendChild(strip);
   },{icons,origin});
   await page.waitForFunction(()=>Array.from(document.querySelectorAll('#ninth-icon-preview img')).every(img=>img.complete&&img.naturalWidth>0));
   for(const image of await page.locator('#ninth-icon-preview img').all()){
    const dims=await image.evaluate(img=>({w:img.naturalWidth,h:img.naturalHeight,bw:img.getBoundingClientRect().width,bh:img.getBoundingClientRect().height}));
    assert.deepStrictEqual(dims,{w:56,h:56,bw:56,bh:56});checks++;
   }
   await page.screenshot({path:path.join(config.output,'ne-ninth-icon-preview.png')});
   report.cases.push({name,status:'passed',checks,elapsedMs:Date.now()-started});
  }catch(error){report.cases.push({name,status:'failed',checks,error:error.stack,elapsedMs:Date.now()-started});}
 }
 report.narrativeBrowserErrors=errors;
 if(errors.length)report.cases.push({name:'ne-native-assets-errors',status:'failed',error:errors.join('\n')});
 await page.close();
}
module.exports={runEvents};
