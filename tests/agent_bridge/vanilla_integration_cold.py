from bb_agent_bridge.files import read,write,sha,copy_verified
from pathlib import Path
import time


def run(client,session):
    config=read(session/'session.json');environment=client.call('integration.environment');write(session/'work-environment.json',environment)
    if config.get('integration_require_quiet_window',False):
        assert not environment['Video']['Fullscreen'] and not environment['Video']['Borderless'] and all(v==0 for v in environment['Audio'].values())
    if config.get('integration_require_display_ack',False):
        print('REVIEW work environment',flush=True);end=time.monotonic()+900
        while not (session/'work-environment-ack.json').exists():
            if time.monotonic()>end:raise TimeoutError('Requested cold-process display setup not acknowledged')
            time.sleep(.3)
        assert read(session/'work-environment-ack.json')['verified']
    client.call('campaign.load',{'Suffix':'ClassLearning'});client.wait_ready(180,after_epoch=0)
    source=Path(config['integration_expected'])
    assert sha(source)==config['integration_expected_sha256']
    copy_verified(source,session/'expected-integration-cold.json');expected=read(session/'expected-integration-cold.json')
    actual=client.call('integration.snapshot');assert actual==expected
    return {'schema':1,'all_passed':True,'cases':[{'case':'independent_cold_load_of_native_classes_conversion_and_learning','passed':True,'facts':actual}]}
