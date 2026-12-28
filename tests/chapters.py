"""Check chapter generation without external accounts, transcripts or inference fees."""
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
import json, os, tempfile, subprocess, threading
from pathlib import Path
class API(BaseHTTPRequestHandler):
    def do_POST(self):
        assert self.path=="/v1/chat/completions"
        body=json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        assert body["model"]=="fixture"
        prompt=body["messages"][0]["content"]
        assert "Alpha" in prompt and "Beta" in prompt and "Gamma" in prompt
        assert "Authorization" not in self.headers
        content=json.dumps([dict(start='0:00:00',title="Windows testing"), dict(start='0:02:00',title="Results")])
        data=json.dumps(dict(choices=[dict(message=dict(role="assistant",content=content))])).encode()
        self.send_response(200)
        self.send_header("Content-Type","application/json")
        self.send_header("Content-Length",str(len(data)))
        self.end_headers()
        self.wfile.write(data)
def run(*cmd):
    p=subprocess.run(cmd,capture_output=True,timeout=60)
    if p.returncode: raise RuntimeError((p.returncode, p.stdout[-600:], p.stderr[-500:]))
    return p.stdout
tools = Path(os.environ["LOCALAPPDATA"])/"MediaDownloaderBlood"/"tools"
if not (tools/"yt-dlp.exe").exists():
    tools = Path(os.environ["LOCALAPPDATA"])/"MediaDownloader"/"tools"
server=ThreadingHTTPServer(('127.0.0.1',0),API)
threading.Thread(target=server.serve_forever,daemon=True).start()
try:
    with tempfile.TemporaryDirectory(prefix="capitoli à ") as temp:
        path=Path(temp)
        video=path/"clip.mp4"
        run(tools/'ffmpeg.exe','-nostdin','-loglevel','error','-f','lavfi','-i','color=c=black:s=320x240:r=1','-t','240','-c:v','libx264',video)
        srt=video.with_suffix('.en.srt')
        srt.write_text('1\n00:00:00,000 --> 00:00:01,000\nAlpha\n\n2\n00:01:00,000 --> 00:01:01,000\nBeta\n\n3\n00:02:00,000 --> 00:02:01,000\nGamma\n')
        addr='http://127.0.0.1:%s/v1/chat/completions'%server.server_port
        exe=Path("MediaDownloaderBlood.exe").resolve()
        original=video.read_bytes()
        run(exe,"--batch",path,"chapter-test",addr,video)
        assert video.read_bytes()==original
        output=path/"clip.chapters.mp4"
        chapters=json.loads(run(tools/'ffprobe.exe','-v','error','-show_chapters','-of','json',output))['chapters']
        assert len(chapters)==2 and chapters[0]['tags']['title']=='Windows testing', chapters
        assert float(chapters[1]['start_time'])==120 and chapters[1]['tags']['title']=='Results'
        assert subprocess.run([exe,"--batch",path,"chapter-test",addr,video],timeout=30).returncode==65
        assert video.read_bytes()==original
        print("PASS synthetic transcript, local HTTP API, FFmpeg remux and FFprobe chapter names/times")
finally:
    server.shutdown()
    server.server_close()
