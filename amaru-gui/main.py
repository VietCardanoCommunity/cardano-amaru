"""Amaru Node Manager — GUI quản lý cài đặt, bootstrap và vận hành Amaru node (Cardano)."""

import os
import sys

import customtkinter as ctk

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from core import binary_manager
from core.config import Config
from ui.bootstrap_tab import BootstrapTab
from ui.index_tab import IndexTab
from ui.install_tab import InstallTab
from ui.logs_view import LogViewer
from ui.node_tab import NodeTab

ctk.set_appearance_mode("dark")
ctk.set_default_color_theme("blue")


class App(ctk.CTk):
    def __init__(self):
        super().__init__()
        self.config = Config()
        self.title("Amaru Node Manager")
        self.geometry(self.config.get("window_geometry", "1100x750"))
        self.minsize(900, 600)

        # ----- top bar: Web UI button + tabview -------------------------------
        topbar = ctk.CTkFrame(self, fg_color="transparent")
        topbar.pack(fill="x", padx=8, pady=(8, 0))
        self.web_ui_btn = ctk.CTkButton(
            topbar, text="🌐  Web UI (Index/Node)", width=170, height=32,
            fg_color="#0d9488", hover_color="#1a7f70",
            command=self.open_web_ui)
        self.web_ui_btn.pack(side="right")

        self.tabview = ctk.CTkTabview(self, anchor="nw")
        self.tabview.pack(fill="both", expand=True, padx=8, pady=8)

        self.tabview.add("Cai dat")
        self.tabview.add("Bootstrap")
        self.tabview.add("Index")
        self.tabview.add("Node")
        self.tabview.add("Logs")

        self.install_tab = InstallTab(self.tabview.tab("Cai dat"), app=self)
        self.install_tab.pack(fill="both", expand=True)

        self.bootstrap_tab = BootstrapTab(self.tabview.tab("Bootstrap"), app=self)
        self.bootstrap_tab.pack(fill="both", expand=True)

        self.index_tab = IndexTab(self.tabview.tab("Index"), app=self)
        self.index_tab.pack(fill="both", expand=True)

        self.node_tab = NodeTab(self.tabview.tab("Node"), app=self)
        self.node_tab.pack(fill="both", expand=True)

        self.logs_view = LogViewer(self.tabview.tab("Logs"))
        self.logs_view.pack(fill="both", expand=True, padx=8, pady=8)

        self.protocol("WM_DELETE_WINDOW", self._on_close)
        self.log("INFO", "Amaru Node Manager khoi dong")

    # ----- shared API used by tabs ------------------------------------------
    def binary_path(self):
        configured = self.config.binary_path
        if configured and os.path.isfile(configured):
            return configured
        found = binary_manager.find_amaru_exe(binary_manager.BIN_DIR)
        if found:
            self.config.set("binary_path", found)
        return found

    def log(self, level, message):
        """Log an application-level message into the shared viewer."""
        self.logs_view.append({
            "level": level,
            "timestamp": "",
            "target": "gui",
            "display": message,
            "raw": message,
        })

    def log_event(self, event):
        """Forward a parsed amaru output event into the shared viewer."""
        self.logs_view.append(event)

    def on_binary_state_changed(self, installed):
        # tabs check binary availability lazily at action time; nothing to disable here
        pass

    def on_network_changed(self):
        self.node_tab.on_network_changed()

    def open_web_ui(self):
        """Mở Web UI trong trình duyệt (Flask server tự khởi động nếu chưa chạy)."""
        import webbrowser
        webbrowser.open("http://127.0.0.1:5055")

    def _on_close(self):
        # dừng node nếu đang chạy
        for tab in (self.bootstrap_tab, self.node_tab):
            proc = getattr(tab, "proc", None)
            if proc and proc.running:
                proc.stop()
        # dừng Flask web server nếu đang chạy (qua index_tab)
        stop_server = getattr(self.index_tab, "stop_server", None)
        if stop_server:
            stop_server()
        self.config.set("window_geometry", self.geometry())
        self.destroy()


def main():
    app = App()
    app.mainloop()


if __name__ == "__main__":
    main()
