"""Download, install and version-check the Amaru Windows binary from GitHub releases."""
import json
import os
import shutil
import subprocess
import threading
import urllib.request
import zipfile

GITHUB_API = "https://api.github.com/repos/pragma-org/amaru/releases/latest"
ASSET_SUFFIX = "windows-x86_64.zip"
USER_AGENT = "amaru-node-manager-gui"

BIN_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "bin")


def _http_get(url, timeout=30):
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    return urllib.request.urlopen(req, timeout=timeout)


def get_latest_release():
    """Return dict with tag_name, asset_url, asset_size or raise."""
    with _http_get(GITHUB_API, timeout=20) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    tag = data.get("tag_name", "")
    for asset in data.get("assets", []):
        name = asset.get("name", "")
        if name.endswith(ASSET_SUFFIX):
            return {
                "tag": tag,
                "version": tag.lstrip("v"),
                "asset_name": name,
                "asset_url": asset["browser_download_url"],
                "asset_size": asset.get("size", 0),
            }
    raise RuntimeError(f"Khong tim thay asset {ASSET_SUFFIX} trong release {tag}")


def find_amaru_exe(bin_dir):
    """Locate amaru.exe anywhere under bin_dir (nested release folder)."""
    if not os.path.isdir(bin_dir):
        return None
    for root, _dirs, files in os.walk(bin_dir):
        if "amaru.exe" in files:
            return os.path.join(root, "amaru.exe")
    return None


def get_binary_version(exe_path):
    """Run `amaru.exe --version`, return version string or None."""
    try:
        out = subprocess.run(
            [exe_path, "--version"],
            capture_output=True, text=True, timeout=15,
            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
        )
        line = (out.stdout or out.stderr).strip().splitlines()[0]
        return line.strip()
    except Exception:
        return None


class Downloader:
    """Background zip download + extract with progress callbacks."""

    def __init__(self, url, dest_zip, bin_dir):
        self.url = url
        self.dest_zip = dest_zip
        self.bin_dir = bin_dir
        self.cancelled = threading.Event()
        self.thread = None

    def start(self, on_progress, on_done):
        """on_progress(downloaded_bytes, total_bytes); on_done(exe_path or None, error or None)."""
        def work():
            try:
                self._download(on_progress)
                if self.cancelled.is_set():
                    on_done(None, "cancelled")
                    return
                exe = self._extract()
                on_done(exe, None)
            except Exception as e:  # noqa: BLE001 - surface any failure to the UI
                on_done(None, str(e))

        self.thread = threading.Thread(target=work, daemon=True)
        self.thread.start()

    def cancel(self):
        self.cancelled.set()

    def _download(self, on_progress):
        req = urllib.request.Request(self.url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=60) as resp:
            total = int(resp.headers.get("Content-Length") or 0)
            downloaded = 0
            with open(self.dest_zip, "wb") as f:
                while True:
                    if self.cancelled.is_set():
                        raise RuntimeError("cancelled")
                    chunk = resp.read(256 * 1024)
                    if not chunk:
                        break
                    f.write(chunk)
                    downloaded += len(chunk)
                    on_progress(downloaded, total)

    def _extract(self):
        os.makedirs(self.bin_dir, exist_ok=True)
        # wipe previous extracted release folders to avoid stale duplicates
        for name in os.listdir(self.bin_dir):
            path = os.path.join(self.bin_dir, name)
            if os.path.isdir(path):
                shutil.rmtree(path, ignore_errors=True)
        with zipfile.ZipFile(self.dest_zip) as z:
            z.extractall(self.bin_dir)
        exe = find_amaru_exe(self.bin_dir)
        if not exe:
            raise RuntimeError("amaru.exe khong co trong file zip")
        return exe
