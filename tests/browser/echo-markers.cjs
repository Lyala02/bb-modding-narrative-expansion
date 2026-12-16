'use strict';
const fs=require('fs'),path=require('path'),assert=require('assert');
async function runEchoMarkers(context,config,report){
 const page=await context.newPage(),origin='http://127.0.0.1:49829',started=Date.now();let checks=0;
 try{
  await page.route('**/*',async route=>{
   const url=new URL(route.request().url());if(url.origin!==origin)throw Error('Unexpected marker request: '+url.href);
   const name=decodeURIComponent(url.pathname).replace(/^\//,'');
   if(name==='__harness')return route.fulfill({contentType:'text/html',body:'<style>body{margin:0;background:#453d31}.root-screen,.tactical-screen{position:absolute;inset:0}.display-none{display:none}.actor{position:absolute;left:180px;top:180px;width:120px;height:120px;background:#9b8264;z-index:1}</style><div class="root-screen"><button class="actor">Actor / body</button></div>'});
   const base=name.startsWith('ui/mods/')||name.startsWith('gfx/ui/skills/ne_')?path.join(config.narrativeRoot,'mod'):path.join(config.reference,'vanilla');
   const file=path.resolve(base,name);if(!file.startsWith(path.resolve(base)+path.sep)||!fs.existsSync(file))throw Error('Missing marker asset: '+name);
   let source=config.baseMarkerJS&&name==='ui/mods/narrative_expansion_stage1/echo_markers.js'?config.baseMarkerJS:config.baseMarkerCSS&&name==='ui/mods/narrative_expansion_stage1/echo_markers.css'?config.baseMarkerCSS:file;
   let body=fs.readFileSync(source);if(/\.(js|css)$/.test(file))body=body.toString().replace(/coui:\/\/(?:data\/)?/g,origin+'/');
   return route.fulfill({body,contentType:{'.js':'text/javascript','.css':'text/css','.png':'image/png','.ttf':'font/ttf'}[path.extname(file)]});
  });
  await page.goto(origin+'/__harness');
  await page.addScriptTag({url:origin+'/ui/extern/jquery-2.1.4.min.js'});
  await page.addScriptTag({url:origin+'/ui/screens/tactical/tactical_screen.js'});
  await page.addStyleTag({url:origin+'/ui/fonts.css'});
  await page.addStyleTag({url:origin+'/ui/mods/narrative_expansion_stage1/echo_markers.css'});
  await page.addScriptTag({url:origin+'/ui/mods/narrative_expansion_stage1/echo_markers.js'});
  await page.evaluate(()=>{
   window.echoScreen=Object.create(TacticalScreen.prototype);echoScreen.mSQHandle=null;echoScreen.createDIV($('.root-screen'));echoScreen.mContainer.removeClass('display-none');
   echoScreen.hideTopbar=function(begin,end){begin();end();};echoScreen.mTurnSequenceBarModule={hide:function(){}};
   window.actorClicks=0;$('.actor').on('click',function(){actorClicks++;});
   window.Screens=window.Screens||{};Screens.TacticalScreen=echoScreen;
   window.echoOriginalPrototype=TacticalScreen.prototype.neUpdateEchoMarkers;window.echoOriginalContainer=echoScreen.mContainer;window.echoOriginalHandle=echoScreen.mSQHandle;
   window.sendMarkerFixtures=function(rows){echoScreen.neUpdateEchoMarkers(rows.map(row=>({
    ...row,XRatio:row.X/window.innerWidth,YRatio:row.Y/window.innerHeight
   })));};
  });
  await page.evaluate(()=>document.fonts.load('20px "FreeUniversal-Regular"'));
  if(config.markerPreviewAdapter){await page.evaluate(code=>(new Function(code))(),fs.readFileSync(config.markerPreviewAdapter,'utf8'));
   assert(await page.evaluate(()=>TacticalScreen.prototype.neUpdateEchoMarkers===echoOriginalPrototype&&echoScreen.mContainer===echoOriginalContainer&&echoScreen.mSQHandle===echoOriginalHandle),'preview wraps only the native instance presentation method');checks++;}
  for(const [scale,width,height] of [[8,1024,768],[10,1280,800],[12,1600,1000],[14,1920,1080]]){
   await page.setViewportSize({width,height});
   await page.evaluate(scale=>{document.documentElement.style.fontSize=scale+'px';sendMarkerFixtures([{ID:'2_3',X:240,Y:240,Count:2,Opacity:0.7},{ID:'3_3',X:340,Y:240,Count:1,Opacity:0.7}]);},scale);
   await page.locator('.ne-echo-marker img').first().evaluate(img=>img.decode());
   const initial=await page.evaluate(()=>{
    var el=$('.ne-echo-marker').first(),r=el[0].getBoundingClientRect();return {count:$('.ne-echo-marker').length,badge:el.find('span').text(),x:r.left+r.width/2,y:r.top+r.height/2,width:r.width,loaded:el.find('img')[0].naturalWidth,pointer:getComputedStyle(el[0]).pointerEvents};
   });
   assert.deepStrictEqual(initial,{count:2,badge:'',x:240,y:240,width:56,loaded:56,pointer:'none'});checks++;
   const contrast=await page.evaluate(()=>{var marker=$('.ne-echo-marker').first(),m=getComputedStyle(marker[0]);return {markerOpacity:m.opacity,imageOpacity:marker.find('img').css('opacity'),background:m.backgroundColor,border:m.borderTopWidth,radius:m.borderRadius,shadow:m.boxShadow,filter:getComputedStyle(marker.find('img')[0]).filter,z:$('.ne-echo-markers').css('z-index'),spans:$('.ne-echo-marker span').length,text:$('.ne-echo-marker').text()};});
   assert.strictEqual(contrast.markerOpacity,'0.7');assert.strictEqual(contrast.imageOpacity,'1');checks++;
   assert.strictEqual(contrast.background,'rgba(0, 0, 0, 0)');assert.strictEqual(contrast.border,'0px');assert.strictEqual(contrast.radius,'0px');assert.strictEqual(contrast.shadow,'none');checks++;
   assert.strictEqual(contrast.filter,'saturate(1.35) brightness(1.1)');checks++;
   assert.strictEqual(contrast.z,'2147483000','native comparison did not establish a stacking defect');assert.strictEqual(contrast.spans,0);assert.strictEqual(contrast.text,'','neither single nor stacked echoes display numbers');checks++;
   if(scale===10)await page.screenshot({path:path.join(config.output,'ne-echo-symbol-colour.png')});
   const top=await page.evaluate(()=>{var layers=$('.ne-echo-markers,.ne-echo-marker,.ne-echo-marker img');layers.css('pointer-events','auto');var el=document.elementFromPoint(240,240),result=el.tagName==='IMG'&&$(el).closest('.ne-echo-marker').length===1;layers.css('pointer-events','');return result;});
   assert(top,'symbol paints above occupied actor/body layer');checks++;
   const before=await page.evaluate(()=>actorClicks);await page.mouse.click(240,240);
   assert.strictEqual(await page.evaluate(()=>actorClicks),before+1,'markers preserve map input');checks++;
   await page.evaluate(()=>sendMarkerFixtures([{ID:'2_3',X:240,Y:240,Count:2,Opacity:0}]));
   assert.strictEqual(await page.locator('.ne-echo-marker').evaluate(el=>getComputedStyle(el).opacity),'0','zero intensity hides the whole marker');checks++;
   await page.evaluate(()=>sendMarkerFixtures([{ID:'2_3',X:240,Y:240,Count:2,Opacity:0.25}]));
   assert.strictEqual(await page.locator('.ne-echo-marker').evaluate(el=>getComputedStyle(el).opacity),'0.25','artwork retains configured low intensity');checks++;
   await page.evaluate(()=>sendMarkerFixtures([{ID:'2_3',X:260,Y:250,Count:1,Opacity:1}]));
   assert.strictEqual(await page.locator('.ne-echo-marker').count(),1);assert.strictEqual(await page.locator('.ne-echo-count').count(),0);
   assert.strictEqual(await page.locator('.ne-echo-marker').evaluate(el=>el.getBoundingClientRect().left+28),260);checks++;
   const singlePixels=scale===10?await page.screenshot():null;
   for(const count of [2,3,100000]){
    await page.evaluate(count=>sendMarkerFixtures([{ID:'2_3',X:260,Y:250,Count:count,Opacity:1}]),count);
    assert.strictEqual(await page.locator('.ne-echo-marker').count(),1);assert.strictEqual(await page.locator('.ne-echo-marker img').count(),1);assert.strictEqual(await page.locator('.ne-echo-marker').textContent(),'');checks++;
    if(singlePixels){assert.deepStrictEqual(await page.screenshot(),singlePixels,'stacking leaves exactly the same visible symbol');checks++;}
   }
   if(singlePixels){
    const plain=await page.addStyleTag({content:'.ne-echo-marker img{-webkit-filter:none!important;filter:none!important}'});
    assert.notDeepStrictEqual(await page.screenshot(),singlePixels,'colour adjustment changes actual browser pixels');checks++;
    await plain.evaluate(el=>el.remove());
    assert.deepStrictEqual(await page.screenshot(),singlePixels,'removing comparison restores the exact symbol');checks++;
   }
   if(scale===10)await page.screenshot({path:path.join(config.output,'ne-echo-markers.png')});
   await page.evaluate(()=>echoScreen.neUpdateEchoMarkers([]));assert.strictEqual(await page.locator('.ne-echo-markers').count(),0);checks++;
  }
  if(!config.baseMarkerJS){
   // The live report measured native 1920x1080 camera space with a 1476x830 CSS layer.
   const footprint=[{ID:'12_18',nativeX:833,nativeY:391},{ID:'12_19',nativeX:833,nativeY:311},{ID:'13_19',nativeX:953,nativeY:271}];
   await page.setViewportSize({width:1476,height:830});
   await page.evaluate(rows=>echoScreen.neUpdateEchoMarkers(rows.map(row=>({
    ID:row.ID,XRatio:row.nativeX/1920,YRatio:row.nativeY/1080,Count:1,Opacity:0.7
   }))),footprint);
   for(const [width,height] of [[1476,830],[1280,720]]){
    await page.setViewportSize({width,height});
    const centers=await page.locator('.ne-echo-marker img').evaluateAll(elements=>elements.map(el=>{
     const rect=el.getBoundingClientRect();return [rect.left+rect.width/2,rect.top+rect.height/2];
    }));
    assert.strictEqual(centers.length,footprint.length);
    centers.forEach(([x,y],i)=>{
     assert(Math.abs(x-footprint[i].nativeX*width/1920)<0.05,'marker X fits Coherent viewport width');
     assert(Math.abs(y-footprint[i].nativeY*height/1080)<0.05,'marker Y fits Coherent viewport height');
    });checks++;
   }
  }
  await page.evaluate(()=>sendMarkerFixtures([{ID:'3_3',X:340,Y:240,Count:2,Opacity:0.7}]));
  await page.locator('.ne-echo-marker img').evaluate(img=>img.decode());
  const sustained=await page.evaluate(()=>new Promise(resolve=>{
   var start=performance.now(),frames=0,missing=false;
   function sample(){var marker=echoScreen.mNEEchoMarkers.find('[data-hex="3_3"]'),image=marker.find('img')[0];
    frames++;if(marker.length!==1||!image||image.naturalWidth!==56||!marker.is(':visible')||marker.find('span').length!==0||marker.text()!=='')missing=true;
    if(performance.now()-start>=2000)resolve({frames:frames,missing:missing});else requestAnimationFrame(sample);
   }requestAnimationFrame(sample);
  }));
  assert(sustained.frames>=30&&!sustained.missing,'empty-ground symbol persists across rendered frames without another backend update');checks++;
  await page.screenshot({path:path.join(config.output,'ne-echo-empty-ground-persistence.png')});
  await page.evaluate(()=>{sendMarkerFixtures([{ID:'2_3',X:240,Y:240,Count:1,Opacity:1}]);echoScreen.hide();});
  assert.strictEqual(await page.locator('.ne-echo-markers').count(),1);
  assert.strictEqual(await page.locator('.ne-echo-markers').isVisible(),false);checks++;
  // A fast hide/show can finish between native frames. Unchanged backend rows
  // are cached, so returning to the tactical screen must need no new payload.
  await page.evaluate(()=>{echoScreen.showTopbar=function(begin,end){begin();end();};echoScreen.mTurnSequenceBarModule.show=function(){};echoScreen.show();});
  assert.strictEqual(await page.locator('.ne-echo-marker').count(),1);
  assert.strictEqual(await page.locator('.ne-echo-marker img').isVisible(),true);checks++;
  await page.evaluate(()=>{sendMarkerFixtures([{ID:'2_3',X:240,Y:240,Count:1,Opacity:1}]);echoScreen.destroyDIV();});
  assert.strictEqual(await page.locator('.ne-echo-markers').count(),0);checks++;
  if(config.markerPreviewAdapter){assert(await page.evaluate(options=>{echoScreen[options.state].restore();return TacticalScreen.prototype.neUpdateEchoMarkers===echoOriginalPrototype&&!Object.prototype.hasOwnProperty.call(echoScreen,'neUpdateEchoMarkers')&&!document.getElementById(options.style);},{state:config.markerPreviewState||'mNEVisual0152Preview',style:config.markerPreviewStyleID||'ne-marker-contrast-preview-0152'}),'preview restores only its owned instance method/style after native teardown');checks++;}
  report.cases.push({name:'ne-echo-markers-top-layer-and-lifecycle',status:'passed',checks,elapsedMs:Date.now()-started});
 }catch(error){report.cases.push({name:'ne-echo-markers-top-layer-and-lifecycle',status:'failed',checks,error:error.stack,elapsedMs:Date.now()-started});}
 finally{await page.close();}
}
module.exports={runEchoMarkers};
