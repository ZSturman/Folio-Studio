import os, re, json, shutil, tkinter as tk
from tkinter import ttk, filedialog, simpledialog, messagebox
from pathlib import Path
from datetime import datetime
from typing import Optional, Any, Dict, List, Tuple

# ----------------- Utility -----------------

def slugify(name: str) -> str:
    s = name.strip().lower()
    s = re.sub(r"[^\w\s-]", "", s)
    s = re.sub(r"[\s-]+", "_", s).strip("_")
    return s or "untitled"

def iso(ts: float) -> str:
    return datetime.fromtimestamp(ts).astimezone().isoformat()

IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".bmp", ".tiff"}

def detect_thumbnail(dirpath: Path) -> Optional[str]:
    for p in sorted(dirpath.iterdir()):
        if p.is_file() and p.stem.lower() == "thumbnail" and p.suffix.lower() in IMAGE_EXTS:
            return p.name
    for p in sorted(dirpath.iterdir()):
        if p.is_file() and p.suffix.lower() in IMAGE_EXTS:
            return p.name
    return None

def read_summary_from_overview(md_path: Path) -> str:
    try:
        for line in md_path.read_text(encoding="utf-8").splitlines():
            line = line.strip()
            if line and not line.startswith("# "):
                return line
        return ""
    except FileNotFoundError:
        return ""

def get_recursive_timestamps(dirpath: Path) -> tuple[float, float]:
    oldest_ctime = float('inf')
    newest_mtime = 0.0
    for root, _, files in os.walk(dirpath):
        for fname in files:
            fpath = Path(root) / fname
            try:
                st = fpath.stat()
                if st.st_ctime < oldest_ctime: oldest_ctime = st.st_ctime
                if st.st_mtime > newest_mtime: newest_mtime = st.st_mtime
            except Exception:
                pass
    if oldest_ctime == float('inf'):
        st = dirpath.stat()
        oldest_ctime = st.st_ctime
        newest_mtime = st.st_mtime
    return oldest_ctime, newest_mtime

def default_project_obj(domain: str, title: str, summary: str, thumbnail: Optional[str], is_idea: bool, stat: Any) -> dict:
    base = {
        "domain": domain,
        "title": title,
        "summary": summary or "",
        "visibility": "private",
        "tags": [],
        "resources": [],
        "createdAt": iso(stat.st_ctime),
        "updatedAt": iso(stat.st_mtime),
    }
    if thumbnail:
        base["thumbnail"] = thumbnail
    if is_idea:
        base.update({"status": "idea"})
        return base
    # choose minimal per-domain defaults; domain can be arbitrary
    base.update({"status": "in_progress", "category": "General"})
    return base

def is_project_dir(d: Path) -> bool:
    return d.is_dir()

# ----------------- Prioritization model -----------------

WEIGHTS = {
    "likelihood_complete": 2.0,
    "personal_benefit": 1.5,
    "societal_benefit": 1.0,
    "moral_alignment": 1.0,
    "goal_alignment": 1.5,
    "flow_potential": 1.0,
    "urgency": 1.0,
    "effort_weeks": -1.0,
    "risk": -1.0,
}
RATING_FIELDS = [
    ("likelihood_complete", 0, 5, "Likelihood you can finish with current skills"),
    ("effort_weeks", 0, 52, "Estimated effort in weeks"),
    ("personal_benefit", 0, 5, "Personal benefit"),
    ("societal_benefit", 0, 5, "Societal or environmental benefit"),
    ("moral_alignment", 0, 5, "Alignment with morals"),
    ("goal_alignment", 0, 5, "Alignment with goals"),
    ("flow_potential", 0, 5, "Flow potential"),
    ("urgency", 0, 5, "Urgency"),
    ("risk", 0, 5, "Risk/unknowns"),
]

def compute_priority_score(pr: Dict[str, Any]) -> float:
    s = 0.0
    for k, w in WEIGHTS.items():
        v = int(pr.get(k, 0))
        if k == "effort_weeks":
            v = max(0, min(52, v))
        s += w * v
    return round(s, 3)

# ----------------- Core filesystem ops -----------------

def run_organize(root: Path, domains: List[str], non_project_dirs: List[str]) -> None:
    root.mkdir(parents=True, exist_ok=True)
    # ensure domain and non-project subdirs
    for d in domains:
        dpath = root / d
        dpath.mkdir(exist_ok=True)
        for np in non_project_dirs:
            (dpath / np).mkdir(exist_ok=True)
    # walk and synthesize project json + overview
    all_projects = []
    for domain_dir in root.iterdir():
        if not domain_dir.is_dir():
            continue
        domain = domain_dir.name
        # candidate dirs: direct subdirs and inside _IDEAS_
        candidates: List[Tuple[Path, bool]] = []
        for child in domain_dir.iterdir():
            if not child.is_dir(): continue
            if child.name == "_IDEAS_":
                for proj in child.iterdir():
                    if proj.is_dir(): candidates.append((proj, True))
            elif child.name in non_project_dirs:
                # not a project container except _IDEAS_ items
                continue
            else:
                candidates.append((child, False))
        for proj_dir, is_idea in candidates:
            if not is_project_dir(proj_dir):
                continue
            title = proj_dir.name
            slug = slugify(title)
            json_path = proj_dir / f"{slug}.json"
            overview_path = proj_dir / "overview.md"
            if not overview_path.exists():
                overview_path.write_text(f"# {title}\n\nBrief overview.\n", encoding="utf-8")
            summary = read_summary_from_overview(overview_path)
            thumb = detect_thumbnail(proj_dir)
            ct, mt = get_recursive_timestamps(proj_dir)
            if not json_path.exists():
                class StatStub:
                    def __init__(self, st_ctime, st_mtime):
                        self.st_ctime = st_ctime
                        self.st_mtime = st_mtime
                base = default_project_obj(domain, title, summary, thumb, is_idea, StatStub(ct, mt))
                json_path.write_text(json.dumps(base, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
            # touch updatedAt in memory for export
            try:
                obj = json.loads(json_path.read_text(encoding="utf-8"))
                obj["updatedAt"] = iso(mt)
                if "thumbnail" not in obj and thumb:
                    obj["thumbnail"] = thumb
                all_projects.append(obj)
            except Exception:
                pass
    # write aggregate for reference
    out_dir = root / "_public"
    out_dir.mkdir(exist_ok=True)
    (out_dir / "projects.json").write_text(json.dumps(all_projects, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

def find_project_jsons(root: Path, non_project_dirs: List[str]) -> List[Path]:
    out: List[Path] = []
    for domain_dir in root.iterdir():
        if not domain_dir.is_dir(): continue
        for p in domain_dir.rglob("*.json"):
            # skip jsons under non-project areas except _IDEAS_ children which are projects-in-waiting
            if any(part in non_project_dirs for part in p.relative_to(domain_dir).parts[:1]) and "_IDEAS_" not in p.parts:
                continue
            out.append(p)
    return out

def load_json(p: Path) -> Dict[str, Any]:
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return {}

def save_json(p: Path, obj: Dict[str, Any]) -> None:
    p.write_text(json.dumps(obj, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

# ----------------- GUI -----------------

class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Projects")
        self.geometry("900x600")
        self.root_var = tk.StringVar()
        self.domains: List[str] = []
        self.non_project_dirs: List[str] = ["_IDEAS_", "_INSPIRATION_"]

        top = ttk.Frame(self); top.pack(fill="x", padx=10, pady=10)
        ttk.Label(top, text="Project Directory:").pack(side="left")
        entry = ttk.Entry(top, textvariable=self.root_var, width=70)
        entry.pack(side="left", padx=6)
        ttk.Button(top, text="Browse", command=self.browse_dir).pack(side="left")
        self.root_var.trace_add("write", lambda *_: self._update_button_state())

        btns = ttk.Frame(self); btns.pack(fill="x", padx=10, pady=10)
        self.btn_org = ttk.Button(btns, text="ORGANIZE", command=self.on_organize, state="disabled")
        self.btn_pri = ttk.Button(btns, text="PRIORITIZE", command=self.on_prioritize, state="disabled")
        self.btn_exe = ttk.Button(btns, text="EXECUTE", command=self.on_execute, state="disabled")
        for w in (self.btn_org, self.btn_pri, self.btn_exe):
            w.pack(side="left", padx=6)

        # Left: domains and tools
        main = ttk.Panedwindow(self, orient="horizontal"); main.pack(fill="both", expand=True, padx=10, pady=10)
        left = ttk.Frame(main); right = ttk.Frame(main)
        main.add(left, weight=1); main.add(right, weight=2)

        # left controls
        ttk.Label(left, text="Domains").pack(anchor="w")
        self.domains_list = tk.Listbox(left, height=8); self.domains_list.pack(fill="x")
        lbtns = ttk.Frame(left); lbtns.pack(fill="x", pady=4)
        ttk.Button(lbtns, text="Add Domain", command=self.add_domain).pack(side="left")
        ttk.Button(lbtns, text="Remove", command=self.remove_domain).pack(side="left", padx=6)

        ttk.Separator(left, orient="horizontal").pack(fill="x", pady=8)
        ttk.Label(left, text="Non-Project Subdirs").pack(anchor="w")
        self.np_var = tk.StringVar(value=self.non_project_dirs)
        self.np_list = tk.Listbox(left, listvariable=self.np_var, height=6); self.np_list.pack(fill="x")
        npbtns = ttk.Frame(left); npbtns.pack(fill="x", pady=4)
        ttk.Button(npbtns, text="Add", command=self.add_nonproject).pack(side="left")
        ttk.Button(npbtns, text="Remove", command=self.remove_nonproject).pack(side="left", padx=6)

        ttk.Separator(left, orient="horizontal").pack(fill="x", pady=8)
        ttk.Label(left, text="IDEAS → PROJECT").pack(anchor="w")
        ttk.Button(left, text="Promote selected idea", command=self.promote_idea).pack(fill="x")

        ttk.Separator(left, orient="horizontal").pack(fill="x", pady=8)
        ttk.Label(left, text="INSPIRATION symlink").pack(anchor="w")
        ttk.Button(left, text="Create symlink…", command=self.create_symlink).pack(fill="x")

        # right panel: file tree + markdown editor
        right_top = ttk.Frame(right); right_top.pack(fill="both", expand=True)
        self.tree = ttk.Treeview(right_top, columns=("type",), show="tree headings", selectmode="browse")
        self.tree.heading("#0", text="Path"); self.tree.heading("type", text="Type")
        self.tree.column("type", width=100, anchor="center")
        self.tree.pack(side="left", fill="both", expand=True)
        vsb = ttk.Scrollbar(right_top, orient="vertical", command=self.tree.yview)
        self.tree.configure(yscroll=vsb.set); vsb.pack(side="right", fill="y")
        self.tree.bind("<<TreeviewSelect>>", self.on_select_path)

        editor_bar = ttk.Frame(right); editor_bar.pack(fill="x", pady=4)
        ttk.Button(editor_bar, text="New Markdown in selection", command=self.new_markdown).pack(side="left")
        ttk.Button(editor_bar, text="Open Markdown for edit", command=self.open_markdown).pack(side="left", padx=6)
        ttk.Button(editor_bar, text="Save", command=self.save_markdown).pack(side="left")

        self.md_text = tk.Text(right, wrap="word"); self.md_text.pack(fill="both", expand=True)
        self.current_md_path: Optional[Path] = None

    # ---------- UI helpers ----------
    def _update_button_state(self):
        p = Path(self.root_var.get().strip())
        enabled = p.exists() and p.is_dir()
        state = "normal" if enabled else "disabled"
        self.btn_org.config(state=state)
        self.btn_pri.config(state=state)
        self.btn_exe.config(state=state)
        if enabled:
            self.refresh_tree()

    def browse_dir(self):
        d = filedialog.askdirectory()
        if d:
            self.root_var.set(d)
            self.load_domains_from_fs()

    def load_domains_from_fs(self):
        root = Path(self.root_var.get())
        if not root.exists(): return
        self.domains = [p.name for p in root.iterdir() if p.is_dir()]
        self.domains_list.delete(0, tk.END)
        for d in self.domains:
            self.domains_list.insert(tk.END, d)
        self.refresh_tree()

    def refresh_tree(self):
        self.tree.delete(*self.tree.get_children())
        root = Path(self.root_var.get().strip())
        if not root.exists(): return
        def add_dir(node, p: Path):
            kind = "dir"
            nid = self.tree.insert(node, "end", text=p.name, values=(kind,))
            try:
                for c in sorted(p.iterdir(), key=lambda x: (not x.is_dir(), x.name.lower())):
                    if c.is_dir():
                        add_dir(nid, c)
                    else:
                        self.tree.insert(nid, "end", text=c.name, values=("file",))
            except PermissionError:
                pass
        add_dir("", root)

    # ---------- Organize ----------
    def add_domain(self):
        name = simpledialog.askstring("Add Domain", "Domain name (e.g. Technology, Expository, Creative):")
        if not name: return
        if name in self.domains: return
        self.domains.append(name)
        self.domains_list.insert(tk.END, name)

    def remove_domain(self):
        sel = self.domains_list.curselection()
        if not sel: return
        name = self.domains_list.get(sel[0])
        self.domains = [d for d in self.domains if d != name]
        self.domains_list.delete(sel[0])

    def add_nonproject(self):
        name = simpledialog.askstring("Add non-project folder", "Folder name (e.g. _IDEAS_, _INSPIRATION_):")
        if not name: return
        vals = list(self.np_var.get())
        if isinstance(vals, str): vals = vals.strip("[]").split(",")
        cur = list(self.non_project_dirs)
        if name not in cur:
            cur.append(name)
            self.non_project_dirs = cur
            self.np_var.set(cur)

    def remove_nonproject(self):
        sel = self.np_list.curselection()
        if not sel: return
        name = self.np_list.get(sel[0])
        if name in self.non_project_dirs:
            self.non_project_dirs.remove(name)
            self.np_var.set(self.non_project_dirs)

    def on_organize(self):
        root = Path(self.root_var.get().strip())
        if not root.exists():
            if messagebox.askyesno("Create", f"Create directory?\n{root}"):
                root.mkdir(parents=True, exist_ok=True)
            else:
                return

        # detect existing top-level dirs
        existing = [p.name for p in root.iterdir() if p.is_dir()]
        use_existing = []
        if existing:
            use = messagebox.askyesno("Existing Folders", "Use existing top-level folders as domains?")
            if use:
                use_existing = existing

        domains = sorted(set(use_existing or self.domains or ["Technology", "Expository", "Creative"]))
        # let user edit domains
        edited = simpledialog.askstring("Domains", "Comma-separated domains:", initialvalue=",".join(domains))
        if edited is None: return
        domains = [d.strip() for d in edited.split(",") if d.strip()]

        # prompt for non-project subdirs
        np_init = ",".join(self.non_project_dirs)
        np_edit = simpledialog.askstring("Non-project subdirs", "Comma-separated non-project subdirs:",
                                         initialvalue=np_init)
        if np_edit is None: return
        non_project = [x.strip() for x in np_edit.split(",") if x.strip()]
        self.non_project_dirs = non_project
        self.np_var.set(non_project)
        self.domains = domains
        self.domains_list.delete(0, tk.END)
        for d in domains: self.domains_list.insert(tk.END, d)

        # create folders and run organize
        run_organize(root, domains, non_project)
        self.refresh_tree()
        messagebox.showinfo("Organize", "Folder scaffolding created and project JSONs synthesized.")

    # ---------- IDEAS promote ----------
    def promote_idea(self):
        root = Path(self.root_var.get().strip())
        if not root.exists(): return
        # choose domain
        if not self.domains:
            self.load_domains_from_fs()
        if not self.domains:
            messagebox.showerror("No domains", "No domains to scan.")
            return
        domain = simpledialog.askstring("Promote", f"Domain to scan for _IDEAS_?\nOptions: {', '.join(self.domains)}")
        if not domain: return
        dpath = root / domain / "_IDEAS_"
        if not dpath.exists():
            messagebox.showerror("Missing", f"No _IDEAS_ in {domain}")
            return
        ideas = [p for p in dpath.iterdir() if p.is_dir()]
        if not ideas:
            messagebox.showinfo("Empty", "No idea folders found.")
            return
        names = [p.name for p in ideas]
        choice = simpledialog.askstring("Select idea", f"Type exact name:\n{', '.join(names)}")
        if not choice: return
        src = dpath / choice
        dst = root / domain / choice
        if not src.exists():
            messagebox.showerror("Not found", "Idea not found.")
            return
        if dst.exists():
            messagebox.showerror("Exists", "Target already exists.")
            return
        shutil.move(str(src), str(dst))
        self.refresh_tree()
        messagebox.showinfo("Promoted", f"{choice} moved to {domain} as a project.")

    # ---------- Inspiration symlink ----------
    def create_symlink(self):
        root = Path(self.root_var.get().strip())
        if not root.exists(): return
        # pick file
        dom = simpledialog.askstring("Symlink", f"Domain for _INSPIRATION_ source:")
        if not dom: return
        insp = root / dom / "_INSPIRATION_"
        if not insp.exists():
            messagebox.showerror("Missing", f"No _INSPIRATION_ in {dom}")
            return
        src = filedialog.askopenfilename(initialdir=str(insp), title="Pick source file under _INSPIRATION_")
        if not src: return
        # pick target folder
        target = filedialog.askdirectory(initialdir=str(root), title="Pick target folder to place link")
        if not target: return
        src_p = Path(src)
        dst_p = Path(target) / src_p.name
        try:
            if hasattr(os, "symlink"):
                os.symlink(src_p, dst_p, target_is_directory=src_p.is_dir())
            else:
                # fallback: copy if symlink unsupported
                if src_p.is_dir(): shutil.copytree(src_p, dst_p)
                else: shutil.copy2(src_p, dst_p)
            messagebox.showinfo("Symlink", f"Linked: {dst_p.name}")
        except Exception as e:
            messagebox.showerror("Error", str(e))
        self.refresh_tree()

    # ---------- Markdown editor ----------
    def selection_path(self) -> Optional[Path]:
        sel = self.tree.selection()
        if not sel: return None
        parts = []
        node = sel[0]
        while node:
            parts.append(self.tree.item(node, "text"))
            node = self.tree.parent(node)
        parts.reverse()
        p = Path(self.root_var.get().strip())
        for part in parts[1:]:
            p = p / part
        return p

    def on_select_path(self, _):
        p = self.selection_path()
        if not p or not p.is_file(): return
        if p.suffix.lower() in {".md", ".markdown"}:
            self.current_md_path = p
            try:
                self.md_text.delete("1.0", tk.END)
                self.md_text.insert("1.0", p.read_text(encoding="utf-8"))
            except Exception as e:
                messagebox.showerror("Read error", str(e))

    def new_markdown(self):
        p = self.selection_path()
        if not p: return
        dirp = p if p.is_dir() else p.parent
        name = simpledialog.askstring("New markdown", "Filename (e.g. notes.md):")
        if not name: return
        path = dirp / name
        if path.exists():
            messagebox.showerror("Exists", "File already exists.")
            return
        path.write_text("# Title\n\n", encoding="utf-8")
        self.refresh_tree()

    def open_markdown(self):
        p = filedialog.askopenfilename(initialdir=self.root_var.get(), filetypes=[("Markdown","*.md *.markdown")])
        if not p: return
        self.current_md_path = Path(p)
        self.md_text.delete("1.0", tk.END)
        self.md_text.insert("1.0", self.current_md_path.read_text(encoding="utf-8"))

    def save_markdown(self):
        if not self.current_md_path:
            messagebox.showinfo("No file", "Open a markdown file first.")
            return
        self.current_md_path.write_text(self.md_text.get("1.0", tk.END), encoding="utf-8")
        messagebox.showinfo("Saved", f"Saved {self.current_md_path.name}")

    # ---------- Prioritize ----------
    def on_prioritize(self):
        root = Path(self.root_var.get().strip())
        if not root.exists(): return
        jsons = find_project_jsons(root, self.non_project_dirs)
        if not jsons:
            messagebox.showinfo("None", "No project JSONs found. Run ORGANIZE first.")
            return
        for jp in jsons:
            obj = load_json(jp)
            if not obj or not isinstance(obj, dict): continue
            title = obj.get("title", jp.parent.name)
            pr = dict(obj.get("prioritization") or {})
            dlg = PrioritizeDialog(self, title, pr)
            self.wait_window(dlg)
            if not dlg.result:  # user cancelled
                continue
            pr = dlg.result
            pr["score"] = compute_priority_score(pr)
            obj["prioritization"] = pr
            save_json(jp, obj)
        messagebox.showinfo("Prioritize", "Updated prioritization in project JSONs.")

    # ---------- Execute / Kanban ----------
    def on_execute(self):
        root = Path(self.root_var.get().strip())
        if not root.exists(): return
        jsons = find_project_jsons(root, self.non_project_dirs)
        items: List[Tuple[Path, Dict[str, Any]]] = []
        for jp in jsons:
            obj = load_json(jp)
            if not obj: continue
            pr = obj.get("prioritization", {})
            score = pr.get("score", 0.0)
            items.append((jp, obj))
        if not items:
            messagebox.showinfo("No projects", "Nothing to execute.")
            return
        items.sort(key=lambda t: t[1].get("prioritization", {}).get("score", 0.0), reverse=True)
        # pick a project
        names = [f"{o.get('title','<untitled>')}  [score={o.get('prioritization',{}).get('score',0)}]" for _, o in items]
        choice = simpledialog.askinteger("Select project", "Enter number:\n" + "\n".join(f"{i+1}. {n}" for i, n in enumerate(names)))
        if not choice or choice < 1 or choice > len(items): return
        jp, obj = items[choice - 1]
        # ensure kanban and defaults by type
        if "kanban" not in obj or not isinstance(obj["kanban"], dict):
            obj["kanban"] = {"Backlog": [], "Doing": [], "Blocked": [], "Done": []}
            # seed by rough type
            dom = obj.get("domain","")
            if dom.lower().startswith("tech"):
                seeds = ["Setup repo", "Define MVP", "Implement core", "Write tests", "Package/Deploy"]
            elif dom.lower().startswith("expos"):
                seeds = ["Outline", "Draft", "Edit", "Figures", "Publish"]
            elif dom.lower().startswith("creat"):
                seeds = ["Ideate", "Sketch", "Produce", "Revise", "Release"]
            else:
                seeds = ["Define scope", "Plan", "Execute", "Review", "Close"]
            obj["kanban"]["Backlog"] = [{"title": t, "desc": ""} for t in seeds]
        KanbanDialog(self, obj, on_save=lambda updated: save_json(jp, updated))

# ---------- Prioritize dialog ----------

class PrioritizeDialog(tk.Toplevel):
    def __init__(self, master, title: str, init: Dict[str, Any]):
        super().__init__(master)
        self.title(f"PRIORITIZE — {title}")
        self.resizable(False, False)
        self.result: Optional[Dict[str, Any]] = None
        frm = ttk.Frame(self, padding=10); frm.pack(fill="both", expand=True)
        self.vars: Dict[str, tk.StringVar] = {}
        for i, (key, lo, hi, label) in enumerate(RATING_FIELDS):
            ttk.Label(frm, text=f"{label} ({lo}-{hi})").grid(row=i, column=0, sticky="w", pady=2)
            v = tk.StringVar(value=str(init.get(key, "")))
            e = ttk.Entry(frm, textvariable=v, width=6); e.grid(row=i, column=1, sticky="w")
            self.vars[key] = v
        ttk.Label(frm, text="Notes").grid(row=len(RATING_FIELDS), column=0, sticky="nw", pady=4)
        self.notes = tk.Text(frm, width=40, height=4)
        self.notes.grid(row=len(RATING_FIELDS), column=1, sticky="w")
        self.notes.insert("1.0", init.get("notes",""))
        btns = ttk.Frame(frm); btns.grid(row=len(RATING_FIELDS)+1, column=0, columnspan=2, pady=8)
        ttk.Button(btns, text="Cancel", command=self.destroy).pack(side="left", padx=6)
        ttk.Button(btns, text="Save", command=self._save).pack(side="left")
        self.grab_set()
        self.focus()

    def _save(self):
        out: Dict[str, Any] = {}
        try:
            for key, lo, hi, _ in RATING_FIELDS:
                val = int(self.vars[key].get() or 0)
                if val < lo or val > hi:
                    messagebox.showerror("Invalid", f"{key} must be {lo}-{hi}")
                    return
                out[key] = val
        except ValueError:
            messagebox.showerror("Invalid", "All fields must be integers.")
            return
        out["notes"] = self.notes.get("1.0", tk.END).strip()
        self.result = out
        self.destroy()

# ---------- Kanban dialog ----------

class KanbanDialog(tk.Toplevel):
    COLS = ["Backlog", "Doing", "Blocked", "Done"]
    def __init__(self, master, obj: Dict[str, Any], on_save):
        super().__init__(master)
        self.title(f"EXECUTE — {obj.get('title')}")
        self.geometry("900x500")
        self.obj = obj
        self.on_save = on_save

        main = ttk.Frame(self, padding=8); main.pack(fill="both", expand=True)
        self.lists: Dict[str, tk.Listbox] = {}
        colframe = ttk.Frame(main); colframe.pack(fill="both", expand=True)

        for i, col in enumerate(self.COLS):
            pane = ttk.Frame(colframe, borderwidth=1, relief="groove")
            pane.grid(row=0, column=i, sticky="nsew", padx=4, pady=4)
            colframe.grid_columnconfigure(i, weight=1)
            ttk.Label(pane, text=col).pack(anchor="center")
            lb = tk.Listbox(pane, height=18)
            lb.pack(fill="both", expand=True)
            self.lists[col] = lb
            for t in self.obj["kanban"].get(col, []):
                lb.insert(tk.END, t.get("title","<untitled>"))

        # controls
        ctr = ttk.Frame(main); ctr.pack(fill="x", pady=6)
        ttk.Button(ctr, text="Add task", command=self.add_task).pack(side="left")
        ttk.Button(ctr, text="Edit task", command=self.edit_task).pack(side="left", padx=6)
        ttk.Button(ctr, text="Delete", command=self.del_task).pack(side="left")
        ttk.Button(ctr, text="Move →", command=lambda: self.move_task(1)).pack(side="left", padx=12)
        ttk.Button(ctr, text="← Move", command=lambda: self.move_task(-1)).pack(side="left")

        ttk.Button(ctr, text="Save", command=self.save).pack(side="right")
        ttk.Button(ctr, text="Close", command=self.destroy).pack(side="right", padx=6)

        self.grab_set()
        self.focus()

    def _selected(self) -> Tuple[Optional[str], Optional[int]]:
        for col in self.COLS:
            lb = self.lists[col]
            sel = lb.curselection()
            if sel:
                return col, sel[0]
        return None, None

    def add_task(self):
        title = simpledialog.askstring("Task", "Title:")
        if not title: return
        desc = simpledialog.askstring("Task", "Description:") or ""
        self.obj["kanban"].setdefault("Backlog", []).append({"title": title, "desc": desc})
        self.lists["Backlog"].insert(tk.END, title)

    def edit_task(self):
        col, idx = self._selected()
        if col is None: return
        task = self.obj["kanban"][col][idx]
        new_title = simpledialog.askstring("Edit", "Title:", initialvalue=task.get("title","")) or task.get("title","")
        new_desc = simpledialog.askstring("Edit", "Description:", initialvalue=task.get("desc","")) or task.get("desc","")
        task["title"] = new_title; task["desc"] = new_desc
        self.lists[col].delete(idx); self.lists[col].insert(idx, new_title)

    def del_task(self):
        col, idx = self._selected()
        if col is None: return
        self.obj["kanban"][col].pop(idx)
        self.lists[col].delete(idx)

    def move_task(self, delta: int):
        col, idx = self._selected()
        if col is None: return
        ci = self.COLS.index(col)
        ni = ci + delta
        if ni < 0 or ni >= len(self.COLS): return
        ncol = self.COLS[ni]
        task = self.obj["kanban"][col].pop(idx)
        self.obj["kanban"].setdefault(ncol, []).append(task)
        self.lists[col].delete(idx)
        self.lists[ncol].insert(tk.END, task.get("title",""))

    def save(self):
        self.on_save(self.obj)
        messagebox.showinfo("Saved", "Kanban saved to project JSON.")

# ----------------- Main -----------------

if __name__ == "__main__":
    App().mainloop()
