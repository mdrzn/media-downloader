"""Windows x64. Exercise the release worker with an isolated DLL and generated PCM."""
import os
from pathlib import Path
import re
import shutil
import subprocess as sp
import sys
import tempfile

exe = Path(sys.argv[1] if len(sys.argv) > 1 else 'MediaDownloaderBlood.exe').resolve()
clang = shutil.which('clang') or Path(os.environ['ProgramFiles'])/'LLVM/bin/clang.exe'
with tempfile.TemporaryDirectory(prefix='md-recovery-') as name:
    root = Path(name)
    dll = root/'MediaDownloaderBlood/tools/cohere-0.6.0-cu12/transcribe.dll'
    dll.parent.mkdir(parents=True)
    sp.run([clang, '-shared', '-nostdlib', '-fuse-ld=lld', '-Wl,/noentry',
            Path(__file__).with_name('transcribe_fixture.c'), '-o', dll], check=True)
    data = b''.join(bytes([n, 0])*400800 for n in (1, 2, 3)) + b'\x04\x00'*120000
    cache = root/'.cohere-resume'

    def worker(job):
        directory = root/job
        directory.mkdir()
        pcm = directory/'audio.pcm'
        pcm.write_bytes(data)
        proc = sp.run([exe, '--speech', pcm, 'en', root], capture_output=True,
                      timeout=30, env=dict(os.environ, LOCALAPPDATA=name))
        text = proc.stdout.decode('utf-8')
        print(proc.returncode, text.strip())
        return proc.returncode, text, pcm.with_suffix('.srt')

    code, log, out = worker('job1')
    assert code == 11 and 'status 5' in log and log.count('SPLIT') == 2
    assert not out.exists() and len(list(cache.glob('*.json'))) == 3
    code, log, out = worker('job2')
    assert code == 0 and 'RESUMED 3 clips' in log and not list(cache.glob('*.json'))
    text = out.read_text(encoding='utf-8-sig')
    assert re.findall(r'^[a-z-]+$', text, re.M) == ['first','left-a','left-b','right','third','last']
    assert '00:00:25,050 -->' in text and '00:01:15,150 -->' in text
    print('PASS nested split, retained siblings, resume in new job, ordered SRT, cleanup')
