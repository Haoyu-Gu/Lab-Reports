import numpy as np
import sounddevice as sd
import ttkbootstrap as ttk
import tkinter as tk  # for protocol handling
from ttkbootstrap.constants import *
import colorsys

# Audio configuration
SAMPLE_RATE = 44100
BLOCK_SIZE = 1024

# Frequency mapping constants
FREQ_MIN = 15.0
FREQ_MAX = 25000.0
FREQ_RANGE = FREQ_MAX - FREQ_MIN

class HearingTestApp(ttk.Window):
    def __init__(self):
        super().__init__(themename="cosmo")
        self.title("听力测试信号发生器 – 实时 v4.1")
        self.geometry("520x520")
        self.resizable(False, False)

        # Canvas for animation
        self.canvas_size = 200
        self.canvas = tk.Canvas(self, width=self.canvas_size, height=self.canvas_size, bg="white", highlightthickness=0)
        self.canvas.pack(pady=10)

        # Animation parameters
        self.anim_time = 0.0
        self.anim_interval = 7  # ms (~30 FPS)
        self.anim_base_radius = 50
        self.anim_amp = 40
        self.anim_freq_cr = (1000.0 ** (1/4)) / 15

        # Audio state
        self.phase = 0.0
        self.stream = None

        # Slider variables
        initial_slider = ((1000.0 - FREQ_MIN) / FREQ_RANGE) ** 0.5
        self.freq_pos = ttk.DoubleVar(value=initial_slider)
        self.vol_var = ttk.DoubleVar(value=20.0)
        self.current_freq = FREQ_MIN + initial_slider**2 * FREQ_RANGE
        self.current_vol = self.vol_var.get() / 100.0

        # Frequency slider
        ttk.Label(self, text="频率 (Hz)", font=("Helvetica", 12, "bold")).pack(pady=(10, 2))
        self.freq_scale = ttk.Scale(
            self,
            from_=0.0,
            to=1.0,
            orient="horizontal",
            variable=self.freq_pos,
            length=460,
            bootstyle="info",
            command=self._update_labels
        )
        self.freq_scale.pack()
        self.freq_label = ttk.Label(self, text=f"{self.current_freq:.0f} Hz")
        self.freq_label.pack()

        # Volume slider
        ttk.Label(self, text="音量 (%)", font=("Helvetica", 12, "bold")).pack(pady=(20, 2))
        self.vol_scale = ttk.Scale(
            self,
            from_=0,
            to=100,
            orient="horizontal",
            variable=self.vol_var,
            length=460,
            bootstyle="success",
            command=self._update_labels
        )
        self.vol_scale.pack()
        self.vol_label = ttk.Label(self, text=f"{self.vol_var.get():.0f} %")
        self.vol_label.pack()

        # Play/Stop button
        self.play_btn = ttk.Button(
            self,
            text="开始播放",
            bootstyle="primary",
            width=20,
            command=self._toggle_stream
        )
        self.play_btn.pack(pady=25)

        # Shortcuts and exit handling
        self.bind("<space>", lambda e: self._toggle_stream())
        self.protocol("WM_DELETE_WINDOW", self._on_close)

        # Start animation loop
        self.after(self.anim_interval, self._animate)

    def _update_labels(self, *_):
        pos = self.freq_pos.get()
        freq = FREQ_MIN + pos**2 * FREQ_RANGE
        vol = self.vol_var.get()
        self.current_freq = freq
        self.current_vol = vol / 100.0
        self.anim_freq_cr = freq ** (1/4) / 15
        self.freq_label.configure(text=f"{freq:.0f} Hz")
        self.vol_label.configure(text=f"{vol:.0f} %")

    def _toggle_stream(self):
        if self.stream and self.stream.active:
            self.stream.abort()
            self.stream.close()
            self.stream = None
            self.play_btn.configure(text="开始播放")
        else:
            self.phase = 0.0
            self.stream = sd.OutputStream(
                samplerate=SAMPLE_RATE,
                blocksize=BLOCK_SIZE,
                channels=1,
                callback=self._audio_callback
            )
            self.stream.start()
            self.play_btn.configure(text="停止播放")

    def _audio_callback(self, outdata, frames, time, status):
        if status:
            print(f"Stream status: {status}")
        freq = self.current_freq
        vol = self.current_vol
        step = 2 * np.pi * freq / SAMPLE_RATE
        phases = self.phase + step * np.arange(frames)
        data = np.sin(phases) * vol
        outdata[:] = data.reshape(-1, 1)
        self.phase = (phases[-1] + step) % (2 * np.pi)

    def _animate(self):
        self.anim_time += self.anim_interval / 1000.0
        # Radius modulation
        r = self.anim_base_radius + self.anim_amp * np.sin(2 * np.pi * self.anim_freq_cr * self.anim_time)
        # Color rainbow
        hue = (self.anim_time * 0.2) % 1.0
        rgb = colorsys.hsv_to_rgb(hue, 1.0, 1.0)
        hex_color = "#%02x%02x%02x" % tuple(int(c*255) for c in rgb)
        # Draw circle
        self.canvas.delete("all")
        cx = cy = self.canvas_size / 2
        self.canvas.create_oval(cx-r, cy-r, cx+r, cy+r, fill=hex_color, outline="")
        # Schedule next
        self.after(self.anim_interval, self._animate)

    def _on_close(self):
        if self.stream:
            self.stream.abort()
            self.stream.close()
        self.destroy()

if __name__ == "__main__":
    HearingTestApp().mainloop()