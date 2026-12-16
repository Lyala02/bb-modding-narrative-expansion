"""Small schema-2 front end for reusable scenes; schema-1 stays unchanged."""
import re


def squirrel(value, literal):
    if isinstance(value, dict):
        return '{' + ', '.join('[' + literal(k) + '] = ' + squirrel(v, literal) for k, v in value.items()) + '}'
    if isinstance(value, list):
        return '[' + ', '.join(squirrel(v, literal) for v in value) + ']'
    return literal(value)


def event_code(project, source, data, refs, resources, api):
    fields, text, integer, fail = (api[k] for k in ('fields', 'text', 'integer', 'fail'))
    boolean, sequence, literal = (api[k] for k in ('boolean', 'sequence', 'literal'))
    where = source.relative_to(project).as_posix()
    reward_keys={row['key'] for row in api['read_json'](project/'content/rewards.json')['rewards']}
    distinction_keys={row['key'] for row in api['read_json'](project/'content/story_distinctions.json')['distinctions']}
    fields(data, ['schema_version','id','state_prefix','title','image','weight','text','schedule','setting','actors','choices'], ['contest','pack','on_choice','on_enter','on_prompt','when','variants','on_preflight','on_result'], where)
    if data['schema_version'] != 2 or type(data['schema_version']) is not int: fail(where, 'expected schema version 2')
    for key, pattern in [('id',r'event\.ne_[a-z0-9_]+'),('state_prefix',api['KEY']),('title',None),('text',None)]: text(data[key],where+'.'+key,pattern)
    if len(data['title'].encode('utf-8'))>80: fail(where,'scene title exceeds the public DCD title bound')
    integer(data['weight'],where+'.weight',positive=True)
    if data.get('pack','Stories') not in ('Stories','Backgrounds'): fail(where,'unknown scene pack')
    image=text(data['image'],where+'.image',r'gfx/ui/events/ne_[a-z0-9_]+\.png')
    if image not in resources: fail(where,'missing scene painting '+image)
    schedule=data['schedule']; fields(schedule,['key','family','minimum_day','cooldown_days','maximum_occurrences'],['competition'],where+'.schedule')
    text(schedule['key'],where+'.schedule.key',r'[a-z][a-z0-9_]{0,19}')
    if schedule['family'] not in ('company','adventuring'): fail(where,'unknown schedule family')
    for key in ('minimum_day','cooldown_days','maximum_occurrences'): integer(schedule[key],where+'.schedule.'+key,positive=True)
    if (schedule['maximum_occurrences']>3 and not (schedule['maximum_occurrences']==2147483647 and schedule['cooldown_days']>=100)) or not 20<=schedule['cooldown_days']<=365: fail(where,'scene repeat limits exceeded')
    boolean(schedule.get('competition',False),where+'.schedule.competition')
    setting=data['setting']; fields(setting,['terrain','time','minimum_roster'],['resources','background','near_settlement','performer'],where+'.setting')
    if setting['terrain'] not in ('any','water','mountains','marsh','open','ruins','road','forest','remote'): fail(where,'unknown scene terrain')
    if setting['time'] not in ('any','day','night','evening'): fail(where,'unknown scene time')
    if not 1<=integer(setting['minimum_roster'],where+'.minimum_roster')<=20: fail(where,'invalid minimum roster')
    if 'background' in setting: api['reference'](refs,'backgrounds',setting['background'],where+'.setting.background')
    if 'near_settlement' in setting and not 1<=integer(setting['near_settlement'],where+'.near_settlement')<=6: fail(where,'invalid settlement distance')
    boolean(setting.get('performer',False),where+'.performer')
    resource_names={'crowns','medicine','tools','ammo','food'}
    if not isinstance(setting.get('resources',{}),dict): fail(where,'setting resources need an object')
    for key,amount in setting.get('resources',{}).items():
        if key not in resource_names or not 0<=integer(amount,where+'.resources')<=1000: fail(where,'invalid scene resource')
    actors={}; native_actors=[]
    selectors=sequence(data['actors'],where+'.actors')
    for actor in selectors:
        fields(actor,['id','profile'],['perk','stat','optional','without_trait','background','filter','minimum_service'],where+'.actor')
        boolean(actor.get('optional',False),where+'.actor.optional')
    # Reserve scarce roles (a writer, newcomer, injured brother) before broad
    # roles can consume them. Optional roles must never displace required ones.
    for actor in sorted(selectors,key=lambda a:(bool(a.get('optional',False)),a.get('profile') in ('healthy','brother') and 'background' not in a and 'filter' not in a)):
        key=text(actor['id'],where+'.actor.id',api['IDENTIFIER'])
        if key in actors or len(actors)>=5: fail(where,'duplicate or too many scene actors')
        if actor['profile'] not in ('healthy','brother','learner','writer','newcomer','discontent','troubled','veteran','wounded','newest'): fail(where,'unknown actor profile')
        if actor['profile']=='learner' and (not isinstance(actor.get('perk'),str) or actor['perk'] not in reward_keys): fail(where,'unknown learner perk')
        if 'stat' in actor and actor['stat'] not in STATS: fail(where,'unknown selection stat')
        actor=dict(actor)
        if 'background' in actor: actor['background']=api['reference'](refs,'backgrounds',actor['background'],where+'.actor.background')['id']
        if 'minimum_service' in actor and not 1<=integer(actor['minimum_service'],where+'.actor.minimum_service')<=1000: fail(where,'invalid service requirement')
        if 'filter' in actor: api['callback'](project,actor['filter'],'actor_filter',where)
        if 'without_trait' in actor: actor['without_trait']=api['reference'](refs,'traits',actor['without_trait'],where+'.actor.without_trait')['id']
        actors[key]='character'
        selector=squirrel(actor,literal)
        native_actors.append('{ID='+literal(key)+', Optional='+literal(actor.get('optional',False))+', function select(ctx){return N.Scenes.select(ctx,'+selector+');}, function qualified(ctx,bro){return bro==null ? '+literal(actor.get('optional',False))+' : N.Scenes.qualifies(bro,'+selector+',ctx);}}')

    def weights(values):
        if not isinstance(values,dict) or not values or len(values)>3: fail(where,'checks need one to three stat weights')
        for key,value in values.items():
            if key not in STATS or not 1<=integer(value,where+'.weight')<=100: fail(where,'invalid stat weight')
        if sum(values.values())!=100: fail(where,'stat weights must sum to 100')

    contest=data.get('contest')
    if contest is not None:
        fields(contest,['actors','weights'],[],where+'.contest'); weights(contest['weights'])
        if not isinstance(contest['actors'],list) or not 2<=len(contest['actors'])<=3 or len(set(contest['actors']))!=len(contest['actors']) or any(a not in actors for a in contest['actors']): fail(where,'invalid contest participants')
        actors['winner']='character'

    def effects(values, available):
        result=[]
        for value in sequence(values,where+'.effects'):
            if not isinstance(value,dict) or 'type' not in value: fail(where,'effect needs a type')
            op=value['type']
            if op in ('AddItem','AddTrait','Recruit','CharacterFlag'):
                result.append('E.'+api['primitive'](value,api['EFFECTS'],refs,available,where+'.effect')); continue
            specs={'Resource':['resource','amount'],'Mood':['actor','amount','reason'],'MoodAll':['amount','reason'],'Injury':['actor','severity'],
                   'Stat':['actor','stat','amount'],'BrawlDeaths':['actors'],'Watchman':['actor'],
                   'SongResolve':['actor','amount'],'Specialist':['actor','profession']}
            if op not in specs: fail(where,'unknown scene effect '+str(op))
            fields(value,['type']+specs[op],['optional'] if op=='Mood' else [],where+'.effect')
            if 'optional' in value: boolean(value['optional'],where+'.effect.optional')
            if 'actor' in value and available.get(value['actor'])!='character': fail(where,'effect actor is unavailable')
            if op=='Resource':
                if value['resource'] not in resource_names or not -1000<=integer(value['amount'],where+'.amount')<=1000 or value['amount']==0: fail(where,'invalid resource change')
                if value['resource']!='crowns' and value['amount']>0: fail(where,'supplies may only be spent')
            elif op in ('Mood','MoodAll'):
                amount=api['scalar'](value['amount'],where+'.amount'); text(value['reason'],where+'.reason')
                if type(amount) not in (float,int) or not -0.5<=amount<=0.5 or amount==0: fail(where,'invalid mood change')
                if len(value['reason'].encode('utf-8'))>160: fail(where,'mood reason too long')
            elif op=='Injury':
                if value['severity'] not in ('light','brawl','helping'): fail(where,'unknown native injury pool')
            elif op=='Stat':
                if value['stat'] not in STATS or not 1<=integer(value['amount'],where+'.amount')<=3 or schedule['maximum_occurrences']!=1: fail(where,'permanent stat reward must be small and campaign-unique')
            elif op=='SongResolve':
                if integer(value['amount'],where+'.amount') not in (-1,1): fail(where,'song encouragement must be +1 or -1')
            elif op=='Specialist':
                if value['profession'] not in ('cantor','ropewalker'): fail(where,'unknown specialist')
            elif op=='BrawlDeaths':
                if schedule['key']!='brawl' or value['actors']!=['first','second'] or schedule['maximum_occurrences']!=1: fail(where,'lethal effect requires the reviewed brawl configuration')
                if any(a not in available for a in value['actors']): fail(where,'missing brawl instigators')
            result.append('N.Scenes.effect('+squirrel(value,literal)+')')
        return '['+', '.join(result)+']'

    def records(values, available):
        result=[]
        for value in sequence(values,where+'.dcd'):
            fields(value,['actor','key','memory'],['distinction','reward','item'],where+'.dcd')
            if available.get(value['actor'])!='character': fail(where,'memory actor is unavailable')
            text(value['key'],where+'.memory.key',r'[a-z][a-z0-9_]{0,19}')
            if len(('mod_narrative_expansion_stage1:'+schedule['key']+'.'+value['key']).encode('utf-8'))>64: fail(where,'combined memory instance ID exceeds 64 bytes')
            if len(text(value['memory'],where+'.memory').encode('utf-8'))>256: fail(where,'memory exceeds 256 bytes')
            if 'reward' in value and value['reward'] not in reward_keys: fail(where,'unknown story reward')
            if 'distinction' in value and value['distinction'] not in distinction_keys: fail(where,'unknown story distinction')
            if 'item' in value: text(value['item'],where+'.item',r'[a-z0-9_.]{1,64}')
            result.append(value)
        return squirrel(result,literal)

    choices=[]; ids=set(); parents={}; fallback=set()
    for choice in sequence(data['choices'],where+'.choices',nonempty=True):
        fields(choice,['id','label','text'],['from','next','requires','needs','effects','dcd','check','success','failure','image','when'],where+'.choice')
        key=text(choice['id'],where+'.choice.id',api['IDENTIFIER'])
        if key=='A' or key in ids: fail(where,'duplicate/reserved choice ID')
        ids.add(key); parent=choice.get('from','A');text(parent,where+'.choice.from',api['IDENTIFIER']);parents[key]=parent
        requires=choice.get('requires',{})
        if not isinstance(requires,dict): fail(where,'choice resource requirements need an object')
        for resource,amount in requires.items():
            if resource not in resource_names or not 1<=integer(amount,where+'.requires')<=1000: fail(where,'invalid choice resource requirement')
        needs=choice.get('needs',[])
        if not isinstance(needs,list) or any(a not in actors for a in needs): fail(where,'unknown required scene actor')
        if not requires and not needs and 'when' not in choice: fallback.add(parent)
        scene_image=choice.get('image',image)
        if scene_image not in resources: fail(where,'missing outcome painting')
        node={'ID':key,'Label':text(choice['label'],where+'.label'),'Text':'[img]'+scene_image+'[/img]'+text(choice['text'],where+'.text'),
              'Close':'Back to the road.','Outcome':key.lower(),'From':parent,'Next':boolean(choice.get('next',False),where+'.next')}
        values=[k+' = '+literal(v) for k,v in node.items()]
        guards=['C.HasActor('+literal(a)+')' for a in needs]
        if requires: guards.append('N.Scenes.resourceCondition('+squirrel(requires,literal)+')')
        if 'when' in choice: guards.append('C.test("scene_choice_unavailable",'+api['callback'](project,choice['when'],'on_enter',where)+')')
        possible_effects=list(choice.get('effects',[]))
        for variant in ('success','failure'):
            if isinstance(choice.get(variant),dict): possible_effects+=choice[variant].get('effects',[])
        if any(e.get('type')=='AddItem' for e in possible_effects): guards.append('C.StashRoom()')
        if any(e.get('type')=='Recruit' for e in possible_effects): guards.append('C.RosterRoom()')
        values+=['Requires = ['+', '.join(guards)+']']
        available=actors.copy(); values+=['Effects = '+effects(choice.get('effects',[]),available),'Records = '+records(choice.get('dcd',[]),available)]
        if node['Next'] and any(k in choice for k in ('effects','dcd','check','success','failure')): fail(where,'choice branches cannot apply effects')
        if 'check' in choice:
            check=choice['check'];fields(check,['actor'],['weights','difficulty','contest'],where+'.check')
            if check['actor'] not in actors: fail(where,'missing check actor')
            if check.get('contest',False):
                if contest is None or check['actor'] not in contest['actors']: fail(where,'contest choice must name a competitor')
            else:
                weights(check.get('weights'));difficulty=integer(check.get('difficulty'),where+'.difficulty')
                if not 10<=difficulty<=90: fail(where,'invalid check difficulty')
            values.append('Check = '+squirrel(check,literal))
            for field in ('success','failure'):
                variant=choice.get(field);fields(variant,['text','effects'],['dcd'],where+'.'+field)
                available=actors.copy(); values.append(field.capitalize()+' = {Text='+literal('[img]'+scene_image+'[/img]'+text(variant['text'],where+'.'+field+'.text'))+', Effects='+effects(variant['effects'],available)+', Records='+records(variant.get('dcd',[]),available)+'}')
        elif any(k in choice for k in ('success','failure')): fail(where,'outcome variants require a check')
        choices.append('{'+', '.join(values)+'}')
    for key,parent in parents.items():
        if parent!='A' and (parent not in ids or not next(c for c in data['choices'] if c['id']==parent).get('next',False)): fail(where,'choice has an unknown branch parent')
        visited={key}; cursor=parent
        while cursor!='A':
            if cursor in visited: fail(where,'choice cycle')
            visited.add(cursor);cursor=parents[cursor]
        if len(visited)>2: fail(where,'scenes support at most two decisions')
    required={'A'}|{c['id'] for c in data['choices'] if c.get('next',False)}
    if not required<=fallback: fail(where,'each decision needs a resource-free exit')
    setting=dict(setting)
    if 'background' in setting: setting['background']=refs['backgrounds'][setting['background']]['script'].rsplit('/',1)[-1]
    scene={'Schedule':schedule,'Setting':setting,'Contest':contest}
    if 'variants' in data:
        variants=sequence(data['variants'],where+'.variants')
        if len(variants)!=3: fail(where,'repeated performances need three authored variants')
        scene['Variants']=['[img]'+image+'[/img]'+text(v,where+'.variant') for v in variants]
    lines=[api['HEADER'].rstrip(),'// Source: '+where+' (schema_version=2)','local N=::NarrativeExpansion; local E=N.Effects; local C=N.Conditions;','N.Registry.register({',
           'ID='+literal(data['id'])+', StatePrefix='+literal(data['state_prefix'])+', Title='+literal(data['title'])+', Weight='+str(data['weight'])+',',
           'Pack='+literal(data.get('pack','Stories'))+', Text='+literal('[img]'+image+'[/img]'+data['text'])+', Scene='+squirrel(scene,literal)+',',
           'Conditions=[N.Scenes.condition('+squirrel(setting,literal)+')], Actors=['+', '.join(native_actors)+'],']
    if 'on_preflight' in data: lines.append('beforeChoice='+api['callback'](project,data['on_preflight'],'on_choice',where)+',')
    if 'on_prompt' in data: lines.append('onPrompt='+api['callback'](project,data['on_prompt'],'on_prompt',where)+',')
    if 'on_enter' in data: lines.append('onEnter='+api['callback'](project,data['on_enter'],'on_enter',where)+',')
    if 'when' in data: lines.append('When='+api['callback'](project,data['when'],'on_enter',where)+',')
    if 'on_choice' in data: lines.append('onChoice='+api['callback'](project,data['on_choice'],'on_choice',where)+',')
    if 'on_result' in data: lines.append('onResult='+api['callback'](project,data['on_result'],'on_choice',where)+',')
    return '\n'.join(lines+['Choices=['+',\n'.join(choices)+']','});',''])


STATS={'Hitpoints','Bravery','Stamina','Initiative','MeleeSkill','RangedSkill','MeleeDefense','RangedDefense'}
