"""Independent exact-build cold continuation of DirectorResolved."""
from pathlib import Path
import time
from bb_agent_bridge.files import read,write,sha,copy_verified


def run(client,session):
    config=read(session/'session.json');actual=client.call('director.environment');write(session/'work-environment.json',actual)
    if config.get('integration_require_quiet_window',False):
        assert not actual['Video']['Fullscreen'] and not actual['Video']['Borderless'] and all(v==0 for v in actual['Audio'].values())
    if config.get('integration_require_display_ack',False):
        print('REVIEW cold director work environment',flush=True);end=time.monotonic()+900
        while not (session/'work-environment-ack.json').exists():
            if time.monotonic()>end:raise TimeoutError('Human monitor placement pending')
            time.sleep(.3)
        assert read(session/'work-environment-ack.json')['verified']
    source=Path(config['integration_expected'])
    assert sha(source)==config['integration_expected_sha256'];copy_verified(source,session/'expected-director-cold.json')
    client.call('campaign.load',{'Suffix':'DirectorResolved'});client.wait_ready(180,after_epoch=0)
    actual=client.call('director.snapshot');assert actual==read(session/'expected-director-cold.json')
    return {'schema':1,'all_passed':True,'cases':[{'case':'independent_native_cold_rest_and_instance_receipts','passed':True,'facts':actual}]}
