"""Private future native clock wrapper; never starts or deploys a game."""
import time
from pathlib import Path
from bb_agent_bridge.files import copy_verified, read, sha, write

_SESSION = None


def install(client, session):
    global _SESSION
    session = Path(session)
    config = read(session / 'session.json')
    source = Path(config['native011_timing_source'])
    if sha(source) != config['native011_timing_source_sha256']:
        raise ValueError('Private clock source changed before freezing')
    frozen = session / 'timing-helpers.nut'
    copy_verified(source, frozen)
    result = client.call('dev.eval', {'Code': frozen.read_text(encoding='utf-8')})
    if result.get('Installed') is not True or result.get('Version') != 1:
        raise ValueError('Private bounded clock wrapper did not install')
    write(session / 'timing-source.json', {'sha256': sha(frozen),
          'scope': 'Trusted private native clock wrapper; no native date, provider proof or production rewrite'})
    _SESSION = session
    return result


def wait(client, request, timeout=2460):
    if request.get('Requested') is not True or type(request.get('ID')) is not int:
        raise ValueError('Acknowledged private clock fixture identity required')
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        # A timed-out command is unknown; never catch/replay it as a wait.
        status = client.call('timing011.status')
        if status is None or status.get('ID') != request['ID']:
            raise AssertionError('Stale or missing private timing result')
        if status['Status'] != 'pending':
            if _SESSION is not None:
                destination = _SESSION / 'timing-receipts.json'
                rows = read(destination) if destination.is_file() else []
                rows.append(status)
                write(destination, rows)
            if status['Status'] != 'passed':
                raise AssertionError({'private_calendar_fixture_failed': status})
            client.wait_ready(240)
            return status
        time.sleep(.3)
    raise TimeoutError('Private clock observation timed out; inspect/cancel this exact ID without replay')


def advance(client, day):
    return wait(client, client.call('technical.advance', {'Day': day}))


def night(client, *, first_kill=False):
    before = client.status()
    args = {'MaximumDay': int(before['Day']) + 1}
    if first_kill:
        args['FirstKill'] = True
    result = wait(client, client.call('technical.night', args))
    if not result['Latest']['Night'] or result['Latest']['Day'] > args['MaximumDay']:
        raise AssertionError('Bounded night target did not settle within its native day window')
    return result
