"""Normalize generated originals and package their own native sprite atlas."""
from pathlib import Path
import argparse, hashlib, json, subprocess
from datetime import date
from PIL import Image, ImageOps, ImageDraw
ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'assets-source/0.7.1'
LEGACY=ROOT/'assets-source/0.7.0'
SWORD_TIP=(1271,32)
SWORD_GRIP=(278,991)
def digest(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def fit(source,size,padding=4,rotate=0,fill=False,tight=False):
    image=Image.open(source).convert('RGBA')
    if rotate: image=image.rotate(rotate,resample=Image.Resampling.BICUBIC,expand=True)
    # Ignore imperceptible generated edge pixels when measuring visible bounds;
    # they otherwise shrink a rotated sword inside an apparently empty slot.
    bounds=image.getchannel('A').point(lambda value:255 if value>=16 else 0).getbbox() if tight else image.getbbox()
    image=image.crop(bounds)
    target=(size[0]-2*padding,size[1]-2*padding)
    if fill:image=image.resize(target,Image.Resampling.LANCZOS)
    else:image.thumbnail(target,Image.Resampling.LANCZOS)
    out=Image.new('RGBA',size);out.alpha_composite(image,((size[0]-image.width)//2,(size[1]-image.height)//2));return out

def armament(source):
    # Native greatsword's occupied rectangle is 96x110, inside virtual 130x142
    # brush bounds. Anchor the grip, rather than centering a padded full canvas.
    # New simple-color master, same native grip/tip and occupied brush bounds.
    image=ImageOps.mirror(Image.open(source).convert('RGBA'))
    sx,sy=image.width-1-SWORD_GRIP[0],SWORD_GRIP[1]
    ux,uy=SWORD_GRIP[0]-SWORD_TIP[0],SWORD_TIP[1]-SWORD_GRIP[1];vx,vy=-76,-90
    norm=ux*ux+uy*uy;a=(vx*ux+vy*uy)/norm;b=(vy*ux-vx*uy)/norm
    tx,ty=78,92;c=tx-a*sx+b*sy;d=ty-b*sx-a*sy;den=a*a+b*b
    # Direct bicubic minification point-samples the large master and aliases its
    # straight blade edges. Sample the same affine at 8x, then average down.
    scale=8
    sampled=image.transform((96*scale,110*scale),Image.Transform.AFFINE,
        (a/den/scale,b/den/scale,(-a*c-b*d)/den,-b/den/scale,a/den/scale,(b*c-a*d)/den),
        resample=Image.Resampling.BICUBIC)
    return sampled.resize((96,110),Image.Resampling.LANCZOS)
def export(path,image):
    path.parent.mkdir(parents=True,exist_ok=True);image.save(path);return {'file':path.relative_to(ROOT).as_posix(),'sha256':digest(path),'size':list(image.size)}
def main():
    parser=argparse.ArgumentParser();parser.add_argument('command',choices=['export','check']);parser.add_argument('--brusher',type=Path);parser.add_argument('--require-approved',action='store_true');args=parser.parse_args()
    manifest=SOURCE/'production-manifest.json'
    if args.command=='export':
        if args.brusher is None:parser.error('--brusher is required for export')
        sword=SOURCE/'ashen-oath-master.png';stance=LEGACY/'remembered-cut-master.png';items=ROOT/'mod/gfx/ui/items/weapons/melee'
        # Native equipped greatsword art points down-left and fills its 70x140
        # slot. An upright export made the broad guard appear dagger-sized.
        exports=[export(items/'ne_ashen_oath.png',fit(sword,(70,140),1,208,fill=True,tight=True)),export(items/'ne_ashen_oath_70x70.png',fit(sword,(70,70),2,180,tight=True)),
            export(ROOT/'mod/gfx/ui/skills/ne_remembered_cut.png',fit(stance,(56,56),3))]
        for name in ['bladebound','oathscarred']:
            exports.append(export(ROOT/('mod/gfx/ui/traits/ne_'+name+'.png'),fit(SOURCE/(name+'-master.png'),(56,56),1,tight=True)))
        event_source=ROOT/'assets-source/events/0.7.1'
        for name in ['rumor','stone','draw','unworthy']:
            stem='ne_ashen_oath_'+name;master=event_source/'masters'/(stem+'.png')
            row=export(ROOT/'mod/gfx/ui/events'/(stem+'.png'),Image.open(master).convert('RGBA').resize((210,210),Image.Resampling.LANCZOS))
            exports.append(row)
        sprites=SOURCE/'sprites';sprites.mkdir(exist_ok=True)
        for name,image in [('ne_ashen_oath_armament',armament(sword)),('ne_echo_hex',fit(stance,(32,32),2))]:
            image.save(sprites/(name+'.png'))
        exports.append(export(ROOT/'mod/gfx/ui/skills/ne_echo_hex.png',fit(stance,(32,32),2)))
        mark=fit(stance,(32,32),2)
        for name,factor in [('ne_echo_hex_soft',0.35),('ne_echo_hex',0.7),('ne_echo_hex_bright',1.0)]:
            layer=mark.copy();layer.putalpha(mark.getchannel('A').point(lambda value:int(value*factor)));layer.save(sprites/(name+'.png'))
        (sprites/'metadata.xml').write_text('<brush name="gfx/ne_070.png" version="17">\n'
            '<sprite id="ne_ashen_oath_armament" offsetY="35" ic="FFFFFFFF" width="130" height="142" img="ne_ashen_oath_armament.png" left="-64" right="32" top="-61" bottom="49" />\n'
            '<sprite id="ne_echo_hex" ic="FFFFFFFF" width="32" height="32" img="ne_echo_hex.png" />\n'
            '<sprite id="ne_echo_hex_soft" ic="FFFFFFFF" width="32" height="32" img="ne_echo_hex_soft.png" />\n'
            '<sprite id="ne_echo_hex_bright" ic="FFFFFFFF" width="32" height="32" img="ne_echo_hex_bright.png" />\n</brush>\n',encoding='utf-8')
        brushes=ROOT/'mod/brushes';brushes.mkdir(exist_ok=True)
        run=subprocess.run([str(args.brusher.resolve()),'pack','--gfxPath',str(ROOT/'mod'),str(brushes/'ne_070.brush'),str(sprites)],capture_output=True,text=True,timeout=120)
        if run.returncode:raise ValueError(run.stdout+run.stderr)
        for path in [brushes/'ne_070.brush',ROOT/'mod/gfx/ne_070.png']:
            if not path.is_file():raise ValueError('Atlas output missing: '+str(path))
            exports.append({'file':path.relative_to(ROOT).as_posix(),'sha256':digest(path)})
        board=Image.new('RGB',(840,650),'#24211c');draw=ImageDraw.Draw(board)
        for i,(label,source) in enumerate([('Simpler awakened blade / native slot size',sword),('Stance / affected hexes (unchanged)',stance)]):
            board.paste(fit(source,(240,300),10),(20+i*410,30),fit(source,(240,300),10));draw.text((20+i*410,10),label,fill='white')
            for j,size in enumerate([28,56,112]):
                icon=fit(source,(size,size),2);board.paste(icon,(30+i*410+j*120,355),icon);draw.text((30+i*410+j*120,335),str(size)+' px',fill='white')
        tactical=armament(sword)
        board.paste(tactical,(270,100),tactical);draw.text((260,75),'Tactical: vanilla grip anchor',fill='white')
        for index,positions in enumerate([[(0,0)],[(0,0),(45,0)],[(0,0),(40,-30),(40,30)],[(0,0),(0,0),(40,-30),(40,30)]]):
            draw.text((20+index*205,490),['One hex','Two-hex line','Three-hex arc','Overlapping recordings'][index],fill='white')
            for x,y in positions:
                stamp=fit(stance,(32,32),2);board.paste(stamp,(30+index*205+x,560+y),stamp)
            if index==3:draw.text((40+index*205,550),'2',fill='#ffc86c')
        for i,name in enumerate(['bladebound','oathscarred']):
            icon=fit(SOURCE/(name+'-master.png'),(56,56),1,tight=True);board.paste(icon,(230+i*90,390),icon);draw.text((230+i*90,455),name,fill='white')
        native=Image.open(items/'ne_ashen_oath.png');board.paste(native,(325,185),native)
        board.save(SOURCE/'review-board.png')
        manifest.write_text(json.dumps({'approval':'pending','method':'Built-in ImageGen simplified sword and circular traits; deterministic native-size exports with 8x affine supersampling and LANCZOS reduction for the tactical sword; same native tactical grip and brush bounds. Earlier originals and unchanged stance/hex art are preserved.',
            'armament':{'sprite_size':[96,110],'virtual_size':[130,142],'bounds':[-64,32,-61,49],'offset_y':35,
                'master_tip':list(SWORD_TIP),'master_grip':list(SWORD_GRIP),'sprite_tip':[2,2],'sprite_grip':[78,92]},
            'masters':[{ 'file':x.relative_to(ROOT).as_posix(),'sha256':digest(x)} for x in [sword,stance,SOURCE/'bladebound-master.png',SOURCE/'oathscarred-master.png']], 'exports':exports},indent=2)+'\n',encoding='utf-8')
    data=json.loads(manifest.read_text(encoding='utf-8'))
    if data.get('armament',{}).get('sprite_size')!=[96,110]:raise ValueError('Native greatsword occupied sprite bounds differ')
    with Image.open(SOURCE/'sprites/ne_ashen_oath_armament.png') as image:
        if image.size!=(96,110) or image.tobytes()!=armament(SOURCE/'ashen-oath-master.png').tobytes():raise ValueError('Sword grip alignment drift')
    with Image.open(ROOT/'mod/gfx/ui/items/weapons/melee/ne_ashen_oath.png') as image:
        bounds=image.getchannel('A').point(lambda value:255 if value>=16 else 0).getbbox()
        if image.size!=(70,140) or bounds is None or bounds[2]-bounds[0]<60 or bounds[3]-bounds[1]<132:
            raise ValueError('Equipped sword must fill the native two-handed inventory slot')
    for name in ['bladebound','oathscarred']:
        with Image.open(ROOT/('mod/gfx/ui/traits/ne_'+name+'.png')) as image:
            if image.size!=(56,56) or any(image.getpixel(point)[3] for point in [(0,0),(0,55),(55,0),(55,55)]):
                raise ValueError('Trait badges need native-sized circular art with transparent corners')
    for row in data['masters']+data['exports']:
        path=ROOT/row['file']
        if not path.resolve().is_relative_to(ROOT) or digest(path)!=row['sha256']:raise ValueError('Artwork bytes differ: '+row['file'])
        if path.suffix=='.png':
            with Image.open(path) as image:
                if image.mode!='RGBA' or ('size' in row and list(image.size)!=row['size']):raise ValueError('Invalid art export')
    bound={row['file']:row['sha256'] for row in data['masters']+data['exports']}
    reviewed=hashlib.sha256(json.dumps(bound,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    approval=data.get('approval')
    if args.require_approved:
        if not isinstance(approval,dict) or approval.get('authority')!='human' or not approval.get('approved_by') or approval.get('reviewed_assets_sha256')!=reviewed:
            raise ValueError('0.7 sword/stance production artwork needs exact-hash human approval')
        date.fromisoformat(approval['approved_on'])
    print('PASS sword070 assets: '+('human-reviewed' if isinstance(approval,dict) else str(approval)))
if __name__=='__main__':main()
