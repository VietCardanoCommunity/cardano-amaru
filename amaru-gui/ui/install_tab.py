"""Install tab: download/update the amaru.exe binary from GitHub releases."""
import os
import threading

import customtkinter as ctk

from core import binary_manager
from core.log_parser import format_bytes


class InstallTab(ctk.CTkFrame):
    def __init__(self, master, app, **kwargs):
        super().__init__(master, **kwargs)
        self.app = app
        self.downloader = None

        box = ctk.CTkFrame(self)
        box.pack(fill="x", padx=16, pady=16)

        ctk.CTkLabel(box, text="Amaru binary", font=ctk.CTkFont(size=18, weight="bold")).pack(anchor="w", padx=12, pady=(12, 4))

        self.status_label = ctk.CTkLabel(box, text="Dang kiem tra...", anchor="w", justify="left")
        self.status_label.pack(anchor="w", padx=12, pady=4)

        self.latest_label = ctk.CTkLabel(box, text="", anchor="w", justify="left", text_color="#9cdcfe")
        self.latest_label.pack(anchor="w", padx=12, pady=4)

        row = ctk.CTkFrame(box, fg_color="transparent")
        row.pack(anchor="w", padx=12, pady=8)
        self.install_btn = ctk.CTkButton(row, text="Tai va cai dat", command=self.start_install)
        self.install_btn.pack(side="left", padx=(0, 8))
        self.cancel_btn = ctk.CTkButton(row, text="Huy", fg_color="#6e6e6e", command=self.cancel, state="disabled")
        self.cancel_btn.pack(side="left")
        ctk.CTkButton(row, text="Kiem tra phien ban moi", fg_color="#3b5e7e",
                      command=self.check_latest_async).pack(side="left", padx=8)

        self.progress = ctk.CTkProgressBar(box, width=600)
        self.progress.set(0)
        self.progress.pack(anchor="w", padx=12, pady=(4, 2))
        self.progress_label = ctk.CTkLabel(box, text="", anchor="w", text_color="#8a8a8a")
        self.progress_label.pack(anchor="w", padx=12, pady=(0, 12))

        self._latest = None
        self.refresh_status()
        self.check_latest_async()

    # ----- status ---------------------------------------------------------
    def exe_path(self):
        configured = self.app.config.binary_path
        if configured and os.path.isfile(configured):
            return configured
        found = binary_manager.find_amaru_exe(binary_manager.BIN_DIR)
        return found

    def refresh_status(self):
        exe = self.exe_path()
        if exe:
            version = binary_manager.get_binary_version(exe) or "khong ro phien ban"
            self.status_label.configure(text=f"Da cai dat: {version}\n{exe}")
            self.app.config.set("binary_path", exe)
        else:
            self.status_label.configure(text="Chua cai dat amaru.exe — bam 'Tai va cai dat' de tai tu GitHub releases.")
        self.app.on_binary_state_changed(bool(exe))

    def check_latest_async(self):
        self.latest_label.configure(text="Dang kiem tra release moi nhat...")
        def work():
            try:
                latest = binary_manager.get_latest_release()
                self.after(0, self._show_latest, latest, None)
            except Exception as e:  # noqa: BLE001
                self.after(0, self._show_latest, None, str(e))
        threading.Thread(target=work, daemon=True).start()

    def _show_latest(self, latest, error):
        if error:
            self.latest_label.configure(text=f"Khong kiem tra duoc release: {error}")
            return
        self._latest = latest
        self.latest_label.configure(
            text=f"Release moi nhat: {latest['tag']} ({format_bytes(latest['asset_size'])})"
        )

    # ----- download/install -----------------------------------------------
    def start_install(self):
        if self.downloader:
            return
        if not self._latest:
            self.latest_label.configure(text="Chua co thong tin release — bam 'Kiem tra phien ban moi' truoc.")
            return

        bin_dir = binary_manager.BIN_DIR
        dest_zip = os.path.join(bin_dir, self._latest["asset_name"])
        os.makedirs(bin_dir, exist_ok=True)
        self.downloader = binary_manager.Downloader(self._latest["asset_url"], dest_zip, bin_dir)
        self.install_btn.configure(state="disabled")
        self.cancel_btn.configure(state="normal")
        self.progress.set(0)
        self.progress_label.configure(text="Dang tai...")
        self.app.log("INFO", f"Bat dau tai {self._latest['asset_name']} tu GitHub releases")
        self.downloader.start(
            on_progress=lambda d, t: self.after(0, self._on_progress, d, t),
            on_done=lambda exe, err: self.after(0, self._on_done, exe, err),
        )

    def cancel(self):
        if self.downloader:
            self.downloader.cancel()

    def _on_progress(self, downloaded, total):
        if total:
            self.progress.set(downloaded / total)
            pct = downloaded * 100.0 / total
            self.progress_label.configure(
                text=f"{format_bytes(downloaded)} / {format_bytes(total)} ({pct:.1f}%)"
            )
        else:
            self.progress_label.configure(text=f"Da tai {format_bytes(downloaded)}")

    def _on_done(self, exe, error):
        self.downloader = None
        self.install_btn.configure(state="normal")
        self.cancel_btn.configure(state="disabled")
        if error and error != "cancelled":
            self.progress_label.configure(text=f"Loi: {error}")
            self.app.log("ERROR", f"Tai amaru that bai: {error}")
            return
        if error == "cancelled":
            self.progress_label.configure(text="Da huy.")
            self.app.log("WARN", "Da huy tai amaru")
            return
        self.progress.set(1)
        version = binary_manager.get_binary_version(exe) or "?"
        self.progress_label.configure(text=f"Cai dat xong: {version}")
        self.app.log("INFO", f"Cai dat xong amaru: {exe} ({version})")
        self.refresh_status()
