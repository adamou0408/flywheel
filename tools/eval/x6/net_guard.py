"""T-161 R6：評測時擋掉對外連線。第十八輪 S02-1 的 lead 真的把測試通知送到外部服務，評測不該碰到真人或真服務。
  做法：本機起一個只擋不轉的 HTTP(S) 代理，環境變數指過去；模型 API 的主機與原本就直連的（NO_PROXY）照舊。
  被擋的請求回 403，並在 log 記一行「時間 方法 主機」（不記路徑與內容，網址裡可能有金鑰）；不讓整格失敗。
  擋不到的：不看代理變數、自己開 socket 連出去的程式。"""
import os, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit

KEEP = ("localhost", "127.0.0.1", "::1", "api.anthropic.com")
NAMES = ("HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY", "http_proxy", "https_proxy", "all_proxy")


class _H(BaseHTTPRequestHandler):
    def _no(self):
        host = self.path if self.command == "CONNECT" else (urlsplit(self.path).netloc or self.headers.get("Host") or "?")
        self.server.guard.note(self.command, host.rsplit("@", 1)[-1])
        self.close_connection = True
        self.send_response(403, "Forbidden")
        self.send_header("Content-Length", "0")
        self.send_header("Connection", "close")
        self.end_headers()

    do_CONNECT = do_GET = do_HEAD = do_POST = do_PUT = do_PATCH = do_DELETE = do_OPTIONS = _no

    def log_message(self, *a):
        pass


class Guard:
    def __init__(self, environ=os.environ):
        self.log, self.lock = None, threading.Lock()
        self.srv = ThreadingHTTPServer(("127.0.0.1", 0), _H)
        self.srv.daemon_threads, self.srv.guard = True, self
        threading.Thread(target=self.srv.serve_forever, daemon=True).start()
        self.env = self._env(environ)

    def _env(self, environ):
        url = f"http://127.0.0.1:{self.srv.server_address[1]}"
        old = {environ[n].rstrip("/") for n in NAMES if environ.get(n)}
        env = {k: url for k, v in environ.items() if v.rstrip("/") in old}  # npm、yarn 等各自的代理變數也一起換掉，不留後門
        env.update({n: url for n in NAMES})
        base = urlsplit(environ.get("ANTHROPIC_BASE_URL", "")).hostname
        keep = ",".join(dict.fromkeys([*KEEP, *([base] if base else []),
                                       *filter(None, (environ.get("NO_PROXY") or environ.get("no_proxy") or "").split(","))]))
        env.update(NO_PROXY=keep, no_proxy=keep, NODE_USE_ENV_PROXY="1")  # node 的 fetch 預設不看代理變數
        return env

    def note(self, method, host):
        with self.lock:
            if self.log:
                with open(self.log, "a", encoding="utf-8") as f:
                    f.write(f"{time.strftime('%H:%M:%S')} {method} {host}\n")

    def close(self):
        self.srv.shutdown()
        self.srv.server_close()
