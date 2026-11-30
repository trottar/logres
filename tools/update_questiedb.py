#!/usr/bin/env python3
"""Update the separately distributed QuestieDB Forever addon before deployment.

Run only with WoW closed. No provider code is executed or stored in Logres.
"""
import hashlib
import json
import re
import shutil
import stat
import sys
import tempfile
import urllib.request
import zipfile
from pathlib import Path

API = 'https://api.github.com/repos/Questie/QuestieDB/releases/latest'
RELEASE = 'https://github.com/Questie/QuestieDB/releases/download/'
VERSION = re.compile(r'v?(\d+)\.(\d+)\.(\d+)')
TOC = 'QuestieDB_Forever.toc'
MAX_ZIP = 256 * 1024**2
MAX_UNPACKED = 768 * 1024**2
MAX_MEMBERS = 10000


def version_tuple(value):
    m = VERSION.fullmatch(value) if isinstance(value, str) else None
    if not m:
        raise ValueError(f'Unrecognized release version: {value!r}')
    return tuple(int(part) for part in m.groups())


def get(url, limit):
    request = urllib.request.Request(url, headers={'User-Agent': 'Logres-QuestieDB-deploy',
                                                  'Accept': 'application/vnd.github+json' if url == API else 'application/octet-stream'})
    with urllib.request.urlopen(request, timeout=45) as response:
        if not response.geturl().startswith('https://'):
            raise ValueError('Refusing non-HTTPS response')
        data = response.read(limit + 1)
    if len(data) > limit:
        raise ValueError('Response exceeds size limit')
    return data


def latest(fetch=get):
    release = json.loads(fetch(API, 2 * 1024**2))
    if release.get('draft') is not False or release.get('prerelease') is not False:
        raise ValueError('Upstream response is not a stable published release')
    tag = release['tag_name']
    parts = version_tuple(tag)
    version = '.'.join(map(str, parts))
    if tag != 'v' + version:
        raise ValueError('Unexpected release tag')
    name = f'QuestieDB-{version}-Forever.zip'
    assets = [a for a in release['assets'] if a.get('name') == name]
    if len(assets) != 1:
        raise ValueError('Expected exactly one official Forever release asset')
    asset = assets[0]
    url = RELEASE + tag + '/' + name
    if asset.get('browser_download_url') != url or asset.get('state') != 'uploaded':
        raise ValueError('Unexpected release asset URL or state')
    digest = asset.get('digest')
    if not isinstance(digest, str) or not re.fullmatch(r'sha256:[0-9a-f]{64}', digest):
        raise ValueError('No authoritative SHA-256 digest; refusing download')
    size = asset.get('size')
    if type(size) is not int or not 0 < size <= MAX_ZIP:
        raise ValueError('Unexpected release asset size')
    return version, url, digest[7:], size


def metadata(root):
    toc = root / TOC
    if not toc.is_file() or toc.is_symlink():
        return {}
    fields = {}
    for line in toc.read_text(encoding='utf-8-sig').splitlines():
        match = re.fullmatch(r'##\s+([^:]+):\s*(.*?)\s*', line)
        if match:
            fields[match[1].lower()] = match[2]
    return fields


def correct_toc(root, version):
    fields = metadata(root)
    return (fields.get('version', '').removeprefix('v') == version
            and fields.get('x-flavor', '').lower() == 'forever'
            and fields.get('x-mode', '').lower() == 'baked')


def unpack(data, destination, version):
    """Reject unsafe or ambiguous Windows paths before extracting any file."""
    import io
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        infos = archive.infolist()
        if not infos or len(infos) > MAX_MEMBERS or sum(i.file_size for i in infos) > MAX_UNPACKED:
            raise ValueError('Unexpected ZIP inventory')
        names = {}
        for info in infos:
            name = info.filename
            parts = name.rstrip('/').split('/')
            if (parts[0] != 'QuestieDB' or any(not p or p in ('.', '..') or
                    p.endswith((' ', '.')) or re.search(r'[\\:\x00-\x1f<>"|?*]', p) or
                    p.split('.')[0].upper() in {'CON','PRN','AUX','NUL',*[f'COM{i}' for i in range(1,10)],*[f'LPT{i}' for i in range(1,10)]}
                    for p in parts)):
                raise ValueError(f'Unsafe ZIP member: {name!r}')
            if len(parts) == 1 and not info.is_dir():
                raise ValueError('QuestieDB root must be a directory')
            mode = stat.S_IFMT(info.external_attr >> 16)
            if mode not in (0, stat.S_IFDIR if info.is_dir() else stat.S_IFREG):
                raise ValueError(f'Unsupported ZIP member type: {name!r}')
            for end in range(1, len(parts)+1):
                key = '/'.join(parts[:end]).casefold()
                spelling = '/'.join(parts[:end])
                is_dir = end < len(parts) or info.is_dir()
                previous = names.get(key)
                if previous and previous != (spelling, is_dir):
                    raise ValueError(f'Conflicting ZIP paths: {name!r}')
                if previous and not is_dir:
                    raise ValueError(f'Duplicate ZIP member: {name!r}')
                names[key] = spelling, is_dir
        for info in infos:
            path = destination.joinpath(*info.filename.rstrip('/').split('/'))
            if info.is_dir():
                path.mkdir(parents=True, exist_ok=True)
            else:
                path.parent.mkdir(parents=True, exist_ok=True)
                with archive.open(info) as source, path.open('xb') as output:
                    shutil.copyfileobj(source, output)
    root = destination / 'QuestieDB'
    if not correct_toc(root, version):
        raise ValueError('Downloaded archive does not match the expected Forever Baked TOC/version')
    return root


def update(addons, fetch=get):
    addons = Path(addons).resolve(strict=True)
    if not addons.is_dir() or addons.name != 'AddOns':
        raise ValueError('Expected an existing Interface/AddOns directory')
    target = addons / 'QuestieDB'
    if target.is_symlink() or (target.exists() and not target.is_dir()):
        raise ValueError('Refusing to replace a non-directory or symlink QuestieDB installation')
    version, url, digest, size = latest(fetch)
    if correct_toc(target, version):
        print(f'QuestieDB: already current ({version}); no download')
        return 'current'
    fields = metadata(target)
    if fields.get('x-flavor','').lower() == 'forever' and fields.get('x-mode','').lower() == 'baked':
        try:
            installed = version_tuple(fields.get('version'))
        except ValueError:
            installed = None
        if installed is not None and installed > version_tuple(version):
            raise ValueError('Installed Forever version is newer than upstream stable; refusing automatic downgrade')
    print(f'QuestieDB: downloading official Forever {version}', flush=True)
    data = fetch(url, size)
    if len(data) != size or hashlib.sha256(data).hexdigest() != digest:
        raise ValueError('QuestieDB release size/SHA-256 mismatch')
    # Stage and back up on the same filesystem, outside AddOns. Keep the
    # previous directory after success; no third-party data enters the repo.
    with tempfile.TemporaryDirectory(prefix='.logres-questiedb-stage-', dir=addons.parent) as tmp:
        staged = unpack(data, Path(tmp), version)
        backup = None
        backup_dir = None
        if target.exists():
            backup_dir = Path(tempfile.mkdtemp(prefix='QuestieDB-backup-', dir=addons.parent))
            backup = backup_dir / 'QuestieDB'
            target.rename(backup)
        try:
            staged.rename(target)
        except BaseException:
            if backup is not None:
                backup.rename(target)
                backup_dir.rmdir()
            raise
    print(f'QuestieDB: installed and SHA-256 verified ({version})')
    if backup is not None:
        print(f'QuestieDB previous installation: {backup}')
    return 'updated'


def main():
    if len(sys.argv) != 2:
        print('Usage: update_questiedb.py /path/to/Interface/AddOns (WoW closed)', file=sys.stderr)
        return 2
    try:
        update(sys.argv[1])
    except Exception as exc:
        print(f'QuestieDB update FAILED: {exc}. Deployment stopped; do not assume provider is current.', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
