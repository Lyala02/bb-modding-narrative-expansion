"""Screenshot-reviewed actual MSU controls and native detached story catalogue."""
import time
from bb_agent_bridge.files import write


def run(client,session):
    cases=[]
    def wait(predicate,timeout=180):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            try:s=client.status()
            except (FileNotFoundError,TimeoutError):time.sleep(.3);continue
            if s.get('SettingsVisible') and not s.get('SettingsAnimating') and s['Mode']=='menu':client.call('settings.accept_defaults')
            if predicate(s):return s
            time.sleep(.3)
        raise TimeoutError(str(client.status()))
    def review(label):
        write(session/('review-'+label+'.json'),{'surface':label});print('REVIEW',label,flush=True)
        end=time.monotonic()+900
        while not (session/('review-'+label+'-ack.json')).exists():
            if time.monotonic()>end:raise TimeoutError('Screenshot review not acknowledged: '+label)
            time.sleep(.3)
    wait(lambda s:s['Mode']=='menu');client.call('campaign.start',{'Ironman':False,'Seed':'REVIEWTOOLS'})
    wait(lambda s:s['EventVisible'] and not s['EventAnimating'])
    client.call('event.choose',{'Event':'event.southern_quickstart_scenario_intro','Index':0});wait(lambda s:s['Ready'])
    client.call('world.pause',{'Paused':True});client.call('audit.initialize')
    owner=client.call('review.prepare_owner');assert owner=={'Owned':True,'Rows':114,'DCDTest':True,'NETest':True,'NETestingPage':True}
    cases.append({'case':'normal_packages_plus_optional_review_companion_startup','passed':True,'facts':owner})
    before=client.call('review.snapshot');client.call('review.open_settings')
    wait(lambda s:s['SettingsVisible'] and not s['SettingsAnimating'])
    # The agent navigates the actual MSU DOM, selects a story and presses the
    # visible Review button through the bridge, then captures the native UI.
    review('msu-review-page')
    wait(lambda s:s['EventID']=='event.release_review_gallery' and s['EventVisible'] and not s['EventAnimating'])
    initial=client.call('event.inspect');assert 'Visual preview' in initial['Text'] and 'Page 1 /' in initial['Text']
    review('native-story-gallery')
    ident='event.release_review_gallery';client.call('event.choose',{'Event':ident,'Index':1})
    wait(lambda s:s['EventVisible'] and not s['EventAnimating']);second=client.call('event.inspect');assert second['Text']!=initial['Text'] and 'Page 2 /' in second['Text']
    client.call('event.choose',{'Event':ident,'Index':0});wait(lambda s:s['EventVisible'] and not s['EventAnimating'])
    assert client.call('event.inspect')['Text']==initial['Text']
    client.call('event.choose',{'Event':ident,'Index':2});wait(lambda s:s['Ready'])
    after=client.call('review.snapshot');assert before==after
    cases.append({'case':'actual_msu_button_native_gallery_navigation_preserves_money_roster_and_owned_ledgers','passed':True,'facts':{'Rows':114,'Pages':362,'NativeOptions':len(initial['Options'])}})
    saved=client.call('campaign.save',{'Suffix':'Gallery'});time.sleep(3)
    write(session/'review-checkpoint.json',{'name':saved['Name'],'before':after})
    cases.append({'case':'native_review_checkpoint_written','passed':True,'facts':saved})
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Optional review companion only. Detached original prose/art paths with supplied names; native event renderer and actual MSU controls. No gameplay or human art approval implied.'}
