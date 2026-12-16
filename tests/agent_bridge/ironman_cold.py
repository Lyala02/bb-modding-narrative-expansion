"""Cold Ironman archives plus screenshot-reviewed, read-only native archive UIs."""
import json
import time
from bb_agent_bridge.files import read,sha,write


def run(client,session):
    config=read(session/'session.json')
    parents=[p.parent for p in session.parent.glob('*/session.json') if sha(p)==config['resume']['parent_manifest_sha256']]
    assert len(parents)==1
    expected=read(parents[0]/'expected-personal-cold.json');cases=[]
    client.call('campaign.load_native',{'Name':config['resume']['name'].removesuffix('.sav')});client.wait_ready(150)
    client.call('world.pause',{'Paused':True});client.call('audit.initialize')
    actual=client.call('audit.personal_archives',expected['args']);assert actual==expected['state']
    cases.append({'case':'cold_ironman_training_recovery_fallen_former_and_company','passed':True,'facts':actual})
    extension=client.script('local D=::DynamicCharacterDossier,d=D.ArchivePages.get(D.Memorials.current(),'+str(expected['args']['Learner'])+');return d.Extensions;')
    training=extension['Providers']['mod_narrative_expansion_stage1']['Presentations']['mod_narrative_expansion_stage1:training']
    assert training['Title']=='Shield Drill' and training['Day']==1 and '3 less Fatigue' in training['Text']
    cases.append({'case':'cold_saved_training_presentation_and_date','passed':True,'facts':training})
    epochs=client.script('return {Campaign=::DynamicCharacterDossier.CampaignEpoch,Memorial=::DynamicCharacterDossier.MemorialEpoch};')
    client.call('dev.js',{'Code':'var previous=WorldObituaryScreen.prototype.show;WorldObituaryScreen.prototype.show=function(){window.agentAuditObituary=this;return previous.apply(this,arguments);};return true;'})
    client.script('::World.State.topbar_options_module_onObituaryButtonClicked();return true;');time.sleep(2)
    for kind,uid,epoch in [('fallen',expected['args']['Learner'],epochs['Memorial']),('former',expected['args']['Former'],epochs['Campaign'])]:
        method='openDCDMemorial' if kind=='fallen' else 'openDCDFormer'
        client.call('dev.js',{'Code':'var o=window.agentAuditObituary;o.closeDCDMemorial(false);o.selectDCDArchiveTab('+json.dumps(kind)+');return true;'})
        if kind=='former':
            deadline=time.monotonic()+30
            while time.monotonic()<deadline:
                if client.call('dev.js',{'Code':'var o=window.agentAuditObituary;return o.mDCDFormerLoaded&&!o.mDCDPagePending;'}):break
                time.sleep(.3)
            else:raise TimeoutError('Native Former page not ready')
        client.call('dev.js',{'Code':'var o=window.agentAuditObituary;if(!o)throw Error("Native obituary instance missing");o.closeDCDMemorial(false);o.'+method+'('+json.dumps(uid)+','+json.dumps(epoch)+',null);return true;'})
        deadline=time.monotonic()+30;view=None
        while time.monotonic()<deadline:
            view=client.call('dev.js',{'Code':'var o=window.agentAuditObituary,v=o&&o.mDCDMemorialView,b=v&&v.mDataSource.getSelectedBrother(),d=b&&b.dossier;return d?{UID:d.UID,Memorial:d.Memorial===true,Former:d.Former===true,Name:d.Name}:null;'})
            if view and view['UID']==uid:break
            time.sleep(.3)
        assert view and view['UID']==uid and (view['Memorial'] if kind=='fallen' else view['Former'])
        label='cold-'+kind;write(session/('review-'+label+'.json'),{'surface':label,'view':view});print('REVIEW',label,flush=True)
        deadline=time.monotonic()+900
        while not (session/('review-'+label+'-ack.json')).exists():
            if time.monotonic()>deadline:raise TimeoutError('Screenshot review not acknowledged: '+label)
            time.sleep(.3)
        cases.append({'case':'native_readonly_'+kind+'_ui','passed':True,'facts':view})
    client.call('dev.js',{'Code':'var o=window.agentAuditObituary;o.closeDCDMemorial(false);o.notifyBackendCloseButtonPressed();return true;'})
    client.wait_ready(30)
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Imports only the exact source-bound disposable parent campaign. No reconstruction of paid training, recovery or archives.'}
