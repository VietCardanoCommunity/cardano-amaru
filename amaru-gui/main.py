"""Amaru Node Manager — GUI quản lý cài đặt, bootstrap và vận hành Amaru node (Cardano)."""
import os
import sys

import customtkinter as ctk

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from core import binary_manager
from core.config import Config
from ui.bootstrap_tab import BootstrapTab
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

        self.tabview = ctk.CTkTabview(self, anchor="nw")
        self.tabview.pack(fill="both", expand=True, padx=8, pady=8)

        self.tabview.add("Cai dat")
        self.tabview.add("Bootstrap")
        self.tabview.add("Node")
        self.tabview.add("Logs")

        self.install_tab = InstallTab(self.tabview.tab("Cai dat"), app=self)
        self.install_tab.pack(fill="both", expand=True)

        self.bootstrap_tab = BootstrapTab(self.tabview.tab("Bootstrap"), app=self)
        self.bootstrap_tab.pack(fill="both", expand=True)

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

    def _on_close(self):
        for tab in (self.bootstrap_tab, self.node_tab):
            proc = getattr(tab, "proc", None)
            if proc and proc.running:
                proc.stop()
        self.config.set("window_geometry", self.geometry())
        self.destroy()


def main():
    app = App()
    app.mainloop()


if __name__ == "__main__":
    main()
