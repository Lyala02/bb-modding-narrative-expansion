"""Compile the small public DCD story-reward catalogue and native perk classes."""
from pathlib import Path
import argparse,json,importlib.util
ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('ne_compiler',ROOT/'tools/compile_content.py');C=importlib.util.module_from_spec(spec);spec.loader.exec_module(C)
spec=importlib.util.spec_from_file_location('ne_v2',ROOT/'tools/content_v2.py');V=importlib.util.module_from_spec(spec);spec.loader.exec_module(V)

def compile_project(project=ROOT):
    data=C.read_json(project/'content/rewards.json');C.fields(data,['schema_version','rewards'],[], 'rewards')
    if data['schema_version']!=1: raise ValueError('unsupported reward schema')
    rows=C.sequence(data['rewards'],'rewards',True)
    if len(rows)>16: raise ValueError('too many reward definitions')
    outputs={};registered=[];seen=set()
    for row in rows:
        C.fields(row,['key','name','description','effects'],['perk_tier'],'reward')
        key=C.text(row['key'],'reward.key',r'[a-z][a-z0-9_]{0,23}')
        if key in seen: raise ValueError('duplicate reward')
        seen.add(key)
        for field,limit in [('name',80),('description',240)]:
            if len(C.text(row[field],'reward.'+field).encode('utf-8'))>limit: raise ValueError('reward text too long')
        if not isinstance(row['effects'],list) or len(row['effects'])>4: raise ValueError('too many reward effects')
        for effect in row['effects']:
            C.fields(effect,['Stat','Value','Condition','Multiply'],[],'reward.effect');C.boolean(effect['Multiply'],'reward.multiply')
            if effect['Condition'] not in ('always','formation','one_hand_empty_offhand'): raise ValueError('unknown reward condition')
            if effect['Multiply']:
                if effect['Stat'] not in ('DamageTotalMult','ThresholdToInflictInjuryMult') or type(effect['Value']) not in (int,float) or not .5<=effect['Value']<=1.5: raise ValueError('invalid multiplier')
            elif effect['Stat'] not in V.STATS|{'FatigueRecoveryRate'} or type(effect['Value']) is not int or not -25<=effect['Value']<=25: raise ValueError('invalid flat reward')
        name='ne_'+key;skill='perk.'+name;icon='ui/perks/'+name+'.png'
        definition={'Name':row['name'],'Description':row['description'],'Icon':icon,'IconDisabled':'ui/perks/'+name+'_disabled.png','Mode':'perk','SkillID':skill,'Script':'scripts/skills/perks/'+name,'Effects':row['effects']}
        if 'perk_tier' in row:
            if type(row['perk_tier']) is not int or not 0<=row['perk_tier']<=6: raise ValueError('invalid reward perk tier')
            definition['PerkTier']=row['perk_tier']
        registered.append('N.Extension.registerStoryReward(N.ID+":"+'+C.literal(key)+','+V.squirrel(definition,C.literal)+');')
        outputs['mod/scripts/skills/perks/'+name+'.nut']=C.HEADER+'this.'+name+' <- this.inherit("scripts/skills/skill",{\n m={},\n function create(){this.m.ID='+C.literal(skill)+';this.m.Name='+C.literal(row['name'])+';this.m.Description='+C.literal(row['description'])+';this.m.Icon='+C.literal(icon)+';this.m.Type=::Const.SkillType.Perk;this.m.Order=::Const.SkillOrder.Perk;this.m.IsActive=false;this.m.IsStacking=false;this.m.IsHidden=false;},\n function onUpdate(properties){if(!("Dossier" in getroottable()))return;::Dossier.applyStoryReward(this.getContainer().getActor(),"mod_narrative_expansion_stage1:'+key+'",properties);}\n});\n'
    distinctions=C.read_json(project/'content/story_distinctions.json');C.fields(distinctions,['schema_version','distinctions'],[],'story distinctions')
    if distinctions['schema_version']!=1: raise ValueError('unsupported distinction schema')
    for row in C.sequence(distinctions['distinctions'],'distinctions'):
        C.fields(row,['key','Name','Description','Flavor','Icon','Tier','Hidden','Title','Benefit'],['IconInset'],'story distinction')
        key=C.text(row['key'],'distinction.key',r'[a-z][a-z0-9_]{0,23}')
        if key in seen: raise ValueError('duplicate story reward/distinction ID')
        seen.add(key)
        for field,limit in [('Name',80),('Description',240),('Flavor',240),('Title',80),('Benefit',160)]:
            if len(C.text(row[field],'distinction.'+field).encode('utf-8'))>limit: raise ValueError('distinction text too long')
        if row['Tier'] not in ('Common','Notable','Renowned','Legendary','Mythical'): raise ValueError('invalid distinction tier')
        C.boolean(row['Hidden'],'distinction.hidden');C.text(row['Icon'],'distinction.icon',r'ui/[a-z0-9_/]+\.png')
        owned_id='N.ID+":"+'+C.literal(key)
        definition={k:v for k,v in row.items() if k not in ('key','IconInset')}
        registered.append('N.Extension.registerStoryDistinction('+owned_id+','+V.squirrel(definition,C.literal)+');')
        if 'IconInset' in row:
            inset=row['IconInset']
            if type(inset) is not int or not 0<=inset<=25: raise ValueError('invalid story distinction icon inset')
            symbol=V.squirrel({'Tier':row['Tier'],'Inset':inset},C.literal)
            registered.append('if("registerMilestoneSymbol" in N.Extension && N.Extension.hasCapability("milestone_symbol_icons_v1"))N.Extension.registerMilestoneSymbol('+owned_id+','+symbol+');')
    outputs['mod/narrative_expansion_stage1/content/rewards.nut']=C.HEADER+'local N=::NarrativeExpansion;\nN.ReflectionLessons <- '+V.squirrel({row['key']:row['effects'] for row in rows},C.literal)+';\nif(!N.Extension.hasCapability("story_rewards_v1"))throw "NE 0.11.8 requires DCD story_rewards_v1";\n'+'\n'.join(registered)+'\n'
    return outputs

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--check',action='store_true');args=parser.parse_args()
    for relative,source in compile_project().items():
        path=ROOT/relative
        if args.check:
            if not path.exists() or path.read_text(encoding='utf-8')!=source: raise ValueError('reward output drift: '+relative)
        else: path.parent.mkdir(parents=True,exist_ok=True);path.write_text(source,encoding='utf-8')
    print('PASS public story reward compilation')
if __name__=='__main__': main()
