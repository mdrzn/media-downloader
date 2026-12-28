"""Run with Windows Python. All inputs are generated locally, no GPU required."""
import functools
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import tempfile
import threading
import subprocess as sp
import sys

app = Path(sys.argv[1] if len(sys.argv)>1 else 'MediaDownloaderBlood.exe').resolve()
tools = Path(os.environ["LOCALAPPDATA"])/"MediaDownloaderBlood"/"tools"
if not (tools/"yt-dlp.exe").exists():
    tools = Path(os.environ["LOCALAPPDATA"])/"MediaDownloader"/"tools"
def execute(*args):
    return sp.run(args, check=True, capture_output=True, timeout=90).stdout.decode('utf-8')

with tempfile.TemporaryDirectory(prefix='md test à ') as tmp:
    root = Path(tmp)
    files = root/'http'
    files.mkdir()
    video = files/'clip.mp4'
    execute(tools/'ffmpeg.exe', '-nostdin','-loglevel','error','-f','lavfi','-i','color=c=black:s=320x240:r=24',
            '-f','lavfi','-i','anullsrc=r=44100:cl=stereo','-t','2','-c:v','libx264','-c:a','aac',video)
    original = video.read_bytes()
    video.with_suffix('.en.srt').write_text('1\n00:00:00,000 --> 00:00:01,000\nHello world!\n')
    server = ThreadingHTTPServer(('127.0.0.1',0),functools.partial(SimpleHTTPRequestHandler,directory=files))
    threading.Thread(target=server.serve_forever,daemon=True).start()
    try:
        for mode in ['video','audio','embed','cancel']:
            target = files if mode=='embed' else root
            src = str(video) if mode=='embed' else 'http://127.0.0.1:%s/clip.mp4'%server.server_port
            try:
                result = execute(app,'--batch',target,mode,src)
                if mode != 'cancel':
                    row = json.loads(result)[0]
                    file = Path(row['media'] if mode=='embed' else row['file'])
                    assert file.exists() and file.suffix == ('.mp3' if mode=='audio' else '.mp4')
                    info = json.loads(execute(tools/'ffprobe.exe','-loglevel','error','-show_streams','-of','json',file))
                    types = [st['codec_type'] for st in info['streams']]
                    assert ('subtitle' in types) == (mode=='embed') and ('video' in types) == (mode!='audio')
                    assert video.read_bytes()==original
                print(mode, 'OK')
            except Exception as e:
                print(e, getattr(e,'stdout',None),getattr(e,'stderr',None))
                for path in root.rglob('*.log'):
                    print(path.name,path.read_text(errors='replace')[-700:])
                raise
    finally:
        server.shutdown()
        server.server_close()
