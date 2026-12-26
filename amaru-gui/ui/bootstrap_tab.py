"""Bootstrap tab: download Mithril-derived ledger snapshots and import into local dbs."""
import os

import customtkinter as ctk

from core import log_parser
from core.config import NETWORKS
from core.log_parser import format_bytes
from core.process_manager import AmaruProcess


class BootstrapTab(ctk.CTkFrame):
    def __init__(self, master, app, **kwargs):
        super().__init__(master, **kwargs)
        self.app = app
        self.proc = None
        self.total_bytes = 0
        self.snapshot_count = 0

        box = ctk.CTkFrame(self)
        box.pack(fill="x", padx=16, pady=16)

        ctk.CTkLabel(box, text="Bootstrap ledger snapshot", font=ctk.CTkFont(size=18, weight="bold")).pack(
            anchor="w", padx=12, pady=(12, 4))

        self.banner = ctk.CTkLabel(box, text="", font=ctk.CTkFont(size=13, weight="bold"),
                                   anchor="w", justify="left")
        self.banner.pack(anchor="w", padx=12, pady=(0, 4))

        row = ctk.CTkFrame(box, fg_color="transparent")
        row.pack(anchor="w", padx=12, pady=6)
        ctk.CTkLabel(row, text="Network:").pack(side="left")
        self.network_var = ctk.StringVar(value=app.config.network)
        self.network_menu = ctk.CTkOptionMenu(row, values=NETWORKS, variable=self.network_var,
                                              command=self._on_network_change)
        self.network_menu.pack(side="left", padx=8)
        ctk.CTkButton(row, text="Bootstrap", command=self.start_bootstrap).pack(side="left", padx=8)
        self.stop_btn = ctk.CTkButton(row, text="Dung", fg_color="#6e6e6e", command=self.stop, state="disabled")
        self.stop_btn.pack(side="left")
        self.wipe_btn = ctk.CTkButton(row, text="Xoa DB & bootstrap lai", fg_color="#8b3a3a",
                                      command=self.wipe_and_restart, state="disabled")
        self.wipe_btn.pack(side="left", padx=8)

        self.data_label = ctk.CTkLabel(box, text="", anchor="w", text_color="#8a8a8a")
        self.data_label.pack(anchor="w", padx=12)

        self.progress = ctk.CTkProgressBar(box, width=600)
        self.progress.set(0)
        self.progress.pack(anchor="w", padx=12, pady=(8, 2))
        self.progress_label = ctk.CTkLabel(box, text="Chua bootstrap", anchor="w")
        self.progress_label.pack(anchor="w", padx=12)

        self.stage_label = ctk.CTkLabel(box, text="", anchor="w", text_color="#9cdcfe")
        self.stage_label.pack(anchor="w", padx=12, pady=(2, 12))

        self._update_data_label()
        self._check_db_state()

    def _on_network_change(self, value):
        self.app.config.set("network", value)
        self._update_data_label()
        self._check_db_state()
        self.app.on_network_changed()

    def _update_data_label(self):
        self.data_label.configure(text=f"Thu muc du lieu: {self.app.config.data_dir}")

    def _check_db_state(self):
        """Enable wipe button when db directories already exist."""
        data_dir = self.app.config.data_dir
        network = self.app.config.network
        chain = os.path.join(data_dir, f"chain.{network}.db")
        ledger = os.path.join(data_dir, f"ledger.{network}.db")
        exists = os.path.isdir(chain) or os.path.isdir(ledger)
        state = "normal" if exists else "disabled"
        self.wipe_btn.configure(state=state)
        if exists and not self.proc:
            self.progress_label.configure(text="DB da ton tai — bootstrap se loi. Co the xoa va bootstrap lai.")

    # ----- control ---------------------------------------------------------
    def start_bootstrap(self):
        exe = self.app.binary_path()
        if not exe:
            self.app.log("ERROR", "Chua cai dat amaru.exe — vao tab Cai dat truoc")
            return
        if self.proc and self.proc.running:
            return
        os.makedirs(self.app.config.data_dir, exist_ok=True)
        network = self.app.config.network
        self.total_bytes = 0
        self.snapshot_count = 0
        self.progress.set(0)
        self.stage_label.configure(text="")
        self.progress_label.configure(text="Dang khoi dong bootstrap...")
        self.banner.configure(text="DANG BOOTSTRAP — khong chay node duoc cho den khi xong",
                              text_color="#e5c07b")
        self.proc = AmaruProcess(
            exe, ["node", "bootstrap", "--network", network], cwd=self.app.config.data_dir,
            extra_env={"AMARU_TRACE": "error,amaru=info,amaru_pure_stage=warn"},
        ).start()
        self.stop_btn.configure(state="normal")
        self.network_menu.configure(state="disabled")
        self.app.log("INFO", f"Bootstrap network {network} trong {self.app.config.data_dir}")
        self.after(100, self._poll)

    def stop(self):
        if self.proc and self.proc.running:
            self.app.log("WARN", "Dang dung bootstrap...")
            self.proc.stop()

    def wipe_and_restart(self):
        exe = self.app.binary_path()
        network = self.app.config.network
        if not exe:
            return
        self.app.log("WARN", f"Xoa chain/ledger db cua {network} (amaru node rm --wipe-all-dbs)")
        wipe = AmaruProcess(exe, ["node", "rm", "--wipe-all-dbs", "--network", network],
                            cwd=self.app.config.data_dir).start()
        self.proc = wipe  # polled; on exit we restart bootstrap
        self._wipe_then_restart = True
        self.stop_btn.configure(state="disabled")
        self.after(100, self._poll)

    _wipe_then_restart = False

    # ----- event loop ------------------------------------------------------
    def _poll(self):
        proc = self.proc
        if not proc:
            return
        restarted = False
        while True:
            try:
                event = proc.events.get_nowait()
            except Exception:
                break
            if event.get("kind") == "process_exit":
                self._on_exit(event.get("returncode"))
                restarted = self.proc is not None and self.proc is not proc
                break
            self._handle(event)
        if (self.proc and self.proc.running) or restarted:
            self.after(150, self._poll)

    def _handle(self, event):
        kind = event["kind"]
        self.app.log_event(event)
        f = event["fields"]

        if kind == log_parser.BOOTSTRAP_SNAPSHOTS_SELECTED:
            self.snapshot_count = f.get("snapshot_count", 0)
            self.total_bytes = f.get("total_bytes", 0) or 0
            self.progress_label.configure(
                text=f"{self.snapshot_count} snapshots, tong {format_bytes(self.total_bytes)} — dang tai..."
            )
        elif kind == log_parser.BOOTSTRAP_DOWNLOAD:
            downloaded = f.get("downloaded_bytes", 0)
            done = f.get("completed_snapshots", 0)
            if self.total_bytes:
                self.progress.set(min(downloaded / self.total_bytes, 1.0))
                pct = downloaded * 100.0 / self.total_bytes
                self.progress_label.configure(
                    text=f"{format_bytes(downloaded)} / {format_bytes(self.total_bytes)} ({pct:.1f}%) — "
                         f"{done}/{self.snapshot_count} snapshots"
                )
            else:
                self.progress_label.configure(text=f"Da tai {format_bytes(downloaded)}")
        elif kind == log_parser.BOOTSTRAP_STAGE:
            stage = str(f.get("stage", ""))
            self.stage_label.configure(text=f"Stage: {stage}")
            if "importing" in stage:
                self.banner.configure(
                    text="DANG IMPORT vao database — buoc nay mat vai phut, node CHUA chay duoc",
                    text_color="#e5c07b")
        elif kind == log_parser.BOOTSTRAP_PHASE_COMPLETED:
            phase = f.get("phase", "")
            self.stage_label.configure(text=f"Hoan thanh phase: {phase}")
            if "download" in str(phase):
                self.progress.set(1.0)
        elif kind == log_parser.BOOTSTRAP_COMPLETE:
            self.banner.configure(text="BOOTSTRAP HOAN TAT — co the chay node o tab Node",
                                  text_color="#98c379")
            self.progress.set(1.0)
            self.stage_label.configure(
                text=f"BOOTSTRAP XONG — epoch {f.get('epoch', '?')}, point {f.get('point', '?')}"
            )
            self.progress_label.configure(text="Bootstrap hoan tat. San sang chay node (tab Node).")
        elif kind == log_parser.BOOTSTRAP_ERROR_DB_EXISTS:
            self.progress_label.configure(
                text="DB da ton tai — bam 'Xoa DB & bootstrap lai' neu muon lam lai tu dau."
            )
            self.wipe_btn.configure(state="normal")

    def _on_exit(self, returncode):
        wiping = self._wipe_then_restart
        self._wipe_then_restart = False
        self.proc = None
        self.stop_btn.configure(state="disabled")
        self.network_menu.configure(state="normal")
        self._check_db_state()
        if wiping and returncode == 0:
            self.app.log("INFO", "Xoa DB xong, bat dau bootstrap lai")
            self.start_bootstrap()
        elif returncode == 0:
            self.app.log("INFO", "Tien trinh ket thuc thanh cong")
        else:
            self.banner.configure(text="Bootstrap bi gian doan — bam 'Xoa DB & bootstrap lai' de lam lai "
                                       "(snapshots da tai san, khong can tai lai)",
                                  text_color="#e06c75")
            self.app.log("WARN", f"Tien trinh ket thuc voi ma {returncode}")
