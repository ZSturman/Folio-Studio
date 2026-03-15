#!/usr/bin/env python3
"""
Standalone Project Manager GUI with external JSON config and prioritization.
- Keeps all original functionality.
- Loads config from app_config.json (next to script or inside selected root). Falls back to defaults if missing.
- Adds a Prioritization tab and "Export Ready Queue JSON…" action.
"""

import os
import json
import webbrowser
from pathlib import Path
from datetime import datetime, timezone
import tkinter as tk
from tkinter import ttk, filedialog, messagebox

# ---------- Helpers ----------
def is_ignored_dir(name: str) -> bool:
    return name.startswith("_") and name.endswith("_")

def now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()

def list_dirs(path: Path):
    if not path or not path.exists():
        return []
    return sorted([p for p in path.iterdir() if p.is_dir() and not is_ignored_dir(p.name)], key=lambda p: p.name.lower())

def project_json_path(root: Path, domain: str, project: str) -> Path:
    return root / domain / project / "_project.json"

def load_json_file(p: Path):
    with p.open("r", encoding="utf-8") as f:
        return json.load(f)

def save_json_file(p: Path, data: dict):
    tmp = p.with_suffix(".json.tmp")
    with tmp.open("w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    tmp.replace(p)

def guess_resource_type(url: str) -> str:
    u = url.lower()
    if "github.com" in u: return "github"
    if "gitlab.com" in u: return "gitlab"
    if "overleaf.com" in u: return "overleaf"
    if "docs.google.com/document" in u: return "gdoc"
    if "docs.google.com/presentation" in u: return "gslide"
    if u.endswith(".pdf"): return "pdf"
    if any(u.endswith(ext) for ext in (".md", ".markdown")): return "markdown"
    if any(u.endswith(ext) for ext in (".mp4",".webm",".mov",".mkv",".avi",".m4v")) or ("youtube.com" in u or "youtu.be" in u): return "video"
    if any(u.endswith(ext) for ext in (".mp3",".wav",".flac",".aac",".m4a",".ogg")): return "audio"
    if any(u.endswith(ext) for ext in (".png",".jpg",".jpeg",".gif",".webp",".svg")): return "image"
    if any(k in u for k in ("kaggle.com/datasets","huggingface.co/datasets")): return "dataset"
    return "website"

def domain_from_url(url: str) -> str:
    try:
        from urllib.parse import urlparse
        return urlparse(url).netloc or url
    except Exception:
        return url

# ---------- Config loader ----------
DEFAULT_CONFIG = {
    "resource_types": ["github","gitlab","overleaf","gdoc","gslide","pdf","markdown","video","audio","image","dataset","download","website","blog"],
    "visibility": ["private","unlisted","public","restricted"],
    "categories": {
        "Technology": ["Software","Hardware","System"],
        "Creative": ["Tiny","Short","Script","Game","Article","Other"],
        "Expository": ["Article","Essay","Research","Report","Tutorial","WhitePaper"]
    },
    "mediums": {
        "Software": ["Mobile","Desktop","Web","CLI","API","Module","Library","AR","VR"],
        "Hardware": ["Microcontroller","SingleBoardComputer","FPGA","PCB","Sensor","Actuator","Robotics","Wearable","IoTDevice","EmbeddedAppliance"],
        "System": []  # if empty it becomes union(Software, Hardware)
    },
    "allowed_status": {
        "Technology": ["idea","in_progress","on_hold","cancelled","prototype","alpha","beta","early_access","released_stable","maintenance","deprecated","end_of_life","completed","archived"],
        "Creative": ["idea","in_progress","on_hold","cancelled","draft","editing","in_review","released_preview","published_provisional","released","definitive_edition","completed","archived"],
        "Expository": ["idea","in_progress","on_hold","cancelled","draft","submitted","preprint","under_review","published_provisional","final_published","living_document","completed","archived"]
    },
    "prioritization": {
        "project_types": ["creative_writing","research_paper","software_app","ai_model","content_video","maintenance","learning_experiment","other"],
        "statuses": ["idea","scoping","blocked","ready","in_progress","done"],
        "dimensions": ["impact","shareability","speed","enjoyment","learning","strategic_alignment","urgency","scope_clarity","resources_ready","unknowns","risk","burnout_risk"],
        "base_weights": {
            "impact":1.0,"shareability":0.6,"speed":0.7,"enjoyment":0.6,"learning":0.5,"strategic_alignment":0.8,"urgency":0.9,"scope_clarity":0.7,"resources_ready":0.6
        },
        "type_weight_overrides": {
            "creative_writing":{"enjoyment":0.9,"speed":0.5,"shareability":0.8},
            "research_paper":{"impact":1.2,"scope_clarity":0.9,"resources_ready":0.9},
            "software_app":{"impact":1.1,"speed":0.8,"scope_clarity":0.9},
            "ai_model":{"impact":1.2,"learning":0.7,"resources_ready":1.0}
        },
        "penalties": {"unknowns":0.3,"burnout_risk":0.4,"risk":0.2},
        "queue_sort": [
            {"key":"computed.ready","direction":"desc"},
            {"key":"computed.score","direction":"desc"},
            {"key":"dimensions.urgency","direction":"desc"},
            {"key":"dimensions.speed","direction":"desc"}
        ],
        "tiebreakers": ["deadline","est_days","dimensions.enjoyment"],
        "readiness_rules": {"min_defined_scope":3,"max_unknowns":2,"resources_ready_floor":3}
    }
}

def load_app_config(explicit_path: Path | None) -> dict:
    cfg = {}
    try:
        if explicit_path and explicit_path.exists():
            with explicit_path.open("r", encoding="utf-8") as f:
                cfg = json.load(f)
        else:
            here = Path(__file__).parent / "app_config.json"
            if here.exists():
                with here.open("r", encoding="utf-8") as f:
                    cfg = json.load(f)
    except Exception:
        cfg = {}
    # merge shallowly
    merged = {**DEFAULT_CONFIG, **cfg}
    # normalize resource_types to set for faster checks
    merged["resource_types"] = set(merged.get("resource_types") or [])
    # expand System mediums if empty
    sw = set(merged["mediums"].get("Software", []))
    hw = set(merged["mediums"].get("Hardware", []))
    sysm = merged["mediums"].get("System", [])
    if not sysm:
        merged["mediums"]["System"] = sorted(sw | hw)
    return merged

# ---------- GUI ----------
class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Project Manager")
        self.geometry("1300x780")
        self.minsize(1100, 640)

        self.config_path: Path | None = None
        self.cfg = load_app_config(None)

        self.root_dir: Path | None = None
        self.current_domain: str | None = None
        self.current_project: str | None = None
        self.project_doc: dict | None = None
        self.all_tags: set[str] = set()

        self._build_menu()
        self._build_layout()
        self._bind_events()

    # ----- Config accessors -----
    def _prio(self): return self.cfg["prioritization"]

    def _get_weight(self, dim: str, ptype: str) -> float:
        w = float(self._prio()["base_weights"].get(dim, 0.0))
        w = float(self._prio()["type_weight_overrides"].get(ptype, {}).get(dim, w))
        return w

    def compute_score_cfg(self, ptype: str, dims: dict) -> float:
        s = 0.0
        for d, v in dims.items():
            w = self._get_weight(d, ptype)
            if w > 0: s += float(v) * w
        pen = self._prio()["penalties"]
        s -= float(dims.get("unknowns",0)) * float(pen.get("unknowns",0))
        s -= float(dims.get("burnout_risk",0)) * float(pen.get("burnout_risk",0))
        s -= float(dims.get("risk",0)) * float(pen.get("risk",0))
        return round(s, 2)

    def compute_ready_cfg(self, dims: dict, deps: list[str]) -> bool:
        rr = self._prio()["readiness_rules"]
        deps_clear = len(deps or []) == 0
        has_scope = float(dims.get("scope_clarity",0)) >= float(rr.get("min_defined_scope",0))
        few_unknowns = float(dims.get("unknowns",0)) <= float(rr.get("max_unknowns",5))
        resources_ok = float(dims.get("resources_ready",0)) >= float(rr.get("resources_ready_floor",0))
        return deps_clear and has_scope and few_unknowns and resources_ok

    # ----- UI layout -----
    def _build_menu(self):
        menubar = tk.Menu(self)
        filem = tk.Menu(menubar, tearoff=0)
        filem.add_command(label="Open Root…", command=self.choose_root)
        filem.add_command(label="Open Config…", command=self.choose_config)
        filem.add_separator()
        filem.add_command(label="Exit", command=self.destroy)
        menubar.add_cascade(label="File", menu=filem)

        actionm = tk.Menu(menubar, tearoff=0)
        actionm.add_command(label="Rescan", command=self.scan_root)
        actionm.add_command(label="Mark Reviewed Now", command=self.mark_reviewed_now)
        actionm.add_command(label="Mark Unreviewed", command=self.mark_unreviewed)
        actionm.add_command(label="Save JSON", command=self.save_current_json)
        actionm.add_separator()
        actionm.add_command(label="Export Ready Queue JSON…", command=self.export_ready_queue)
        menubar.add_cascade(label="Actions", menu=actionm)

        self.config(menu=menubar)

    def _build_layout(self):
        # Top strip
        top = ttk.Frame(self)
        top.pack(fill="x", padx=8, pady=6)

        ttk.Label(top, text="Root:").pack(side="left")
        self.root_var = tk.StringVar(value="")
        self.root_entry = ttk.Entry(top, textvariable=self.root_var)
        self.root_entry.pack(side="left", fill="x", expand=True, padx=6)
        ttk.Button(top, text="Browse…", command=self.choose_root).pack(side="left", padx=3)
        ttk.Button(top, text="Rescan", command=self.scan_root).pack(side="left")

        # Main split
        main = ttk.Panedwindow(self, orient="horizontal")
        main.pack(fill="both", expand=True, padx=8, pady=6)

        # Left tree
        left = ttk.Frame(main)
        main.add(left, weight=1)
        self.tree = ttk.Treeview(left, columns=("type","key"), show="tree")
        self.tree.pack(fill="both", expand=True)
        yscroll = ttk.Scrollbar(left, orient="vertical", command=self.tree.yview)
        self.tree.configure(yscrollcommand=yscroll.set)
        yscroll.place(in_=self.tree, relx=1, rely=0, relheight=1, anchor="ne")

        # Right tabs
        right = ttk.Notebook(main)
        main.add(right, weight=3)

        self.tab_details = ttk.Frame(right)
        self.tab_files = ttk.Frame(right)
        self.tab_priority = ttk.Frame(right)
        right.add(self.tab_details, text="Details")
        right.add(self.tab_files, text="Files")
        right.add(self.tab_priority, text="Prioritization")

        # ----- Details tab -----
        form = self.tab_details
        grid = ttk.Frame(form)
        grid.pack(fill="both", expand=True, padx=8, pady=8)
        r = 0

        ttk.Label(grid, text="Domain:").grid(row=r, column=0, sticky="e", padx=4, pady=4)
        self.domain_var = tk.StringVar()
        ttk.Entry(grid, textvariable=self.domain_var, state="readonly").grid(row=r, column=1, sticky="we", padx=4, pady=4)

        ttk.Label(grid, text="Project:").grid(row=r, column=2, sticky="e", padx=4, pady=4)
        self.project_var = tk.StringVar()
        ttk.Entry(grid, textvariable=self.project_var, state="readonly").grid(row=r, column=3, sticky="we", padx=4, pady=4)
        grid.columnconfigure(1, weight=1)
        grid.columnconfigure(3, weight=1)

        r += 1
        ttk.Label(grid, text="Reviewed:").grid(row=r, column=0, sticky="e", padx=4, pady=4)
        self.reviewed_label = ttk.Label(grid, text="false")
        self.reviewed_label.grid(row=r, column=1, sticky="w", padx=4, pady=4)

        self.set_review_on_save = tk.BooleanVar(value=True)
        ttk.Checkbutton(grid, text="Set reviewed to now on Save", variable=self.set_review_on_save).grid(row=r, column=3, sticky="e", padx=4, pady=4)

        r += 1
        ttk.Button(grid, text="Mark Reviewed Now", command=self.mark_reviewed_now).grid(row=r, column=0, padx=4, pady=4, sticky="w")
        ttk.Button(grid, text="Mark Unreviewed", command=self.mark_unreviewed).grid(row=r, column=1, padx=4, pady=4, sticky="w")

        ttk.Label(grid, text="Visibility:").grid(row=r, column=2, sticky="e", padx=4, pady=4)
        self.visibility_var = tk.StringVar()
        self.visibility_cb = ttk.Combobox(grid, textvariable=self.visibility_var, values=self.cfg["visibility"], state="readonly")
        self.visibility_cb.grid(row=r, column=3, sticky="we", padx=4, pady=4)

        r += 1
        ttk.Label(grid, text="Title:").grid(row=r, column=0, sticky="e", padx=4, pady=4)
        self.title_var = tk.StringVar()
        ttk.Entry(grid, textvariable=self.title_var).grid(row=r, column=1, columnspan=3, sticky="we", padx=4, pady=4)

        r += 1
        ttk.Label(grid, text="Summary:").grid(row=r, column=0, sticky="ne", padx=4, pady=4)
        self.summary_txt = tk.Text(grid, height=3)
        self.summary_txt.grid(row=r, column=1, columnspan=3, sticky="nsew", padx=4, pady=4)
        grid.rowconfigure(r, weight=1)

        # Tags editor
        r += 1
        ttk.Label(grid, text="Tags:").grid(row=r, column=0, sticky="ne", padx=4, pady=4)
        tag_frame = ttk.Frame(grid)
        tag_frame.grid(row=r, column=1, columnspan=3, sticky="nsew", padx=4, pady=4)
        tag_frame.columnconfigure(1, weight=1)

        self.tags_var = tk.StringVar()
        ttk.Entry(tag_frame, textvariable=self.tags_var).grid(row=0, column=0, columnspan=2, sticky="we", padx=2, pady=2)
        ttk.Button(tag_frame, text="Apply", command=self.apply_tags_field).grid(row=0, column=2, padx=2, pady=2)

        ttk.Label(tag_frame, text="All tags:").grid(row=1, column=0, sticky="w", padx=2)
        self.tags_list = tk.Listbox(tag_frame, height=6, exportselection=False)
        self.tags_list.grid(row=2, column=0, columnspan=2, sticky="nsew", padx=2, pady=2)
        tscroll = ttk.Scrollbar(tag_frame, orient="vertical", command=self.tags_list.yview)
        self.tags_list.configure(yscrollcommand=tscroll.set)
        tscroll.grid(row=2, column=2, sticky="ns")
        ttk.Button(tag_frame, text="Add selected tag", command=self.add_selected_tag).grid(row=3, column=0, sticky="w", padx=2, pady=2)
        ttk.Button(tag_frame, text="Remove last tag", command=self.remove_last_tag).grid(row=3, column=1, sticky="w", padx=2, pady=2)

        # Reviews
        r += 1
        ttk.Label(grid, text="Reviews (one per line):").grid(row=r, column=0, sticky="ne", padx=4, pady=4)
        self.reviews_txt = tk.Text(grid, height=3)
        self.reviews_txt.grid(row=r, column=1, columnspan=3, sticky="we", padx=4, pady=4)

        # Category + Mediums
        r += 1
        ttk.Label(grid, text="Category:").grid(row=r, column=0, sticky="e", padx=4, pady=4)
        self.category_var = tk.StringVar()
        ttk.Entry(grid, textvariable=self.category_var).grid(row=r, column=1, sticky="we", padx=4, pady=4)

        ttk.Label(grid, text="Mediums (space-separated):").grid(row=r, column=2, sticky="e", padx=4, pady=4)
        self.mediums_var = tk.StringVar()
        ttk.Entry(grid, textvariable=self.mediums_var).grid(row=r, column=3, sticky="we", padx=4, pady=4)

        # Resources
        r += 1
        ttk.Label(grid, text="Resources:").grid(row=r, column=0, sticky="ne", padx=4, pady=4)
        res_frame = ttk.Frame(grid)
        res_frame.grid(row=r, column=1, columnspan=3, sticky="nsew", padx=4, pady=4)
        grid.rowconfigure(r, weight=1)

        self.res_tree = ttk.Treeview(res_frame, columns=("type","label","url"), show="headings", selectmode="browse")
        for col in ("type","label","url"):
            self.res_tree.heading(col, text=col)
            self.res_tree.column(col, width=120 if col!="url" else 320, anchor="w")
        self.res_tree.pack(side="left", fill="both", expand=True)
        res_scroll = ttk.Scrollbar(res_frame, orient="vertical", command=self.res_tree.yview)
        self.res_tree.configure(yscrollcommand=res_scroll.set)
        res_scroll.pack(side="right", fill="y")

        r += 1
        quick_res = ttk.Frame(grid)
        quick_res.grid(row=r, column=1, columnspan=3, sticky="we", padx=4, pady=4)
        ttk.Label(quick_res, text="Quick URL:").grid(row=0, column=0, padx=2)
        self.quick_url = ttk.Entry(quick_res, width=50)
        self.quick_url.grid(row=0, column=1, padx=2, sticky="we")
        quick_res.columnconfigure(1, weight=1)
        ttk.Label(quick_res, text="Label:").grid(row=0, column=2, padx=2)
        self.quick_label = ttk.Entry(quick_res, width=30)
        self.quick_label.grid(row=0, column=3, padx=2)
        ttk.Button(quick_res, text="Add URL", command=self.add_quick_resource).grid(row=0, column=4, padx=4)

        ttk.Label(quick_res, text="Bulk CSV (type,label,url per line):").grid(row=1, column=0, padx=2, pady=(6,2), sticky="w")
        self.bulk_csv = tk.Text(quick_res, height=3)
        self.bulk_csv.grid(row=2, column=0, columnspan=4, sticky="we", padx=2)
        ttk.Button(quick_res, text="Add Bulk", command=self.add_bulk_resources).grid(row=2, column=4, padx=4)

        # Action row
        btns = ttk.Frame(form)
        btns.pack(fill="x", padx=8, pady=8)
        ttk.Button(btns, text="Save JSON", command=self.save_current_json).pack(side="right")
        ttk.Button(btns, text="Open Project Folder", command=self.open_project_folder).pack(side="left")

        # ----- Files tab -----
        files_box = ttk.Frame(self.tab_files)
        files_box.pack(fill="both", expand=True, padx=8, pady=8)

        top_files = ttk.Frame(files_box)
        top_files.pack(fill="x")
        ttk.Label(top_files, text="Focus subfolder (relative):").pack(side="left")
        self.focus_var = tk.StringVar()
        ttk.Entry(top_files, textvariable=self.focus_var, width=40).pack(side="left", padx=4)
        ttk.Button(top_files, text="Go", command=self.refresh_files_tree).pack(side="left", padx=2)
        ttk.Button(top_files, text="Expand all", command=lambda: self.expand_collapse_all(True)).pack(side="left", padx=2)
        ttk.Button(top_files, text="Collapse all", command=lambda: self.expand_collapse_all(False)).pack(side="left", padx=2)

        self.files_tree = ttk.Treeview(files_box, columns=("kind",), show="tree")
        self.files_tree.pack(fill="both", expand=True)
        fscroll = ttk.Scrollbar(files_box, orient="vertical", command=self.files_tree.yview)
        self.files_tree.configure(yscrollcommand=fscroll.set)
        fscroll.place(in_=self.files_tree, relx=1, rely=0, relheight=1, anchor="ne")
        self.files_tree.bind("<Double-1>", self.open_selected_file)

        # ----- Prioritization tab -----
        pfrm = ttk.Frame(self.tab_priority)
        pfrm.pack(fill="both", expand=True, padx=8, pady=8)
        r = 0

        ttk.Label(pfrm, text="Type:").grid(row=r, column=0, sticky="e", padx=4, pady=4)
        self.ptype_var = tk.StringVar()
        ttk.Combobox(pfrm, textvariable=self.ptype_var, values=self._prio()["project_types"], state="readonly").grid(row=r, column=1, sticky="we", padx=4, pady=4)

        ttk.Label(pfrm, text="Status:").grid(row=r, column=2, sticky="e", padx=4, pady=4)
        self.pstatus_var = tk.StringVar()
        ttk.Combobox(pfrm, textvariable=self.pstatus_var, values=self._prio()["statuses"], state="readonly").grid(row=r, column=3, sticky="we", padx=4, pady=4)
        pfrm.columnconfigure(1, weight=1)
        pfrm.columnconfigure(3, weight=1)

        r += 1
        ttk.Label(pfrm, text="Deadline (YYYY-MM-DD or blank):").grid(row=r, column=0, sticky="e", padx=4, pady=4)
        self.deadline_var = tk.StringVar()
        ttk.Entry(pfrm, textvariable=self.deadline_var).grid(row=r, column=1, sticky="we", padx=4, pady=4)

        ttk.Label(pfrm, text="Est. days:").grid(row=r, column=2, sticky="e", padx=4, pady=4)
        self.est_days_var = tk.StringVar(value="0")
        ttk.Entry(pfrm, textvariable=self.est_days_var, width=8).grid(row=r, column=3, sticky="w", padx=4, pady=4)

        r += 1
        dim_box = ttk.LabelFrame(pfrm, text="Dimensions (0–5)")
        dim_box.grid(row=r, column=0, columnspan=4, sticky="nsew", padx=4, pady=6)

        self.dim_vars = {}
        dims = self._prio()["dimensions"]
        for i, d in enumerate(dims):
            ttk.Label(dim_box, text=d).grid(row=i//4*2, column=(i%4)*2, sticky="e", padx=4, pady=2)
            var = tk.StringVar(value="0")
            self.dim_vars[d] = var
            ttk.Spinbox(dim_box, from_=0, to=5, textvariable=var, width=4).grid(row=i//4*2, column=(i%4)*2+1, sticky="w", padx=2, pady=2)
        for c in (1,3,5,7):
            dim_box.columnconfigure(c, weight=1)

        r += 1
        ttk.Label(pfrm, text="Dependencies (space-separated IDs):").grid(row=r, column=0, sticky="ne", padx=4, pady=4)
        self.deps_var = tk.StringVar()
        ttk.Entry(pfrm, textvariable=self.deps_var).grid(row=r, column=1, columnspan=3, sticky="we", padx=4, pady=4)

        r += 1
        ttk.Label(pfrm, text="Type-specific JSON (optional):").grid(row=r, column=0, sticky="ne", padx=4, pady=4)
        self.type_specific_txt = tk.Text(pfrm, height=4)
        self.type_specific_txt.grid(row=r, column=1, columnspan=3, sticky="nsew", padx=4, pady=4)
        pfrm.rowconfigure(r, weight=1)

        r += 1
        self.score_lbl = ttk.Label(pfrm, text="Score: —")
        self.score_lbl.grid(row=r, column=0, sticky="w", padx=4, pady=4)
        self.ready_lbl = ttk.Label(pfrm, text="Ready: —")
        self.ready_lbl.grid(row=r, column=1, sticky="w", padx=4, pady=4)
        ttk.Button(pfrm, text="Compute", command=self.compute_priority_now).grid(row=r, column=3, sticky="e", padx=4, pady=4)

    def _bind_events(self):
        self.tree.bind("<<TreeviewSelect>>", self.on_tree_select)

    # ----- Config actions -----
    def choose_config(self):
        p = filedialog.askopenfilename(title="Select config JSON", filetypes=[("JSON","*.json")])
        if not p:
            return
        self.config_path = Path(p)
        self.cfg = load_app_config(self.config_path)
        # refresh visibility combobox options
        self.visibility_cb["values"] = self.cfg["visibility"]
        messagebox.showinfo("Config", f"Loaded {self.config_path}")

    # ----- Root selection and scan -----
    def choose_root(self):
        path = filedialog.askdirectory(title="Select root directory")
        if not path:
            return
        self.root_dir = Path(path)
        self.root_var.set(str(self.root_dir))
        # try root-specific config
        root_cfg = self.root_dir / "app_config.json"
        if root_cfg.exists():
            self.config_path = root_cfg
            self.cfg = load_app_config(root_cfg)
            self.visibility_cb["values"] = self.cfg["visibility"]
        self.scan_root()

    def scan_root(self):
        self.tree.delete(*self.tree.get_children())
        self.clear_form()
        self.files_tree.delete(*self.files_tree.get_children())
        self.all_tags = set()

        if not self.root_dir:
            root_text = self.root_var.get().strip()
            if root_text:
                self.root_dir = Path(root_text)
        root = self.root_dir
        if not root or not root.exists():
            return

        missing = []
        unreviewed = []

        for domain_path in list_dirs(root):
            d_iid = self.tree.insert("", "end", text=domain_path.name, open=True, values=("domain", ""))
            for proj_path in list_dirs(domain_path):
                pj = project_json_path(root, domain_path.name, proj_path.name)
                label = proj_path.name
                tag_unreviewed = False
                if not pj.exists():
                    label += "  [missing _project.json]"
                    missing.append(f"{domain_path.name}/{proj_path.name}")
                else:
                    try:
                        data = load_json_file(pj)
                        for t in (data.get("tags") or []):
                            if isinstance(t, str): self.all_tags.add(t)
                        rv = data.get("reviewed", False)
                        if rv is False:
                            tag_unreviewed = True
                        if tag_unreviewed:
                            label += "  [unreviewed]"
                            unreviewed.append(f"{domain_path.name}/{proj_path.name}")
                    except Exception as e:
                        label += f"  [json error: {e}]"
                self.tree.insert(d_iid, "end", text=label, values=("project", f"{domain_path.name}|{proj_path.name}"))

        self.refresh_global_tags_listbox()

        alerts = []
        if missing:
            alerts.append(f"Missing _project.json:\n- " + "\n- ".join(missing[:10]) + ("" if len(missing)<=10 else f"\n… and {len(missing)-10} more"))
        if unreviewed:
            alerts.append(f'Unreviewed (reviewed=false):\n- ' + "\n- ".join(unreviewed[:10]) + ("" if len(unreviewed)<=10 else f"\n… and {len(unreviewed)-10} more"))
        if alerts:
            messagebox.showinfo("Scan results", "\n\n".join(alerts))

    # ----- Tree selection -----
    def on_tree_select(self, _event=None):
        item = self.tree.focus()
        vals = self.tree.item(item, "values")
        if not vals:
            return
        if vals[0] != "project":
            return
        domain, project = self.tree.item(item, "values")[1].split("|", 1)
        self.load_project(domain, project)

    # ----- Load project -----
    def load_project(self, domain: str, project: str):
        self.current_domain = domain
        self.current_project = project
        self.domain_var.set(domain)
        self.project_var.set(project)

        pj = project_json_path(self.root_dir, domain, project)
        proj_dir = self.root_dir / domain / project

        self.focus_var.set("")
        self.build_files_tree(proj_dir)

        if pj.exists():
            try:
                data = load_json_file(pj)
                self.project_doc = data
                self.populate_form_from_json(data)
            except Exception as e:
                messagebox.showerror("JSON error", str(e))
                self.project_doc = None
                self.clear_form(fields_only=True)
        else:
            self.project_doc = None
            self.clear_form(fields_only=False)
            messagebox.showwarning("Missing file", f"Missing _project.json in {domain}/{project}")

    # ----- Files tree helpers -----
    def build_files_tree(self, root: Path):
        self.files_tree.delete(*self.files_tree.get_children())
        if not root.exists():
            return
        root_iid = self.files_tree.insert("", "end", text=str(root), open=True, values=("dir", str(root)))
        self._insert_dir_children(root_iid, root)

    def _insert_dir_children(self, parent_iid, dir_path: Path):
        try:
            entries = sorted(dir_path.iterdir(), key=lambda p: (0 if p.is_dir() else 1, p.name.lower()))
        except PermissionError:
            return
        for p in entries:
            if p.is_dir():
                iid = self.files_tree.insert(parent_iid, "end", text=p.name, open=False, values=("dir", str(p)))
                self.files_tree.insert(iid, "end", text="•", values=("placeholder",""))
            else:
                self.files_tree.insert(parent_iid, "end", text=p.name, values=("file", str(p)))
        self.files_tree.bind("<<TreeviewOpen>>", self._on_dir_open)

    def _on_dir_open(self, _evt):
        iid = self.files_tree.focus()
        vals = self.files_tree.item(iid, "values") or ("","")
        if not vals: return
        kind, path = vals
        if kind != "dir": return
        kids = self.files_tree.get_children(iid)
        if kids and self.files_tree.item(kids[0], "values")[0] == "placeholder":
            for k in kids: self.files_tree.delete(k)
            self._insert_dir_children(iid, Path(path))

    def refresh_files_tree(self):
        if not (self.current_domain and self.current_project and self.root_dir):
            return
        base = self.root_dir / self.current_domain / self.current_project
        sub = self.focus_var.get().strip()
        target = (base / sub) if sub else base
        self.build_files_tree(target)

    def expand_collapse_all(self, expand: bool):
        def walk(iid):
            self.files_tree.item(iid, open=expand)
            for c in self.files_tree.get_children(iid):
                walk(c)
        for top in self.files_tree.get_children(""):
            walk(top)

    def open_selected_file(self, _evt=None):
        iid = self.files_tree.focus()
        vals = self.files_tree.item(iid, "values")
        if not vals: return
        kind, path = vals
        p = Path(path)
        if kind == "file" and p.exists():
            webbrowser.open(p.as_uri())

    def open_project_folder(self):
        if not (self.current_domain and self.current_project and self.root_dir):
            return
        p = self.root_dir / self.current_domain / self.current_project
        if p.exists():
            webbrowser.open(p.as_uri())

    # ----- Form helpers -----
    def clear_form(self, fields_only=False):
        if not fields_only:
            self.domain_var.set("")
            self.project_var.set("")
        self.reviewed_label.configure(text="false")
        self.visibility_var.set("")
        self.title_var.set("")
        self.summary_txt.delete("1.0", "end")
        self.tags_var.set("")
        self.category_var.set("")
        self.mediums_var.set("")
        self.reviews_txt.delete("1.0", "end")
        for i in self.res_tree.get_children():
            self.res_tree.delete(i)
        self.quick_url.delete(0, "end")
        self.quick_label.delete(0, "end")
        self.bulk_csv.delete("1.0", "end")

        # prioritization defaults
        self.ptype_var.set("")
        self.pstatus_var.set("")
        self.deadline_var.set("")
        self.est_days_var.set("0")
        for d in self._prio()["dimensions"]:
            self.dim_vars[d].set("0")
        self.deps_var.set("")
        self.type_specific_txt.delete("1.0","end")
        self.score_lbl.configure(text="Score: —")
        self.ready_lbl.configure(text="Ready: —")

    def populate_form_from_json(self, data: dict):
        rv = data.get("reviewed", False)
        self.reviewed_label.configure(text=str(rv if rv else "false"))
        self.visibility_var.set(data.get("visibility", ""))
        self.title_var.set(data.get("title", ""))
        self.summary_txt.delete("1.0", "end")
        self.summary_txt.insert("1.0", data.get("summary", ""))

        tags = data.get("tags") or []
        self.tags_var.set(" ".join(tags))

        self.category_var.set(data.get("category", ""))
        mediums = data.get("mediums") or []
        self.mediums_var.set(" ".join(mediums))

        reviews = data.get("reviews") or []
        self.reviews_txt.delete("1.0", "end")
        if reviews:
            self.reviews_txt.insert("1.0", "\n".join(str(x) for x in reviews))

        for i in self.res_tree.get_children():
            self.res_tree.delete(i)
        for r in data.get("resources") or []:
            self.res_tree.insert("", "end", values=(r.get("type",""), r.get("label",""), r.get("url","")))

        # prioritization
        prio = data.get("prioritization", {}) or {}
        self.ptype_var.set(prio.get("type","") or "")
        self.pstatus_var.set(prio.get("status","") or "")
        self.deadline_var.set(prio.get("deadline","") or "")
        self.est_days_var.set(str(prio.get("est_days","") or "0"))

        dims = prio.get("dimensions", {}) or {}
        for d in self._prio()["dimensions"]:
            self.dim_vars[d].set(str(dims.get(d, 0)))

        deps = prio.get("dependencies", []) or []
        self.deps_var.set(" ".join(deps))

        ts = prio.get("type_specific", {}) or {}
        self.type_specific_txt.delete("1.0","end")
        self.type_specific_txt.insert("1.0", json.dumps(ts, ensure_ascii=False, indent=2))

        comp = prio.get("computed", {}) or {}
        self.score_lbl.configure(text=f"Score: {comp.get('score','—')}")
        self.ready_lbl.configure(text=f"Ready: {comp.get('ready','—')}")

    def gather_form_to_json(self) -> dict:
        data = dict(self.project_doc or {})
        data["visibility"] = self.visibility_var.get() or data.get("visibility", "")
        data["title"] = self.title_var.get() or data.get("title", "")
        data["summary"] = self.summary_txt.get("1.0", "end").strip()
        data["tags"] = [t for t in self.tags_var.get().split() if t]
        data["category"] = self.category_var.get() or data.get("category", "")
        data["mediums"] = [m for m in self.mediums_var.get().split() if m]
        reviews_text = self.reviews_txt.get("1.0", "end").strip()
        data["reviews"] = [line for line in reviews_text.splitlines() if line]

        resources = []
        for iid in self.res_tree.get_children():
            t, l, u = self.res_tree.item(iid, "values")
            resources.append({"type": t, "label": l, "url": u})
        data["resources"] = resources

        rv_display = self.reviewed_label.cget("text")
        if self.set_review_on_save.get():
            data["reviewed"] = now_iso()
            self.reviewed_label.configure(text=data["reviewed"])
        else:
            data["reviewed"] = False if rv_display == "false" else rv_display

        data["updatedAt"] = now_iso()
        if "createdAt" not in data:
            data["createdAt"] = data["updatedAt"]

        # prioritization block
        ptype = self.ptype_var.get().strip() or "other"
        pstatus = self.pstatus_var.get().strip() or "idea"
        deadline = self.deadline_var.get().strip() or None
        try:
            est_days = float(self.est_days_var.get().strip() or "0")
        except ValueError:
            est_days = 0.0

        dims = {d: float(self.dim_vars[d].get() or 0) for d in self._prio()["dimensions"]}
        try:
            tspec = json.loads(self.type_specific_txt.get("1.0","end").strip() or "{}")
        except Exception:
            tspec = {}
        deps = [x for x in self.deps_var.get().split() if x]

        score = self.compute_score_cfg(ptype, dims)
        ready = self.compute_ready_cfg(dims, deps)

        prio = {
            "type": ptype,
            "status": pstatus,
            "deadline": deadline,
            "est_days": est_days,
            "dimensions": dims,
            "dependencies": deps,
            "type_specific": tspec,
            "computed": {"score": score, "ready": ready}
        }
        data["prioritization"] = prio
        return data

    # ----- Tags ops -----
    def refresh_global_tags_listbox(self):
        self.tags_list.delete(0, "end")
        for t in sorted(self.all_tags, key=str.lower):
            self.tags_list.insert("end", t)

    def add_selected_tag(self):
        sel = self.tags_list.curselection()
        if not sel: return
        tag = self.tags_list.get(sel[0])
        parts = [t for t in self.tags_var.get().split() if t]
        if tag not in parts:
            parts.append(tag)
            self.tags_var.set(" ".join(parts))

    def remove_last_tag(self):
        parts = [t for t in self.tags_var.get().split() if t]
        if parts:
            parts.pop()
            self.tags_var.set(" ".join(parts))

    def apply_tags_field(self):
        pass

    # ----- Reviewed actions -----
    def mark_reviewed_now(self):
        val = now_iso()
        self.reviewed_label.configure(text=val)

    def mark_unreviewed(self):
        self.reviewed_label.configure(text="false")

    # ----- Resources quick add -----
    def add_quick_resource(self):
        url = self.quick_url.get().strip()
        if not url:
            messagebox.showerror("Resource", "URL required")
            return
        label = self.quick_label.get().strip() or domain_from_url(url)
        rtype = guess_resource_type(url)
        self.res_tree.insert("", "end", values=(rtype, label, url))
        self.quick_url.delete(0, "end")
        self.quick_label.delete(0, "end")

    def add_bulk_resources(self):
        text = self.bulk_csv.get("1.0", "end").strip()
        if not text:
            return
        added = 0
        for line in text.splitlines():
            parts = self._split_csv(line)
            if not parts:
                continue
            if len(parts) == 1:
                url = parts[0]
                label = domain_from_url(url)
                rtype = guess_resource_type(url)
            elif len(parts) == 2:
                rtype = guess_resource_type(parts[1])
                label = parts[0]
                url = parts[1]
            else:
                rtype, label, url = parts[:3]
                if rtype not in self.cfg["resource_types"]:
                    rtype = guess_resource_type(url)
            if not url:
                continue
            self.res_tree.insert("", "end", values=(rtype, label, url))
            added += 1
        if added:
            messagebox.showinfo("Resources", f"Added {added} resource(s).")
        self.bulk_csv.delete("1.0", "end")

    @staticmethod
    def _split_csv(s: str):
        if not s.strip(): return None
        out, buf, q = [], [], False
        i = 0
        while i < len(s):
            ch = s[i]
            if ch == '"':
                q = not q
            elif ch == ',' and not q:
                out.append("".join(buf).strip())
                buf = []
                i += 1
                continue
            buf.append(ch)
            i += 1
        out.append("".join(buf).strip())
        out = [x[1:-1] if len(x)>=2 and x[0]=='"' and x[-1]=='"' else x for x in out]
        return [x for x in out if x or x == ""]

    # ----- Save -----
    def save_current_json(self):
        if not (self.current_domain and self.current_project):
            messagebox.showwarning("Save", "No project selected")
            return
        vis = self.visibility_var.get().strip()
        if vis and vis not in self.cfg["visibility"]:
            messagebox.showerror("Validation", f"visibility must be one of {self.cfg['visibility']}")
            return

        doc = self.gather_form_to_json()
        pj = project_json_path(self.root_dir, self.current_domain, self.current_project)
        if not pj.parent.exists():
            messagebox.showerror("Save", f"Directory missing: {pj.parent}")
            return
        try:
            save_json_file(pj, doc)
            self.project_doc = doc
            messagebox.showinfo("Saved", f"Updated {pj}")
            self.scan_root()
            self._reselect_current()
        except Exception as e:
            messagebox.showerror("Save error", str(e))

    def _reselect_current(self):
        if not (self.current_domain and self.current_project):
            return
        for d_iid in self.tree.get_children(""):
            if self.tree.item(d_iid, "text") == self.current_domain:
                for p_iid in self.tree.get_children(d_iid):
                    label = self.tree.item(p_iid, "text")
                    if label.startswith(self.current_project):
                        self.tree.selection_set(p_iid)
                        self.tree.focus(p_iid)
                        self.tree.see(p_iid)
                        return

    # ----- Prioritization actions -----
    def compute_priority_now(self):
        ptype = self.ptype_var.get().strip() or "other"
        dims = {d: float(self.dim_vars[d].get() or 0) for d in self._prio()["dimensions"]}
        deps = [x for x in self.deps_var.get().split() if x]
        score = self.compute_score_cfg(ptype, dims)
        ready = self.compute_ready_cfg(dims, deps)
        self.score_lbl.configure(text=f"Score: {score}")
        self.ready_lbl.configure(text=f"Ready: {ready}")

    def export_ready_queue(self):
        if not self.root_dir:
            messagebox.showwarning("Export", "Select a root directory first")
            return

        items = []
        for domain_path in list_dirs(self.root_dir):
            for proj_path in list_dirs(domain_path):
                pj = project_json_path(self.root_dir, domain_path.name, proj_path.name)
                if not pj.exists():
                    continue
                try:
                    data = load_json_file(pj)
                except Exception:
                    continue
                pr = data.get("prioritization", {}) or {}
                ptype = pr.get("type","other")
                dims = pr.get("dimensions", {}) or {}
                for d in self._prio()["dimensions"]:
                    dims.setdefault(d, 0)
                deps = pr.get("dependencies", []) or []
                score = self.compute_score_cfg(ptype, dims)
                ready = self.compute_ready_cfg(dims, deps)
                computed = {"score": score, "ready": ready}
                entry = {
                    "id": f"{domain_path.name}/{proj_path.name}",
                    "domain": domain_path.name,
                    "project": proj_path.name,
                    "title": data.get("title") or proj_path.name,
                    "prioritization": {
                        "type": ptype,
                        "status": pr.get("status","idea"),
                        "deadline": pr.get("deadline"),
                        "est_days": pr.get("est_days", 0),
                        "dimensions": dims,
                        "dependencies": deps,
                        "computed": computed
                    }
                }
                items.append(entry)

        def _get_field(obj, dotted):
            cur = obj
            for part in dotted.split("."):
                if isinstance(cur, dict):
                    cur = cur.get(part)
                else:
                    cur = None
                if cur is None: break
            return cur

        qs = self._prio()["queue_sort"]
        # primary sorts
        for key_dir in reversed(qs):
            key = key_dir["key"]
            desc = key_dir.get("direction","desc") == "desc"
            items.sort(key=lambda it: _get_field(it["prioritization"], key) or 0, reverse=desc)

        # tiebreakers
        tbs = self._prio()["tiebreakers"]
        def _tb_key(it):
            pr = it["prioritization"]
            k = []
            for tb in tbs:
                val = _get_field(it, tb) if not tb.startswith("dimensions.") else _get_field(pr, tb)
                k.append((val is None, val))
            return k
        items.sort(key=_tb_key)

        out = {
            "generatedAt": now_iso(),
            "root": str(self.root_dir),
            "queue_rules": {"sort": qs, "tiebreakers": tbs},
            "items": items
        }

        out_path = self.root_dir / "ready_queue.json"
        try:
            save_json_file(out_path, out)
            messagebox.showinfo("Export", f"Wrote {out_path}")
        except Exception as e:
            messagebox.showerror("Export error", str(e))

if __name__ == "__main__":
    App().mainloop()
