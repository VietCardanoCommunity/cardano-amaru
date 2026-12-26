"""Shared log viewer widget: colored lines, level filter, auto-scroll, export."""
import tkinter as tk
from datetime import datetime

import customtkinter as ctk

LEVELS = ["DEBUG", "INFO", "WARN", "ERROR"]
LEVEL_ORDER = {name: i for i, name in enumerate(LEVELS)}
LEVEL_COLORS = {
    "DEBUG": "#8a8a8a",
    "INFO": "#d4d4d4",
    "WARN": "#e5c07b",
    "ERROR": "#e06c75",
}


class LogViewer(ctk.CTkFrame):
    def __init__(self, master, **kwargs):
        super().__init__(master, **kwargs)
        self.entries = []  # list of (level, formatted_line)

        bar = ctk.CTkFrame(self, fg_color="transparent")
        bar.pack(fill="x", padx=4, pady=(4, 0))

        ctk.CTkLabel(bar, text="Muc log:").pack(side="left", padx=(4, 4))
        self.level_var = ctk.StringVar(value="INFO")
        self.level_menu = ctk.CTkOptionMenu(
            bar, values=LEVELS, variable=self.level_var, width=90,
            command=lambda _v: self._rerender(),
        )
        self.level_menu.pack(side="left")

        self.autoscroll_var = ctk.BooleanVar(value=True)
        ctk.CTkCheckBox(bar, text="Tu dong cuon", variable=self.autoscroll_var).pack(side="left", padx=10)

        ctk.CTkButton(bar, text="Xoa", width=70, command=self.clear).pack(side="right", padx=4)
        ctk.CTkButton(bar, text="Xuat file", width=90, command=self.export).pack(side="right", padx=4)

        self.text = tk.Text(
            self, wrap="none", state="disabled", height=12,
            bg="#1e1e1e", fg="#d4d4d4", insertbackground="#d4d4d4",
            font=("Consolas", 10), relief="flat",
        )
        self.text.pack(fill="both", expand=True, padx=4, pady=4)
        for level, color in LEVEL_COLORS.items():
            self.text.tag_configure(level, foreground=color)

    def append(self, event):
        """Append a parsed event dict from log_parser."""
        level = event.get("level", "INFO")
        ts = (event.get("timestamp") or "")[:19].replace("T", " ")
        display = event.get("display") or event.get("raw", "")
        target = event.get("target", "")
        line = f"{ts} {level:<5} {target + ': ' if target else ''}{display}"
        self.entries.append((level, line))
        if len(self.entries) > 5000:
            self.entries = self.entries[-2500:]
            self._rerender()
            return
        if self._visible(level):
            self._insert(level, line)

    def _visible(self, level):
        return LEVEL_ORDER.get(level, 1) >= LEVEL_ORDER[self.level_var.get()]

    def _insert(self, level, line):
        self.text.configure(state="normal")
        self.text.insert("end", line + "\n", level if level in LEVEL_COLORS else "INFO")
        self.text.configure(state="disabled")
        if self.autoscroll_var.get():
            self.text.see("end")

    def _rerender(self):
        self.text.configure(state="normal")
        self.text.delete("1.0", "end")
        self.text.configure(state="disabled")
        for level, line in self.entries:
            if self._visible(level):
                self._insert(level, line)

    def clear(self):
        self.entries.clear()
        self.text.configure(state="normal")
        self.text.delete("1.0", "end")
        self.text.configure(state="disabled")

    def export(self):
        stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        path = f"amaru-logs-{stamp}.txt"
        with open(path, "w", encoding="utf-8") as f:
            for _level, line in self.entries:
                f.write(line + "\n")
        self.append({"level": "INFO", "timestamp": "", "display": f"Da xuat logs ra {path}", "raw": ""})
