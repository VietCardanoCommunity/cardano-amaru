"""Minimal sparkline/mini-chart widgets drawn on a tkinter canvas."""
import tkinter as tk


class Sparkline(tk.Canvas):
    """Simple line sparkline for a series of numeric values."""

    def __init__(self, master, width=220, height=48, color="#61afef", max_points=120, **kwargs):
        super().__init__(master, width=width, height=height, bg="#1e1e1e",
                         highlightthickness=1, highlightbackground="#3a3a3a", **kwargs)
        self.color = color
        self.max_points = max_points
        self.values = []
        self.width_px = width
        self.height_px = height

    def push(self, value):
        try:
            v = float(value)
        except (TypeError, ValueError):
            return
        self.values.append(v)
        if len(self.values) > self.max_points:
            self.values = self.values[-self.max_points:]
        self.redraw()

    def set_values(self, values):
        self.values = list(values)[-self.max_points:]
        self.redraw()

    def redraw(self):
        self.delete("all")
        vals = self.values
        if len(vals) < 2:
            return
        lo = min(vals)
        hi = max(vals)
        span = (hi - lo) or 1.0
        pad = 3
        w = self.width_px - 2 * pad
        h = self.height_px - 2 * pad
        points = []
        for i, v in enumerate(vals):
            x = pad + w * i / (self.max_points - 1)
            y = pad + h - h * (v - lo) / span
            points.extend((x, y))
        self.create_line(*points, fill=self.color, width=1.5, smooth=True)
        self.create_text(4, 4, anchor="nw", text=f"{hi:g}", fill="#8a8a8a", font=("Consolas", 7))
        self.create_text(4, self.height_px - 4, anchor="sw", text=f"{lo:g}", fill="#8a8a8a", font=("Consolas", 7))


class LatencyBars(tk.Canvas):
    """Three horizontal bars: share of blocks within <=1s / <=3s / <=5s of slot start."""

    def __init__(self, master, width=220, height=64, **kwargs):
        super().__init__(master, width=width, height=height, bg="#1e1e1e",
                         highlightthickness=1, highlightbackground="#3a3a3a", **kwargs)
        self.width_px = width
        self.height_px = height
        self.shares = (None, None, None)

    def set_shares(self, le1, le3, le5):
        self.shares = (le1, le3, le5)
        self.redraw()

    def redraw(self):
        self.delete("all")
        labels = ("<=1s", "<=3s", "<=5s")
        colors = ("#98c379", "#e5c07b", "#e06c75")
        bar_h = 12
        for i, share in enumerate(self.shares):
            y = 6 + i * (bar_h + 7)
            self.create_text(4, y, anchor="nw", text=labels[i], fill="#d4d4d4", font=("Consolas", 8))
            x0 = 40
            max_w = self.width_px - x0 - 44
            if share is not None:
                self.create_rectangle(x0, y, x0 + max_w * share, y + bar_h, fill=colors[i], width=0)
                self.create_text(self.width_px - 4, y, anchor="ne", text=f"{share * 100:.0f}%",
                                 fill="#d4d4d4", font=("Consolas", 8))
            else:
                self.create_text(self.width_px - 4, y, anchor="ne", text="-", fill="#8a8a8a", font=("Consolas", 8))
