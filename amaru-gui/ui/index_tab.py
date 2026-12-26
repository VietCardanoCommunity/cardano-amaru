"""Index tab: nút khởi động Web UI (HTML) quản lý amaru-index.

Toàn bộ chức năng quản lý index (init / sync / query / export) đã chuyển sang
HTML UI trong `web/` — chạy Flask server và mở trình duyệt.
"""

import os
import subprocess
import sys
import webbrowser

import customtkinter as ctk

WEB_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "web")
WEB_URL = "http://127.0.0.1:5055"


class IndexTab(ctk.CTkFrame):
    """Tab mở Web UI quản lý index native assets."""

    def __init__(self, master, app, **kwargs):
        super().__init__(master, **kwargs)
        self.app = app
        self.server_proc = None

        self.grid_columnconfigure(0, weight=1)
        self.grid_rowconfigure(0, weight=1)

        center = ctk.CTkFrame(self, fg_color="transparent")
        center.grid(row=0, column=0, sticky="nsew")

        ctk.CTkLabel(center, text="◈", font=ctk.CTkFont(size=42),
                     text_color="#00d4aa").pack(pady=(40, 6))
        ctk.CTkLabel(center, text="Amaru Index — Web UI",
                     font=ctk.CTkFont(size=22, weight="bold")).pack()
        ctk.CTkLabel(center,
                     text="Quản lý SQLite index native assets:\n"
                          "khởi tạo từ snapshot · đồng bộ live block · truy vấn theo address/stake · xuất JSON",
                     text_color="#8a8a8a", justify="center").pack(pady=(6, 22))

        self.open_btn = ctk.CTkButton(center, text="🌐  Mở Web UI trong trình duyệt",
                                      font=ctk.CTkFont(size=14, weight="bold"),
                                      height=44, width=320,
                                      fg_color="#0d9488", hover_color="#1a7f70",
                                      command=self.open_web_ui)
        self.open_btn.pack(pady=(0, 10))

        self.restart_btn = ctk.CTkButton(center, text="Khởi động lại server",
                                         height=34, width=320,
                                         fg_color="#333842", hover_color="#3d4350",
                                         command=self.restart_server)
        self.restart_btn.pack(pady=(0, 26))

        self.status_label = ctk.CTkLabel(center, text="", text_color="#8a8a8a",
                                         font=ctk.CTkFont(size=12))
        self.status_label.pack()

        ctk.CTkLabel(center,
                     text=f"Server: {WEB_URL}\n"
                          f"Data: {self.app.config.data_dir}\n"
                          f"Network: {self.app.config.network}",
                     text_color="#5c6578", justify="center",
                     font=ctk.CTkFont(size=11)).pack(pady=(26, 0))

    # ----- server control -------------------------------------------------
    def _server_running(self):
        return self.server_proc is not None and self.server_proc.poll() is None

    def open_web_ui(self):
        if not self._server_running():
            self._start_server()
            self.after(1200, self._open_browser)
        else:
            self._open_browser()

    def _open_browser(self):
        try:
            webbrowser.open(WEB_URL)
            self.status_label.configure(text=f"Đã mở {WEB_URL}", text_color="#98c379")
        except Exception as e:
            self.status_label.configure(
                text=f"Không mở được browser ({e}) — mở thủ công: {WEB_URL}",
                text_color="#e5c07b")

    def _start_server(self):
        env = dict(os.environ)
        env.setdefault("AMARU_INDEX_WEB_PORT", "5055")
        try:
            self.server_proc = subprocess.Popen(
                [sys.executable, os.path.join(WEB_DIR, "server.py")],
                cwd=WEB_DIR, env=env,
                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            self.app.log("INFO", f"Đã khởi động Web UI server ({WEB_URL})")
        except Exception as e:
            self.app.log("ERROR", f"Không khởi động được Web server: {e}")

    def restart_server(self):
        self.stop_server()
        self._start_server()
        self.after(1200, self._open_browser)

    def stop_server(self):
        if self._server_running():
            try:
                self.server_proc.terminate()
                self.server_proc.wait(timeout=5)
            except Exception:
                try:
                    self.server_proc.kill()
                except Exception:
                    pass
            self.status_label.configure(text="Server đã dừng", text_color="#8a8a8a")
