#!/usr/bin/env python3
"""Offline release fixtures and deploy ordering; no actual downloads or WoW writes."""
import hashlib
import importlib.util
import io
import json
import os
import subprocess
import tempfile
import zipfile
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('update_questiedb', ROOT / 'tools/update_questiedb.py')
u = importlib.util.module_from_spec(spec)
spec.loader.exec_module(u)

def archive(version='1.1.7', extra=None, flavor='Forever'):
    stream = io.BytesIO()
    with zipfile.ZipFile(stream, 'w') as z:
        z.writestr('QuestieDB/' + u.TOC, f'## Version: {version}\n## X-Flavor: {flavor}\n## X-Mode: baked\n')
        z.writestr('QuestieDB/data.lua', 'return {}\n')
        if extra:
            z.writestr(extra, 'unsafe')
    return stream.getvalue()


def server(data, version='1.1.7', mutate=None, corrupt=False):
    name = f'QuestieDB-{version}-Forever.zip'
    url = u.RELEASE + 'v' + version + '/' + name
    release = {'draft':False, 'prerelease':False, 'tag_name':'v'+version,
               'assets':[{'name':name, 'browser_download_url':url, 'state':'uploaded',
                          'size':len(data),'digest':'sha256:'+hashlib.sha256(data).hexdigest()}]}
    if mutate:
        mutate(release)
    calls=[]
    def fetch(address, limit):
        calls.append(address)
        if address == u.API:
            return json.dumps(release).encode()
        assert address == url and limit == len(data)
        return data[:-1]+bytes([data[-1]^1]) if corrupt else data
    return fetch,calls


def refused(fn):
    try:
        fn()
    except (ValueError,OSError,zipfile.BadZipFile):
        return
    raise AssertionError('Expected refusal')


with tempfile.TemporaryDirectory() as directory:
    root=Path(directory)
    addons=root/'Interface'/'AddOns'; addons.mkdir(parents=True)
    target=addons/'QuestieDB'
    data=archive(); fetch,calls=server(data)
    assert u.update(addons,fetch)=='updated' and len(calls)==2
    assert u.correct_toc(target,'1.1.7')
    assert u.update(addons,fetch)=='current' and len(calls)==3
    assert not list(addons.parent.glob('QuestieDB-backup-*'))
    (target/'old-only.txt').write_text('old')
    before={p.name:p.read_bytes() for p in target.iterdir()}
    def unchanged():
        assert {p.name:p.read_bytes() for p in target.iterdir()}==before
    for bad in ('QuestieDB/../escape','QuestieDB/CON.txt','QuestieDB/Data.lua','OtherAddon/test','QuestieDB/abc\\evil'):
        badfetch,_=server(archive('1.1.8',bad),'1.1.8')
        refused(lambda:u.update(addons,badfetch)); unchanged()
    badfetch,_=server(archive('1.1.8',flavor='TBC'),'1.1.8')
    refused(lambda:u.update(addons,badfetch));unchanged()
    for mutate in (lambda r:r.update(prerelease=True),lambda r:r['assets'][0].pop('digest'),
                   lambda r:r['assets'][0].update(browser_download_url='https://example.org/x')):
        badfetch,_=server(archive('1.1.8'),'1.1.8',mutate)
        refused(lambda:u.update(addons,badfetch));unchanged()
    badfetch,_=server(archive('1.1.8'),'1.1.8',corrupt=True)
    refused(lambda:u.update(addons,badfetch));unchanged()
    refused(lambda:u.update(addons,lambda *a:(_ for _ in ()).throw(OSError('offline'))));unchanged()
    nextfetch,_=server(archive('1.1.8'),'1.1.8')
    original_rename=Path.rename
    def fail_stage(self,dest):
        if self.parent.name.startswith('.logres-questiedb-stage-'):
            raise OSError('injected swap failure')
        return original_rename(self,dest)
    with patch.object(Path,'rename',fail_stage):
        refused(lambda:u.update(addons,nextfetch))
    unchanged(); assert not list(addons.parent.glob('QuestieDB-backup-*'))
    assert u.update(addons,nextfetch)=='updated' and u.correct_toc(target,'1.1.8')
    backup,=addons.parent.glob('QuestieDB-backup-*')
    assert (backup/'QuestieDB'/'old-only.txt').read_text()=='old'
    assert not (target/'old-only.txt').exists()
    refused(lambda:u.update(addons,fetch)); assert u.correct_toc(target,'1.1.8')
    assert not list(addons.parent.glob('.logres-questiedb-stage-*'))
    # Exercise actual deployment script against a fake source and Python
    # wrapper: failed provider update must not remove installed Logres.
    mini=root/'repo'; (mini/'tools').mkdir(parents=True); (mini/'Logres').mkdir()
    (mini/'Logres'/'Logres.toc').write_text('new')
    (mini/'tools'/'deploy_logres.sh').write_bytes((ROOT/'tools'/'deploy_logres.sh').read_bytes())
    dest=addons/'Logres';dest.mkdir();(dest/'Logres.toc').write_text('old')
    binpath=root/'bin';binpath.mkdir(); fake=binpath/'python3'
    fake.write_text('#!/bin/sh\n[ "$1" = "$EXPECT_SCRIPT" ] && [ "$2" = "$EXPECT_ADDONS" ] || exit 9\nexit "$MOCK_RESULT"\n');fake.chmod(0o755)
    env=dict(os.environ,PATH=str(binpath)+':'+os.environ['PATH'],EXPECT_SCRIPT=str(mini/'tools'/'update_questiedb.py'),EXPECT_ADDONS=str(addons),MOCK_RESULT='1')
    cmd=['bash',str(mini/'tools'/'deploy_logres.sh'),str(addons)]
    assert subprocess.run(cmd,env=env).returncode!=0
    assert (dest/'Logres.toc').read_text()=='old'
    env['MOCK_RESULT']='0';subprocess.run(cmd,env=env,check=True)
    assert (dest/'Logres.toc').read_text()=='new'
print('P0518 offline release, installation, safety, rollback and deploy ordering PASS; live download/WSL/Forever UNVERIFIED')
