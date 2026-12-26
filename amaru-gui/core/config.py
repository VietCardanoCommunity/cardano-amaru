"""Persistent settings for the Amaru Node Manager GUI."""
import json
import os

APP_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SETTINGS_FILE = os.path.join(APP_DIR, "settings.json")
DEFAULT_BIN_DIR = os.path.join(APP_DIR, "bin")
DEFAULT_DATA_ROOT = os.path.join(os.path.dirname(APP_DIR), "data")

DEFAULTS = {
    "network": "preprod",
    "data_root": DEFAULT_DATA_ROOT,
    "binary_path": "",  # resolved path to amaru.exe once installed
    "window_geometry": "1100x750",
}

NETWORKS = ["preprod", "preview", "mainnet"]


class Config:
    def __init__(self):
        self._data = dict(DEFAULTS)
        self.load()

    def load(self):
        try:
            with open(SETTINGS_FILE, "r", encoding="utf-8") as f:
                self._data.update(json.load(f))
        except (OSError, json.JSONDecodeError):
            pass

    def save(self):
        try:
            with open(SETTINGS_FILE, "w", encoding="utf-8") as f:
                json.dump(self._data, f, indent=2)
        except OSError:
            pass

    def get(self, key, default=None):
        return self._data.get(key, default)

    def set(self, key, value):
        self._data[key] = value
        self.save()

    @property
    def network(self):
        return self._data.get("network", "preprod")

    @property
    def data_dir(self):
        """Directory holding chain/ledger dbs for the current network."""
        return os.path.join(self._data.get("data_root", DEFAULT_DATA_ROOT), self.network)

    @property
    def binary_path(self):
        return self._data.get("binary_path") or ""
