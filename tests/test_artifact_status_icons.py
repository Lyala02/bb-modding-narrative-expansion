"""Validate real status constructors against existing gfx-rooted PNG resources."""
from pathlib import Path
import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import unittest
import uuid

ROOT=Path(__file__).resolve().parents[1]
SQ=os.environ.get('NE_SQ') or shutil.which('sq.exe')
PRIVATE=ROOT/'artifacts/status-icons'
KEYS={'mournmail','nine_notches','last_man_falchion','pilgrims_coat','bridgekeeper_spear','ashglass_crossbow','hollow_kings_buckler','late_bell','watchmans_token','saints_rib','last_yew','hollow_king_effect','last_breath_effect'}

@unittest.skipUnless(SQ,'NE_SQ supplies the compatible interpreter')
class ArtifactStatusIcons(unittest.TestCase):
    def test_actual_constructor_icons_resolve_gfx_resources(self):
        out=PRIVATE/uuid.uuid4().hex[:8];out.mkdir(parents=True)
        result=subprocess.run([SQ,str(ROOT/'tests/artifact-status-icons-harness.nut'),ROOT.as_posix()],capture_output=True,text=True,cwd=ROOT,timeout=30)
        log=result.stdout+result.stderr;(out/'constructors.log').write_text(log,encoding='utf-8')
        self.assertEqual(result.returncode,0,log);self.assertFalse(result.stderr.strip(),log);self.assertNotIn('AN ERROR',log)
        self.assertIn('ARTIFACT STATUS ICONS PASS 13 constructors',log)
        rows=re.findall(r'^STATUS_ICON ([a-z_]+) ([^\r\n]+)$',result.stdout,re.M)
        self.assertEqual({key for key,_ in rows},KEYS);self.assertEqual(len(rows),13)
        receipt=[]
        for key,icon in rows:
            with self.subTest(key=key):
                self.assertRegex(icon,r'^ui/items/(armor|weapons/(melee|ranged)|shields|accessory)/ne_[a-z_]+_70x70\.png$')
                path=(ROOT/'mod/gfx'/icon).resolve();self.assertTrue(path.is_relative_to(ROOT/'mod/gfx'))
                self.assertTrue(path.is_file(),'Missing actual gfx-rooted status asset: '+icon)
                raw=path.read_bytes();self.assertEqual(raw[:8],b'\x89PNG\r\n\x1a\n');self.assertEqual(raw[12:16],b'IHDR');self.assertEqual(struct.unpack('>II',raw[16:24]),(70,70))
                receipt.append({'key':key,'path':path.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(raw).hexdigest()})
        (out/'resources.json').write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8')

if __name__=='__main__':unittest.main(verbosity=2)
