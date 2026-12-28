"""Exercise the actual Windows workers on a temporary clip. Requires CUDA."""
import argparse
import hashlib
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import functools
import json
import os
from pathlib import Path
import re
import subprocess as sp
import tempfile
import threading
import time

parser = argparse.ArgumentParser()
parser.add_argument("sample", type=Path)
parser.add_argument("--exe", type=Path, default=Path("MediaDownloaderBlood.exe"))
parser.add_argument("--start", type=int, default=0)
parser.add_argument("--seconds", type=int, default=90)
parser.add_argument("--mode", choices=["cohere", "whisper", "download"], default="cohere")
args = parser.parse_args()
tools = Path(os.environ["LOCALAPPDATA"])/"MediaDownloaderBlood"/"tools"
if not (tools/"yt-dlp.exe").exists():
    tools = Path(os.environ["LOCALAPPDATA"])/"MediaDownloader"/"tools"

class ClipHandler(SimpleHTTPRequestHandler):
    def copyfile(self, source, outputfile):
        # yt-dlp may close its initial format probe before the whole file is sent.
        try:
            super().copyfile(source, outputfile)
        except (ConnectionResetError, ConnectionAbortedError, BrokenPipeError):
            pass

def run(*cmd):
    p = sp.run(cmd, capture_output=True, timeout=360)
    if p.returncode:
        raise RuntimeError((p.returncode, p.stderr[-500:], p.stdout[-500:]))
    return p.stdout.decode("utf-8")

def check_cues(path):
    text = path.read_text(encoding="utf-8-sig")
    times = re.findall(r"^(\d\d):(\d\d):(\d\d),(\d{3}) --> (\d\d):(\d\d):(\d\d),(\d{3})", text, re.M)
    assert times and len(times)==text.count("-->")
    end = 0
    for tup in times:
        h,m,s,ms,h2,m2,s2,ms2 = map(int,tup)
        start = (h*3600+m*60+s)*1000+ms
        finish = (h2*3600+m2*60+s2)*1000+ms2
        if args.mode != "whisper":
            assert end <= start < finish <= args.seconds*1000+150, (end,start,finish)
        end = finish
    return len(times),end

with tempfile.TemporaryDirectory(prefix="md GPU à ") as raw:
    root = Path(raw)
    download = args.mode=="download"
    (root/"in").mkdir()
    clip = root/"in"/"video.mp4"
    run(tools/"ffmpeg.exe","-nostdin","-loglevel","error","-f","lavfi","-i","color=c=black:s=320x180:r=2",
        "-ss",str(args.start),"-i",args.sample,"-t",str(args.seconds),"-map","0:v:0","-map","1:a:0","-c:v","libx264",
        "-c:a","aac","-ac","1","-ar","16000","-shortest",clip)
    before = hashlib.sha256(clip.read_bytes()).digest()
    source = str(clip)
    if download:
        server = ThreadingHTTPServer(("127.0.0.1",0),functools.partial(ClipHandler,directory=clip.parent))
        threading.Thread(target=server.serve_forever,daemon=True).start()
        source = "http://127.0.0.1:%s/video.mp4"%server.server_port
    try:
        start = time.perf_counter()
        try:
            job = json.loads(run(args.exe.resolve(),"--batch",root,args.mode,source))[0]
        finally:
            logs = "\n".join(p.read_text(encoding="utf-8",errors="replace") for p in root.rglob("stage-2.log"))
            print("backend", [x[:100] for x in logs.splitlines() if x.startswith("CUDA ") or "using CUDA" in x],flush=True)
            print("worker tail",logs[-250:],flush=True)
        elapsed = time.perf_counter()-start
        assert ("using CUDA0 backend" if args.mode=="whisper" else "CUDA CUDA") in logs, "No GPU evidence"
        srt = Path(job["srt"])
        cues, end = check_cues(srt)
        assert srt.name.endswith(".en.srt"), srt.name
        media = Path(job["media"])
        tracks = json.loads(run(tools/"ffprobe.exe","-v","error","-show_streams","-of","json",media))["streams"]
        assert any(t["codec_type"]=="subtitle" and t["tags"]["language"]=="eng" for t in tracks)
        assert before == hashlib.sha256(clip.read_bytes()).digest()
        if download:
            assert media.parent==root and list(root.glob("*.mp4"))==[media]
            assert ".md-" not in media.name and str(media.with_suffix(".en.srt"))==str(srt)
        print("PASS",args.mode,"%.2fs wall"%elapsed, cues,"cues, last timestamp",end, "ms, embedded English track")
    finally:
        if download:
            server.shutdown()
            server.server_close()
