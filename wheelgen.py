import math
import tkinter as tk
from tkinter import colorchooser, filedialog, messagebox, ttk
from PIL import Image, ImageDraw, ImageFont, ImageTk


DEFAULT_SLICES = [
    ("SABOTAGE\nHEAL", "#FF00AA"),
    ("TIME\nDILATION", "#00F5D4"),
    ("BULLET HELL\nEXTREME", "#FF0055"),
    ("BUTTON\nSHUFFLE", "#FF7700"),
    ("CRITICAL\nSTRIKE", "#FFCC00"),
    ("SOUL\nINVERSION", "#8800FF"),
    ("PANIC\nHEAL", "#33CC33"),
    ("MAGNETIC\nSOUL", "#00BBFF"),
]


def load_font(font_name: str, size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    """Load Impact (or requested font) at the given pixel size with sensible fallbacks."""
    candidates = [
        font_name,
        f"{font_name}.ttf",
        "Impact.ttf",
        "impact.ttf",
        "/usr/share/fonts/truetype/msttcorefonts/Impact.ttf",
        "/Library/Fonts/Impact.ttf",
        "C:\\Windows\\Fonts\\impact.ttf",
        "DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ]
    for path in candidates:
        if not path:
            continue
        try:
            return ImageFont.truetype(path, size=max(6, size))
        except OSError:
            continue
    return ImageFont.load_default()


def render_wheel(
    slices: list[tuple[str, str]],
    output_size: int = 480,
    pixel_scale: int = 3,
    font_name: str = "Impact",
    font_size_base: int = 20,
    border_width: int = 2,
    text_outline: int = 2,
    start_angle_deg: float = -90.0,
    radial_text: bool = True,
    text_radius_ratio: float = 0.57,
    bg_color: str = "#FFFFFF",
) -> Image.Image:
    """
    Render the wheel/slices/borders pixelated (via low-res grid + NEAREST),
    then composite full-resolution, smoothly rotated text on top.
    """
    if not slices:
        img = Image.new("RGBA", (output_size, output_size), bg_color)
        return img.convert("RGB")

    pixel_scale = max(1, int(pixel_scale))
    grid_size = max(32, output_size // pixel_scale)

    # 1. Pixelated wheel layer (wedges, spokes, circle)
    w_grid = Image.new("RGBA", (grid_size, grid_size), bg_color)
    gdraw = ImageDraw.Draw(w_grid)

    gcx = gcy = grid_size / 2.0
    grad = min(grid_size, grid_size) * 0.485
    gbbox = [gcx - grad, gcy - grad, gcx + grad, gcy + grad]

    n = len(slices)
    sweep_deg = 360.0 / n
    gline = max(1, round(border_width / max(1, pixel_scale * 0.5)))

    for i, (_, color) in enumerate(slices):
        a0 = start_angle_deg + i * sweep_deg
        a1 = a0 + sweep_deg
        gdraw.pieslice(gbbox, start=a0, end=a1, fill=color, outline="#000000", width=gline)

    for i in range(n):
        ang = math.radians(start_angle_deg + i * sweep_deg)
        x2 = gcx + grad * math.cos(ang)
        y2 = gcy + grad * math.sin(ang)
        gdraw.line([(gcx, gcy), (x2, y2)], fill="#000000", width=gline)

    gdraw.ellipse(gbbox, outline="#000000", width=gline)

    # Upscale pixelated wheel to full output_size with NEAREST
    canvas = w_grid.resize((output_size, output_size), resample=Image.Resampling.NEAREST)

    # 2. Full-resolution, clean text layer
    cx = cy = output_size / 2.0
    radius = min(output_size, output_size) * 0.485
    outline_px = max(0, int(text_outline))
    probe_draw = ImageDraw.Draw(Image.new("RGBA", (16, 16), (0, 0, 0, 0)))

    for i, (label, _) in enumerate(slices):
        text = label.strip()
        if not text:
            continue

        mid_deg = start_angle_deg + (i + 0.5) * sweep_deg
        mid_rad = math.radians(mid_deg)

        dist = radius * text_radius_ratio
        tx = cx + dist * math.cos(mid_rad)
        ty = cy + dist * math.sin(mid_rad)

        lines = text.splitlines() or [text]
        gap = max(2, int(round(font_size_base * 0.12)))

        # Fit horizontally across the arc width of the slice at `dist`
        half_chord = max(16.0, dist * math.sin(math.radians(min(sweep_deg * 0.44, 45.0))))
        max_allowed_w = half_chord * 1.85

        cur_size = max(8, int(font_size_base))
        while cur_size > 8:
            font = load_font(font_name, cur_size)
            widest = 0
            for ln in lines:
                lbox = probe_draw.textbbox((0, 0), ln, font=font)
                widest = max(widest, lbox[2] - lbox[0])
            if widest <= max_allowed_w:
                break
            cur_size -= 1

        font = load_font(font_name, cur_size)

        line_widths = []
        line_heights = []
        for ln in lines:
            lbox = probe_draw.textbbox((0, 0), ln, font=font)
            line_widths.append(lbox[2] - lbox[0])
            line_heights.append(max(1, lbox[3] - lbox[1]))

        total_h = sum(line_heights) + gap * (len(lines) - 1)
        max_w = max(line_widths) if line_widths else 1

        pad = max(24, cur_size) + outline_px * 2
        sprite_w = max(24, int(max_w + pad * 2))
        sprite_h = max(24, int(total_h + pad * 2))
        sprite = Image.new("RGBA", (sprite_w, sprite_h), (0, 0, 0, 0))
        sdraw = ImageDraw.Draw(sprite)

        cur_y = (sprite_h - total_h) / 2.0
        for idx, ln in enumerate(lines):
            lw = line_widths[idx]
            lh = line_heights[idx]
            lx = (sprite_w - lw) / 2.0

            if outline_px > 0:
                for ox in range(-outline_px, outline_px + 1):
                    for oy in range(-outline_px, outline_px + 1):
                        if ox == 0 and oy == 0:
                            continue
                        if ox * ox + oy * oy <= outline_px * outline_px + 1:
                            sdraw.text((lx + ox, cur_y + oy), ln, font=font, fill="#000000")

            sdraw.text((lx, cur_y), ln, font=font, fill="#FFFFFF")
            cur_y += lh + gap

        if radial_text:
            # At top (-90 deg), -(mid_deg + 90.0) == 0 deg: text reads normally left-to-right,
            # with top toward the outer rim and bottom toward the center.
            rot_deg = -(mid_deg + 90.0)
            sprite = sprite.rotate(rot_deg, resample=Image.Resampling.BICUBIC, expand=True)

        paste_x = int(round(tx - sprite.width / 2.0))
        paste_y = int(round(ty - sprite.height / 2.0))
        canvas.alpha_composite(sprite, (paste_x, paste_y))

    return canvas.convert("RGB")


class WheelCustomizerApp(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Pixel Wheel Generator")
        self.geometry("1040x720")
        self.minsize(860, 580)

        self.slices: list[tuple[str, str]] = list(DEFAULT_SLICES)
        self.row_widgets: list[dict] = []
        self._photo_ref: ImageTk.PhotoImage | None = None
        self._last_image: Image.Image | None = None
        self._resize_job: str | None = None

        self.font_var = tk.StringVar(value="Impact")
        self.font_size_var = tk.IntVar(value=20)
        self.pixel_scale_var = tk.IntVar(value=3)
        self.output_size_var = tk.IntVar(value=480)
        self.border_width_var = tk.IntVar(value=2)
        self.text_outline_var = tk.IntVar(value=2)
        self.start_angle_var = tk.DoubleVar(value=-90.0)
        self.text_radius_var = tk.DoubleVar(value=0.57)
        self.radial_text_var = tk.BooleanVar(value=True)
        self.fit_to_window_var = tk.BooleanVar(value=True)
        self.zoom_pct_var = tk.IntVar(value=100)
        self.bg_color_var = tk.StringVar(value="#FFFFFF")

        self._build_ui()
        self._rebuild_slice_rows()
        self.after(50, self.update_preview)

    def _build_ui(self):
        main_pane = ttk.PanedWindow(self, orient=tk.HORIZONTAL)
        main_pane.pack(fill=tk.BOTH, expand=True, padx=8, pady=8)

        left_frame = ttk.Frame(main_pane, padding=8)
        main_pane.add(left_frame, weight=3)

        top_bar = ttk.Frame(left_frame)
        top_bar.pack(fill=tk.X, pady=(0, 4))
        ttk.Label(top_bar, text="Live Preview", font=("Segoe UI", 12, "bold")).pack(side=tk.LEFT)

        ttk.Checkbutton(
            top_bar,
            text="Fit to Window",
            variable=self.fit_to_window_var,
            command=self._on_fit_toggle,
        ).pack(side=tk.RIGHT)

        zoom_bar = ttk.Frame(left_frame)
        zoom_bar.pack(fill=tk.X, pady=(0, 6))
        ttk.Label(zoom_bar, text="Zoom %:").pack(side=tk.LEFT, padx=(0, 4))
        self.zoom_spin = ttk.Spinbox(
            zoom_bar,
            from_=25,
            to=400,
            increment=25,
            textvariable=self.zoom_pct_var,
            width=6,
            command=self._on_manual_zoom,
        )
        self.zoom_spin.pack(side=tk.LEFT, padx=(0, 6))
        self.zoom_spin.bind("<Return>", lambda _e: self._on_manual_zoom())
        self.zoom_spin.bind("<FocusOut>", lambda _e: self._on_manual_zoom())

        ttk.Button(zoom_bar, text="100%", width=5, command=self._zoom_100).pack(side=tk.LEFT, padx=(0, 4))
        ttk.Button(zoom_bar, text="Fit", width=4, command=self._zoom_fit).pack(side=tk.LEFT)

        canvas_wrap = ttk.Frame(left_frame, relief=tk.SUNKEN, borderwidth=1)
        canvas_wrap.pack(fill=tk.BOTH, expand=True)

        self.preview_canvas = tk.Canvas(canvas_wrap, bg="#EAEAEA", highlightthickness=0)
        hbar = ttk.Scrollbar(canvas_wrap, orient=tk.HORIZONTAL, command=self.preview_canvas.xview)
        vbar = ttk.Scrollbar(canvas_wrap, orient=tk.VERTICAL, command=self.preview_canvas.yview)

        self.preview_canvas.configure(xscrollcommand=hbar.set, yscrollcommand=vbar.set)
        vbar.pack(side=tk.RIGHT, fill=tk.Y)
        hbar.pack(side=tk.BOTTOM, fill=tk.X)
        self.preview_canvas.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)

        self.preview_canvas.bind("<Configure>", self._on_canvas_configure)
        self.preview_canvas.bind("<MouseWheel>", self._on_mouse_wheel)
        self.preview_canvas.bind("<Button-4>", self._on_mouse_wheel)
        self.preview_canvas.bind("<Button-5>", self._on_mouse_wheel)

        btn_bar = ttk.Frame(left_frame)
        btn_bar.pack(fill=tk.X, pady=(8, 0))

        ttk.Button(btn_bar, text="Refresh Preview", command=self.update_preview).pack(side=tk.LEFT, padx=(0, 6))
        ttk.Button(btn_bar, text="Reset Defaults", command=self.reset_defaults).pack(side=tk.LEFT, padx=(0, 6))
        ttk.Button(btn_bar, text="Save PNG...", command=self.save_png).pack(side=tk.RIGHT)

        right_frame = ttk.Frame(main_pane, padding=8)
        main_pane.add(right_frame, weight=2)

        settings_box = ttk.LabelFrame(right_frame, text="Style & Pixel Settings", padding=8)
        settings_box.pack(fill=tk.X, pady=(0, 8))

        grid_opts = [
            ("Font:", ttk.Entry(settings_box, textvariable=self.font_var, width=13), 0, 0),
            ("Font Size:", ttk.Spinbox(settings_box, from_=8, to=64, textvariable=self.font_size_var, width=6), 0, 2),
            ("Pixel Block:", ttk.Spinbox(settings_box, from_=1, to=16, textvariable=self.pixel_scale_var, width=6), 1, 0),
            ("Output Size:", ttk.Spinbox(settings_box, from_=128, to=2048, increment=64, textvariable=self.output_size_var, width=7), 1, 2),
            ("Border Px:", ttk.Spinbox(settings_box, from_=0, to=10, textvariable=self.border_width_var, width=6), 2, 0),
            ("Text Outline:", ttk.Spinbox(settings_box, from_=0, to=8, textvariable=self.text_outline_var, width=6), 2, 2),
            ("Start Angle:", ttk.Spinbox(settings_box, from_=-360, to=360, increment=5, textvariable=self.start_angle_var, width=7), 3, 0),
            ("Text Radius:", ttk.Spinbox(settings_box, from_=0.20, to=0.85, increment=0.02, textvariable=self.text_radius_var, width=7), 3, 2),
        ]

        for label_txt, widget, r, c in grid_opts:
            ttk.Label(settings_box, text=label_txt).grid(row=r, column=c, sticky=tk.W, padx=(0, 4), pady=2)
            widget.grid(row=r, column=c + 1, sticky=tk.W, padx=(0, 10), pady=2)
            widget.bind("<Return>", lambda _e: self._sync_and_preview())
            widget.bind("<FocusOut>", lambda _e: self._sync_and_preview())

        ttk.Checkbutton(
            settings_box,
            text="Radial text",
            variable=self.radial_text_var,
            command=self._sync_and_preview,
        ).grid(row=4, column=0, columnspan=2, sticky=tk.W, pady=2)

        ttk.Label(settings_box, text="BG Color:").grid(row=4, column=2, sticky=tk.W, padx=(0, 4), pady=2)
        bg_entry = ttk.Entry(settings_box, textvariable=self.bg_color_var, width=8)
        bg_entry.grid(row=4, column=3, sticky=tk.W, pady=2)
        bg_entry.bind("<FocusOut>", lambda _e: self._sync_and_preview())
        ttk.Button(settings_box, text="Pick", width=5, command=self._pick_bg_color).grid(row=5, column=3, sticky=tk.W, pady=2)

        slices_header = ttk.Frame(right_frame)
        slices_header.pack(fill=tk.X, pady=(0, 4))
        ttk.Label(slices_header, text="Slices (use \\n for line breaks)", font=("Segoe UI", 10, "bold")).pack(side=tk.LEFT)
        ttk.Button(slices_header, text="+ Add Slice", command=self.add_slice).pack(side=tk.RIGHT)

        canvas_frame = ttk.Frame(right_frame, relief=tk.SUNKEN, borderwidth=1)
        canvas_frame.pack(fill=tk.BOTH, expand=True)

        self.slices_canvas = tk.Canvas(canvas_frame, highlightthickness=0)
        scrollbar = ttk.Scrollbar(canvas_frame, orient=tk.VERTICAL, command=self.slices_canvas.yview)
        self.slices_inner = ttk.Frame(self.slices_canvas)

        self.slices_inner.bind(
            "<Configure>",
            lambda _e: self.slices_canvas.configure(scrollregion=self.slices_canvas.bbox("all")),
        )
        self.slices_canvas.create_window((0, 0), window=self.slices_inner, anchor="nw")
        self.slices_canvas.configure(yscrollcommand=scrollbar.set)

        self.slices_canvas.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        scrollbar.pack(side=tk.RIGHT, fill=tk.Y)

    def _on_fit_toggle(self):
        self._redraw_canvas_image()

    def _on_manual_zoom(self):
        self.fit_to_window_var.set(False)
        self._redraw_canvas_image()

    def _zoom_100(self):
        self.fit_to_window_var.set(False)
        self.zoom_pct_var.set(100)
        self._redraw_canvas_image()

    def _zoom_fit(self):
        self.fit_to_window_var.set(True)
        self._redraw_canvas_image()

    def _on_canvas_configure(self, _event):
        if self._resize_job:
            self.after_cancel(self._resize_job)
        self._resize_job = self.after(30, self._redraw_canvas_image)

    def _on_mouse_wheel(self, event):
        if event.state & 0x4:
            self.fit_to_window_var.set(False)
            delta = 15 if (getattr(event, "delta", 0) > 0 or getattr(event, "num", None) == 4) else -15
            new_zoom = max(25, min(400, int(self.zoom_pct_var.get()) + delta))
            self.zoom_pct_var.set(new_zoom)
            self._redraw_canvas_image()
            return "break"

        if getattr(event, "num", None) == 4:
            self.preview_canvas.yview_scroll(-3, "units")
        elif getattr(event, "num", None) == 5:
            self.preview_canvas.yview_scroll(3, "units")
        elif getattr(event, "delta", 0):
            self.preview_canvas.yview_scroll(int(-1 * (event.delta / 120)) * 3, "units")

    def _pick_bg_color(self):
        chosen = colorchooser.askcolor(color=self.bg_color_var.get(), title="Pick Background Color")
        if chosen and chosen[1]:
            self.bg_color_var.set(chosen[1].upper())
            self._sync_and_preview()

    def _collect_slices_from_ui(self) -> list[tuple[str, str]]:
        result = []
        for item in self.row_widgets:
            raw_text = item["text_var"].get().replace("\\n", "\n")
            color = item["color_var"].get().strip() or "#CCCCCC"
            result.append((raw_text, color))
        return result

    def _rebuild_slice_rows(self):
        for child in self.slices_inner.winfo_children():
            child.destroy()
        self.row_widgets.clear()

        for idx, (label, color) in enumerate(self.slices):
            row = ttk.Frame(self.slices_inner, padding=3)
            row.pack(fill=tk.X)

            ttk.Label(row, text=f"#{idx + 1}", width=3).pack(side=tk.LEFT)

            display_text = label.replace("\n", "\\n")
            text_var = tk.StringVar(value=display_text)
            color_var = tk.StringVar(value=color)

            txt_entry = ttk.Entry(row, textvariable=text_var, width=22)
            txt_entry.pack(side=tk.LEFT, padx=(0, 4), fill=tk.X, expand=True)
            txt_entry.bind("<FocusOut>", lambda _e: self._sync_and_preview())
            txt_entry.bind("<Return>", lambda _e: self._sync_and_preview())

            col_entry = ttk.Entry(row, textvariable=color_var, width=9)
            col_entry.pack(side=tk.LEFT, padx=(0, 4))
            col_entry.bind("<FocusOut>", lambda _e: self._sync_and_preview())

            swatch = tk.Button(row, bg=color, width=2, relief=tk.GROOVE)

            def make_picker(cv: tk.StringVar, btn: tk.Button):
                def pick():
                    res = colorchooser.askcolor(color=cv.get(), title="Pick Slice Color")
                    if res and res[1]:
                        hx = res[1].upper()
                        cv.set(hx)
                        btn.configure(bg=hx)
                        self._sync_and_preview()
                return pick

            swatch.configure(command=make_picker(color_var, swatch))
            swatch.pack(side=tk.LEFT, padx=(0, 4))

            del_btn = ttk.Button(row, text="✕", width=3, command=lambda i=idx: self.remove_slice(i))
            del_btn.pack(side=tk.LEFT)

            self.row_widgets.append({
                "text_var": text_var,
                "color_var": color_var,
                "swatch": swatch,
            })

    def add_slice(self):
        self.slices = self._collect_slices_from_ui()
        palette = ["#FF00AA", "#00F5D4", "#FF0055", "#FF7700", "#FFCC00", "#8800FF", "#33CC33", "#00BBFF"]
        next_col = palette[len(self.slices) % len(palette)]
        self.slices.append((f"OPTION {len(self.slices) + 1}", next_col))
        self._rebuild_slice_rows()
        self.update_preview()

    def remove_slice(self, index: int):
        self.slices = self._collect_slices_from_ui()
        if len(self.slices) <= 1:
            messagebox.showwarning("At least one slice", "You need at least one slice on the wheel.")
            return
        self.slices.pop(index)
        self._rebuild_slice_rows()
        self.update_preview()

    def reset_defaults(self):
        self.slices = list(DEFAULT_SLICES)
        self.font_var.set("Impact")
        self.font_size_var.set(20)
        self.pixel_scale_var.set(3)
        self.output_size_var.set(480)
        self.border_width_var.set(2)
        self.text_outline_var.set(2)
        self.start_angle_var.set(-90.0)
        self.text_radius_var.set(0.57)
        self.radial_text_var.set(True)
        self.fit_to_window_var.set(True)
        self.zoom_pct_var.set(100)
        self.bg_color_var.set("#FFFFFF")
        self._rebuild_slice_rows()
        self.update_preview()

    def _sync_and_preview(self):
        self.slices = self._collect_slices_from_ui()
        for item in self.row_widgets:
            c = item["color_var"].get().strip()
            try:
                item["swatch"].configure(bg=c)
            except tk.TclError:
                pass
        self.update_preview()

    def update_preview(self):
        try:
            img = render_wheel(
                slices=self.slices,
                output_size=int(self.output_size_var.get()),
                pixel_scale=int(self.pixel_scale_var.get()),
                font_name=self.font_var.get().strip() or "Impact",
                font_size_base=int(self.font_size_var.get()),
                border_width=int(self.border_width_var.get()),
                text_outline=int(self.text_outline_var.get()),
                start_angle_deg=float(self.start_angle_var.get()),
                radial_text=bool(self.radial_text_var.get()),
                text_radius_ratio=float(self.text_radius_var.get()),
                bg_color=self.bg_color_var.get().strip() or "#FFFFFF",
            )
        except Exception as exc:
            messagebox.showerror("Render Error", str(exc))
            return

        self._last_image = img
        self._redraw_canvas_image()

    def _redraw_canvas_image(self):
        if self._last_image is None:
            return

        cw = max(120, self.preview_canvas.winfo_width())
        ch = max(120, self.preview_canvas.winfo_height())
        src_w, src_h = self._last_image.size

        if self.fit_to_window_var.get():
            margin = 20
            scale = min((cw - margin) / src_w, (ch - margin) / src_h)
            scale = max(0.25, scale)
            self.zoom_pct_var.set(int(round(scale * 100)))
        else:
            scale = max(0.25, min(4.0, float(self.zoom_pct_var.get()) / 100.0))

        disp_w = max(64, int(round(src_w * scale)))
        disp_h = max(64, int(round(src_h * scale)))

        scaled_img = self._last_image.resize((disp_w, disp_h), resample=Image.Resampling.BILINEAR)
        self._photo_ref = ImageTk.PhotoImage(scaled_img)

        scroll_w = max(cw, disp_w + 24)
        scroll_h = max(ch, disp_h + 24)
        pos_x = scroll_w / 2.0
        pos_y = scroll_h / 2.0

        self.preview_canvas.delete("all")
        self.preview_canvas.create_image(pos_x, pos_y, image=self._photo_ref, anchor=tk.CENTER)
        self.preview_canvas.configure(scrollregion=(0, 0, scroll_w, scroll_h))

    def save_png(self):
        if self._last_image is None:
            self.update_preview()
        if self._last_image is None:
            return

        path = filedialog.asksaveasfilename(
            defaultextension=".png",
            filetypes=[("PNG Image", "*.png")],
            initialfile="custom_wheel.png",
        )
        if path:
            self._last_image.save(path, format="PNG")
            messagebox.showinfo("Saved", f"Saved wheel to:\n{path}")


if __name__ == "__main__":
    app = WheelCustomizerApp()
    app.mainloop()