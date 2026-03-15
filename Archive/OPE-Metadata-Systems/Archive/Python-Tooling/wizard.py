"""Wizard UI module. Hosts the Wizard class which uses helpers and config.

This file contains the main GUI class but keeps helpers in `o_helpers.py` and
configuration in `config.py` for clarity.
"""
import os
import json
import shutil
import sys
import subprocess
import tkinter as tk
from tkinter import ttk, filedialog, messagebox
from pathlib import Path
from typing import Optional

from . import config
from .o_helpers import (
    is_ignored_dir, now_iso, list_dirs, list_all_projects,
    project_json_path, load_json_file, save_json_file, guess_resource_type,
    domain_from_url, ensure_unique_name, CONFIGURE_DIR as GLOBAL_CONFIGURE_DIR
)

from .file_viewer import FileViewer

try:
    from PIL import Image, ImageTk
    PIL_AVAILABLE = True
except Exception:
    Image = None
    ImageTk = None
    PIL_AVAILABLE = False


ORDERED_STATUS_PREFERENCE = [
    "idea", "prototype", "alpha", "beta", "scoping", "in_progress", "ready",
    "live", "released_stable", "maintenance", "in_review", "released_preview",
    "released", "published_provisional", "final_published", "completed",
    "needs_review", "needs_refactor", "on_hold",
    "deprecated", "end_of_life", "archived", "cancelled", "scrap_for_parts"
]
DONE_GROUP = {"deprecated", "end_of_life", "archived", "cancelled", "scrap_for_parts"}


class Wizard(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Project Review Wizard")
        self.geometry("1100x700")
        self.minsize(960, 640)

        # State
        self.root_dir: Optional[Path] = None
        self.current_domain: Optional[str] = None
        self.current_project: Optional[str] = None
        self.project_doc: Optional[dict] = None
        self.all_tags: set = set()

        # UI placeholders
        # Create lightweight placeholder widgets / vars so static analyzers
        # and other code can safely reference attributes before the full
        # step UI is rendered. These are not packed, so they won't appear
        # in the layout unless later placed by step builders.
        self.tags_list = tk.Listbox(self, height=0)
        self.res_tree = ttk.Treeview(self)
        self._tiny_widgets = []

        # Common tk variables and placeholders used across steps
        self.status_var = tk.StringVar(value="")
        self.status_cb = None
        self.tags_var = tk.StringVar(value="")

        # Quick resource entry placeholders (widgets will be replaced in step UI)
        self.quick_url = ttk.Entry(self)
        self.quick_label = ttk.Entry(self)
        # The quick_type is a Combobox in the live UI; create a placeholder combobox
        self.quick_type = ttk.Combobox(self, values=[], width=18)
        self.res_preview = ttk.Label(self, text="")

        # Thumbnail placeholders
        self.thumb_status = ttk.Label(self, text="")
        self.thumb_img_label = ttk.Label(self)
        self._thumb_img = None

        # General details placeholders
        self.title_var = tk.StringVar(value="")
        self.summary_txt = tk.Text(self, height=1)
        self.visibility_var = tk.StringVar(value="private")
        self.category_var = tk.StringVar(value="")
        self.creative_genre_var = tk.StringVar(value="")
        self.creative_genres_list = tk.Listbox(self, selectmode='multiple', height=1)
        # creative_genres_list placeholder; creative widgets are built in step_general_details
        # Lightweight UI placeholders so other methods can safely reference
        # common attributes before the full UI is rendered.
        self.content = ttk.Frame(self)
        self.nav_frame = ttk.Frame(self)
        self.back_btn = ttk.Button(self.nav_frame, text="Back", command=lambda: None)
        self.next_btn = ttk.Button(self.nav_frame, text="Next", command=lambda: None)
        self.crumb = ttk.Label(self, text="")
        self.root_var = tk.StringVar(value="")
        self._root_controls_container = ttk.Frame(self)
        self.file_viewer_btn = ttk.Button(self, text="Files", command=lambda: None)
        self.load_status = ttk.Label(self)
        # Tech medium placeholder (may be replaced by Listbox in Technology domain)
        self.tech_medium_var = tk.StringVar(value="")

    def _show_subprocess_result(self, dialog_title: str, script_path: Path, res: object):
        """Display a concise message for a subprocess result.

        If the stdout/stderr is large it will be saved to a .output.log file
        next to the script and the alert will show a short, truncated preview
        with a pointer to the full log.
        """
        out = getattr(res, 'stdout', '') or ''
        err = getattr(res, 'stderr', '') or ''
        rc = getattr(res, 'returncode', 0)
        MAX = 400
        try:
            if rc == 0:
                if len(out) > MAX:
                    try:
                        log_path = script_path.parent / f"{script_path.name}.output.log"
                        with open(log_path, 'w', encoding='utf-8') as lf:
                            lf.write(out)
                        preview = out[:MAX].rstrip() + "\n\n... (truncated)"
                        messagebox.showinfo(dialog_title, f"{script_path.name} completed successfully\n\n{preview}\n\nFull output saved to: {log_path}")
                    except Exception:
                        preview = out[:MAX].rstrip() + "\n\n... (truncated)"
                        messagebox.showinfo(dialog_title, f"{script_path.name} completed successfully\n\n{preview}\n\n(Full output not writable)")
                else:
                    # Short output - show inline
                    msg = out.strip() or f"{script_path.name} completed successfully"
                    messagebox.showinfo(dialog_title, msg)
            else:
                # Failure - prefer stderr, otherwise stdout
                content = err.strip() or out.strip() or f"Exit code: {rc}"
                if len(content) > MAX:
                    try:
                        log_path = script_path.parent / f"{script_path.name}.error.log"
                        with open(log_path, 'w', encoding='utf-8') as lf:
                            lf.write(content)
                        preview = content[:MAX].rstrip() + "\n\n... (truncated)"
                        messagebox.showerror(dialog_title, f"{script_path.name} failed (code {rc})\n\n{preview}\n\nFull error saved to: {log_path}")
                    except Exception:
                        preview = content[:MAX].rstrip() + "\n\n... (truncated)"
                        messagebox.showerror(dialog_title, f"{script_path.name} failed (code {rc})\n\n{preview}\n\n(Full error not writable)")
                else:
                    messagebox.showerror(dialog_title, f"{script_path.name} failed (code {rc})\n\n{content}")
        except Exception as e:
            try:
                messagebox.showerror(dialog_title, str(e))
            except Exception:
                pass

    # --- Minimal UI helpers to support steps ---
    def clear_content(self):
        """Remove all widgets from the main content frame."""
        try:
            for w in list(self.content.winfo_children()):
                try:
                    w.destroy()
                except Exception:
                    pass
        except Exception:
            pass

    def _show_nav_back(self):
        try:
            self.back_btn.pack(side='left', in_=self.nav_frame)
        except Exception:
            pass

    def _hide_nav_back(self):
        try:
            self.back_btn.pack_forget()
        except Exception:
            pass

    def _show_root_controls(self):
        """Render a minimal root selection control in the reserved container."""
        try:
            c = self._root_controls_container
            # clean slate
            for ch in list(c.winfo_children()):
                try:
                    ch.destroy()
                except Exception:
                    pass
            ttk.Entry(c, textvariable=self.root_var, width=60).pack(side='left', padx=4)
            ttk.Button(c, text="Browse", command=self._choose_root).pack(side='left', padx=4)
            c.pack(fill='x', padx=8, pady=6)
        except Exception:
            pass

    def _choose_root(self):
        try:
            p = filedialog.askdirectory(title="Select root folder")
            if p:
                self.root_dir = Path(p)
                try:
                    self.root_var.set(str(self.root_dir))
                except Exception:
                    pass
        except Exception:
            pass

    def open_file_viewer(self, base: Optional[Path] = None):
        try:
            fv = FileViewer(self, base or self.root_dir)
            fv.show()
        except Exception:
            pass

    def run_undo_prebuild(self):
        """Attempt to locate and run an undo prebuild script, showing results."""
        candidates = []
        try:
            if self.root_dir:
                candidates.append(Path(self.root_dir) / 'undo-pre-build.py')
                candidates.append(Path(self.root_dir) / '_configure_' / 'undo-pre-build.py')
        except Exception:
            pass
        try:
            packaged = Path(__file__).resolve().parent / 'undo-pre-build.py'
            candidates.append(packaged)
        except Exception:
            pass
        try:
            if GLOBAL_CONFIGURE_DIR and GLOBAL_CONFIGURE_DIR.exists():
                candidates.append(GLOBAL_CONFIGURE_DIR / 'undo-pre-build.py')
        except Exception:
            pass

        script = None
        for c in candidates:
            if c.exists():
                script = c
                break

        if script is None:
            try:
                searched = ", ".join(str(p) for p in candidates) or str(self.root_dir)
                messagebox.showwarning('Undo Prebuild', f'No undo-pre-build.py found in any of: {searched}')
            except Exception:
                pass
            return

        try:
            import importlib.util, io, contextlib

            spec = importlib.util.spec_from_file_location("ope_undo_prebuild", str(script))
            if spec and spec.loader:
                mod = importlib.util.module_from_spec(spec)
                spec.loader.exec_module(mod)
                buf_out = io.StringIO()
                buf_err = io.StringIO()
                with contextlib.redirect_stdout(buf_out), contextlib.redirect_stderr(buf_err):
                    if hasattr(mod, 'main'):
                        mod.main([str(self.root_dir) if self.root_dir else None])
                    elif hasattr(mod, 'run'):
                        mod.run()
                    else:
                        raise RuntimeError('No main() in module')
                try:
                    from subprocess import CompletedProcess
                    res = CompletedProcess(args=[str(script)], returncode=0, stdout=buf_out.getvalue(), stderr=buf_err.getvalue())
                except Exception:
                    class _Res:
                        def __init__(self, stdout, stderr, returncode=0):
                            self.stdout = stdout
                            self.stderr = stderr
                            self.returncode = returncode
                    res = _Res(buf_out.getvalue(), buf_err.getvalue(), 0)
                self._show_subprocess_result('Undo Prebuild', script, res)
                return
        except Exception:
            try:
                res = subprocess.run([sys.executable, str(script)], cwd=str(script.parent), capture_output=True, text=True)
                self._show_subprocess_result('Undo Prebuild', script, res)
            except Exception as e:
                try:
                    messagebox.showerror('Undo Prebuild', str(e))
                except Exception:
                    pass

    def show_prebuild_report(self):
        """Display the most recent pre_build_log.json — prefer the selected root."""
        if not self.root_dir:
            try:
                messagebox.showwarning('Prebuild Report', 'Select a root folder first')
            except Exception:
                pass
            return

        root_log = Path(self.root_dir) / 'pre_build_log.json'
        module_log = Path(__file__).resolve().parent / 'pre_build_log.json'
        target = root_log if root_log.exists() else (module_log if module_log.exists() else None)
        if not target:
            try:
                messagebox.showinfo('Prebuild Report', 'No prebuild log found in the selected root or package.')
            except Exception:
                pass
            return

        try:
            text = target.read_text(encoding='utf-8')
        except Exception as e:
            try:
                messagebox.showerror('Prebuild Report', f'Failed to read log: {e}')
            except Exception:
                pass
            return

        try:
            win = tk.Toplevel(self)
            win.title(f'Prebuild Report — {target.name}')
            txt = tk.Text(win, wrap='none')
            txt.pack(fill='both', expand=True)
            txt.insert('1.0', text)
            txt.config(state='disabled')
        except Exception:
            preview = text[:2000] + ("\n\n... (truncated)" if len(text) > 2000 else "")
            try:
                messagebox.showinfo('Prebuild Report', preview)
            except Exception:
                pass

    def load_first_unreviewed_or_inform(self):
        # Minimal placeholder; full scan code can be migrated later.
        try:
            # Inform user nothing to do in stub
            messagebox.showinfo('Info', 'No unreviewed projects found (stub).')
        except Exception:
            pass

    def load_project(self, domain: str, project: str, doc: Optional[dict] = None):
        self.current_domain = domain
        self.current_project = project
        if doc is None:
            pj = project_json_path(self.root_dir, domain, project)
            doc = load_json_file(pj) if pj.exists() else {}
        self.project_doc = doc
        self.pending_new_project = project
        self.pending_domain = domain
        # Update the displayed root entry to include the selected project so the
        # user can see the full path context (readonly display only).
        try:
            if self.root_dir:
                display = str(Path(self.root_dir) / domain / project)
            else:
                display = f"{domain}/{project}"
            try:
                if hasattr(self, 'root_var'):
                    self.root_var.set(display)
            except Exception:
                pass
        except Exception:
            pass

        # Show the files button now that a project has been selected
        try:
            if getattr(self, 'file_viewer_btn', None) is not None and not self.file_viewer_btn.winfo_ismapped():
                self.file_viewer_btn.pack(side='right')
        except Exception:
            pass

    def start_wizard_for_current(self):
        # Full startup: build the wizard steps for the current project and
        # show the first step. This fixes the case where loading a project
        # dropped the UI back to the welcome screen.
        self.step_idx = 0
        if self.project_doc is None:
            self.project_doc = {}
        try:
            self.build_steps()
        except Exception:
            # Fallback to a minimal sequence
            self.steps = [self.show_welcome]
        # Ensure we start at the first step and render it
        try:
            self.step_idx = 0
            self.update_nav()
            self._show_nav_back()
        except Exception:
            pass
        if getattr(self, 'steps', None):
            try:
                # Call the first step function to render the UI
                self.steps[0]()
            except Exception:
                try:
                    self.show_welcome()
                except Exception:
                    pass

    def update_nav(self):
        try:
            self.back_btn.config(state="normal" if self.step_idx > 0 else "disabled")
            self.next_btn.config(state="normal")
        except Exception:
            pass

    def _update_crumb(self, override_label: Optional[str] = None):
        """Set a consistent breadcrumb like 'Step X of Y: <Label>'.

        If project/domain are available the breadcrumb is prefixed with
        'Project: domain/project • '. The label is derived from the
        current step function name unless `override_label` is provided.
        """
        try:
            if not getattr(self, 'crumb', None):
                return
            steps = getattr(self, 'steps', []) or []
            total = len(steps)
            if total == 0:
                self.crumb.config(text="")
                return
            idx = (self.step_idx + 1) if isinstance(self.step_idx, int) else 1
            # Map step function names to friendly short labels
            title_map = {
                'step_status_choice': 'Status',
                'step_status_specific': 'Details',
                'step_general_details': 'Details',
                'step_priority': 'Priority',
                'step_tags_resources': 'Tags',
                'step_resources': 'Resources',
                'step_thumbnail': 'Thumbnail',
                'step_save_and_next': 'Save'
            }
            label = override_label
            if not label:
                try:
                    func = steps[self.step_idx]
                    label = title_map.get(getattr(func, '__name__', ''), getattr(func, '__name__', '').replace('step_', '').replace('_', ' ').title())
                except Exception:
                    label = ''
            proj = f"Project: {str(self.current_domain or '')}/{self.current_project} • " if (self.current_domain and self.current_project) else ""
            self.crumb.config(text=f"{proj}Step {idx} of {total}: {label}")
        except Exception:
            pass

    def next_step(self):
        # minimal: advance to next if available
        if self.step_idx < len(self.steps) - 1:
            self.step_idx += 1
            self.update_nav()
            try:
                self.steps[self.step_idx]()
            except Exception:
                pass

    def prev_step(self):
        if self.step_idx == 0:
            return
        self.step_idx -= 1
        self.update_nav()
        try:
            self.steps[self.step_idx]()
        except Exception:
            pass

    def show_welcome(self):
        self.clear_content()
        try:
            ttk.Label(self.content, text="Select a root folder to begin the review wizard.").pack(anchor="w", padx=8, pady=8)
            # Show the root controls on the welcome screen only.
            if not (self.root_dir and self.root_dir.exists()):
                self._show_root_controls()
            else:
                # If a root is already selected, go straight to domains.
                try:
                    if getattr(self, '_root_controls_container', None) is not None:
                        self._root_controls_container.pack_forget()
                except Exception:
                    pass
            self.next_btn.config(state="disabled")
            self._hide_nav_back()
        except Exception:
            pass

    # Domain selector and listing functions (simplified)
    def show_domain_selector(self):
        self.clear_content()
        f = self.content
        ttk.Label(f, text=f"Root: {str(self.root_dir)}").pack(anchor='w', padx=8, pady=6)
        domains = list_dirs(self.root_dir or Path('.'))
        box = ttk.Frame(f)
        box.pack(fill='x', padx=8, pady=6)
        ttk.Label(box, text="Domains:").pack(anchor='w')
        for d in domains:
            ttk.Button(box, text=d.name, command=(lambda dn=d.name: self.enter_domain(dn))).pack(side='left', padx=6, pady=6)
        # Expose undo/report controls here so they're only visible after a root
        # has been selected and the user is looking at domains/projects.
        bframe = ttk.Frame(f)
        bframe.pack(fill='x', padx=8, pady=6)
        ttk.Button(bframe, text="Build Project Configs", command=self.run_prebuild).pack(side='left', padx=4)
        ttk.Button(bframe, text="Undo Last Prebuild", command=self.run_undo_prebuild).pack(side='left', padx=4)
        ttk.Button(bframe, text="Show Prebuild Report", command=self.show_prebuild_report).pack(side='left', padx=4)

    def enter_domain(self, domain_name: str):
        self.current_domain = domain_name
        dpath = (self.root_dir or Path('.')) / domain_name
        self.clear_content()
        f = self.content
        ttk.Label(f, text=f"Domain: {domain_name}").pack(anchor='w', padx=8, pady=6)
        btns = ttk.Frame(f); btns.pack(fill='x', padx=8, pady=6)
        ideas_dir = dpath / '_IDEAS_'
        if ideas_dir.exists() and ideas_dir.is_dir():
            ttk.Button(btns, text="IDEAS", command=(lambda: self.show_projects_list(ideas_dir))).pack(side='left', padx=6)
        ttk.Button(btns, text="PROJECTS", command=(lambda: self.show_projects_list(dpath))).pack(side='left', padx=6)
        ttk.Button(btns, text="Back to Domains", command=self.show_domain_selector).pack(side='right', padx=6)

    def show_projects_list(self, folder: Path):
        self.clear_content()
        f = self.content
        ttk.Label(f, text=f"Folder: {folder}").pack(anchor='w', padx=8, pady=6)
        listbox = tk.Listbox(f, height=12)
        listbox.pack(fill='both', expand=True, padx=8, pady=6)
        projects = list_dirs(folder)
        for p in projects:
            listbox.insert('end', p.name)

        row = ttk.Frame(f); row.pack(fill='x', padx=8, pady=6)
        def load_selected():
            sel = listbox.curselection()
            if not sel:
                messagebox.showwarning('Select', 'Choose a project')
                return
            pname = listbox.get(sel[0])
            pj = folder / pname / '_project.json'
            if not pj.exists():
                pj = project_json_path(self.root_dir, self.current_domain or folder.name, pname)
            doc = None
            if pj.exists():
                try:
                    doc = load_json_file(pj)
                except Exception:
                    doc = None
            self.load_project(self.current_domain or folder.parent.name, pname, doc)
            self.start_wizard_for_current()

        def load_first_unreviewed():
            try:
                self.load_status.config(text="Scanning projects...")
                self.update_idletasks()
            except Exception:
                pass
            for p in projects:
                pj = folder / p.name / '_project.json'
                if not pj.exists():
                    pj = project_json_path(self.root_dir, self.current_domain or folder.name, p.name)
                if pj.exists():
                    try:
                        data = load_json_file(pj)
                        if data.get('reviewed', False) is False:
                            self.load_project(self.current_domain or folder.parent.name, p.name, data)
                            self.start_wizard_for_current()
                            try:
                                self.load_status.config(text="")
                            except Exception:
                                pass
                            return
                    except Exception:
                        pass
            try:
                self.load_status.config(text="")
            except Exception:
                pass
            messagebox.showinfo('Info', 'No unreviewed projects found in this folder')

        ttk.Button(row, text='Load Selected', command=load_selected).pack(side='left', padx=4)
        ttk.Button(row, text='Load First Unreviewed', command=load_first_unreviewed).pack(side='left', padx=4)
        parent_name = folder.parent.name if folder.parent and folder.parent.name else (self.current_domain or '')
        ttk.Button(row, text='Back', command=(lambda: self.enter_domain(parent_name))).pack(side='right', padx=4)
    def build_steps(self):
        """(Re)build the wizard steps list based on current project_doc state.

        This method updates `self.steps` but does not change `self.step_idx`.
        Call this after mutating status/domain to ensure next steps reflect choices.
        """
        steps = [self.step_status_choice, self.step_status_specific, self.step_general_details]
        cur_status = (self.project_doc or {}).get("status", "")
        if cur_status in ("in_progress", "on_hold"):
            steps.append(self.step_priority)
        steps.append(self.step_tags_resources)
        steps.append(self.step_resources)
        steps.extend([self.step_thumbnail, self.step_save_and_next])
        self.steps = steps
        if self.step_idx >= len(self.steps):
            self.step_idx = max(0, len(self.steps) - 1)

    def on_status_selected(self, event=None):
        try:
            sel_display = self.status_var.get().strip()
            if sel_display == self._STATUS_DIVIDER_LABEL:
                return
        except Exception:
            pass
        self.build_steps()
        self.update_nav()

    def collect_general_state(self):
        state = {}
        try:
            if hasattr(self, "title_var"):
                state["title"] = self.title_var.get()
        except Exception:
            pass
        try:
            if hasattr(self, "summary_txt"):
                state["summary"] = self.summary_txt.get("1.0", "end").strip()
        except Exception:
            pass
        try:
            if hasattr(self, "visibility_var"):
                state["visibility"] = self.visibility_var.get()
        except Exception:
            pass
        try:
            if hasattr(self, "category_var"):
                state["category"] = self.category_var.get()
        except Exception:
            pass
        try:
            # Support either a multi-select Listbox (self.tech_medium_list) or
            # the older single-value tech_medium_var for backward compatibility.
            if hasattr(self, "tech_medium_list") and getattr(self, 'tech_medium_list', None) is not None:
                try:
                    state["tech_medium"] = [self.tech_medium_list.get(i) for i in self.tech_medium_list.curselection()]
                except Exception:
                    state["tech_medium"] = []
                if hasattr(self, 'category_var'):
                    state["tech_category"] = self.category_var.get()
            elif hasattr(self, "tech_medium_var"):
                if hasattr(self, 'category_var'):
                    state["tech_category"] = self.category_var.get()
                state["tech_medium"] = self.tech_medium_var.get()
        except Exception:
            pass
        try:
            if hasattr(self, "creative_cat_var"):
                state["category"] = self.creative_cat_var.get()
                try:
                    state['creative_genres'] = [self.creative_genres_list.get(i) for i in self.creative_genres_list.curselection()]
                except Exception:
                    if hasattr(self, 'creative_genre_var'):
                        state["creative_genre"] = self.creative_genre_var.get()
        except Exception:
            pass
        try:
            if hasattr(self, "expo_cat_var"):
                state["category"] = self.expo_cat_var.get()
                state["expo_topic"] = self.expo_topic_var.get()
        except Exception:
            pass
        return state

    def on_domain_selected(self, event=None):
        temp = self.collect_general_state()
        if self.project_doc is None:
            self.project_doc = {}
        for k, v in temp.items():
            if v is not None:
                self.project_doc[k] = v
        try:
            self.build_steps()
            self.step_general_details()
        except Exception:
            pass

    # ----- Steps -----
    def step_status_choice(self, mode=None):
        pd = self.project_doc or {}
        domain_allowed = config.ALLOWED_STATUS.get(str(self.current_domain or ""), [])
        ordered = [s for s in ORDERED_STATUS_PREFERENCE if s in domain_allowed]
        for s in domain_allowed:
            if s not in ordered:
                ordered.append(s)
        values = ordered[:]
        display_items = [config.human_label_for_status(s) for s in values]
        divider_index = None
        for i, v in enumerate(values):
            if v in DONE_GROUP:
                divider_index = i
                break
        self._STATUS_DIVIDER_LABEL = "----- Finished / Not Active -----"
        if mode == "validate":
            sel_display = self.status_var.get().strip()
            if not sel_display:
                messagebox.showwarning("Status", "Choose a status.")
                return False
            if sel_display == self._STATUS_DIVIDER_LABEL:
                messagebox.showwarning("Status", "Choose a valid status, not the divider.")
                return False
            try:
                idx = display_items.index(sel_display)
                sel_key = values[idx]
            except Exception:
                sel_key = sel_display.lower().replace(" ", "_")
            if sel_key not in domain_allowed:
                messagebox.showwarning("Status", f"Status '{sel_display}' is not allowed for domain {self.current_domain}")
                return False
            pd = pd or {}
            pd["status"] = sel_key
            self.project_doc = pd
            return True

            self._update_crumb("Status")
        self.clear_content()
        f = self.content

        ttk.Label(f, text="Domain:").grid(row=0, column=0, sticky="e", padx=4, pady=4)
        ttk.Label(f, text=str(self.current_domain or "")).grid(row=0, column=1, sticky="w")

        disp_list = list(display_items)
        if divider_index is not None:
            disp_list.insert(divider_index, self._STATUS_DIVIDER_LABEL)
        current_key = pd.get("status", "")
        current_display = current_key.replace("_"," ").title() if current_key else ""
        if current_key in values:
            current_display = display_items[values.index(current_key)]
        self.status_var = tk.StringVar(value=current_display)
        ttk.Label(f, text="Select status:").grid(row=1, column=0, sticky="e", padx=4, pady=4)
        self.status_cb = ttk.Combobox(f, values=disp_list, textvariable=self.status_var, state="readonly", width=40)
        self.status_cb.grid(row=1, column=1, sticky="w", padx=4, pady=4)
        try:
            self.status_cb.bind("<<ComboboxSelected>>", self.on_status_selected)
        except Exception:
            pass

        ttk.Label(f, text="Note: If you pick 'Idea', this project will remain unreviewed. It will not be moved.").grid(
            row=2, column=0, columnspan=2, sticky="w", padx=4, pady=8)

    def step_status_specific(self, mode=None):
        pd = self.project_doc or {}
        if mode == "validate":
            return True
        # This step has no user-editable fields. Instead of rendering a
        # placeholder, immediately progress to the next step so the wizard
        # doesn't interrupt the reviewer flow.
        if self.step_idx < len(getattr(self, 'steps', [])) - 1:
            self.step_idx += 1
            self.update_nav()
            try:
                self.steps[self.step_idx]()
            except Exception:
                pass
        else:
            # If somehow this is the last step, clear content.
            self.clear_content()

    def step_tags_resources(self, mode=None):
        pd = self.project_doc or {}
        if mode == "validate":
            tags_str = self.tags_var.get().strip()
            if self.project_doc is None:
                self.project_doc = {}
            self.project_doc["tags"] = [t for t in tags_str.split() if t]
            return True

            self._update_crumb("Tags")
        self.clear_content()
        f = self.content

        frame_tags = ttk.LabelFrame(f, text="Tags")
        frame_tags.grid(row=0, column=0, sticky="nsew", padx=6, pady=6)
        ttk.Label(frame_tags, text="Tags (space-separated):").grid(row=0, column=0, sticky="w", padx=4, pady=4)
        self.tags_var = tk.StringVar(value=" ".join(pd.get("tags") or []))
        ttk.Entry(frame_tags, textvariable=self.tags_var).grid(row=1, column=0, sticky="we", padx=4, pady=4)
        ttk.Label(frame_tags, text="All tags:").grid(row=2, column=0, sticky="w", padx=4, pady=(6,2))
        tag_box = ttk.Frame(frame_tags); tag_box.grid(row=3, column=0, sticky="nsew")
        self.tags_list = tk.Listbox(tag_box, height=8, exportselection=False)
        self.tags_list.pack(side="left", fill="both", expand=True)
        try:
            self.load_status.config(text="Loading tags...")
            self.update_idletasks()
        except Exception:
            pass
        for t in sorted(self.all_tags, key=str.lower):
            self.tags_list.insert("end", t)
        try:
            self.load_status.config(text="")
        except Exception:
            pass
        s = ttk.Scrollbar(tag_box, orient="vertical", command=self.tags_list.yview)
        self.tags_list.configure(yscrollcommand=s.set); s.pack(side="right", fill="y")
        btns = ttk.Frame(frame_tags); btns.grid(row=4, column=0, sticky="w", padx=4, pady=4)
        ttk.Button(btns, text="Add selected", command=self.add_selected_tag).pack(side="left", padx=2)
        ttk.Button(btns, text="Remove last", command=self.remove_last_tag).pack(side="left", padx=2)
        frame_tags.columnconfigure(0, weight=1)
        frame_tags.rowconfigure(3, weight=1)
        self.content.columnconfigure(0, weight=1)

    def step_resources(self, mode=None):
        pd = self.project_doc or {}
        if mode == "validate":
            res = []
            if hasattr(self, 'res_tree') and self.res_tree is not None:
                try:
                    for iid in self.res_tree.get_children():
                        vals = self.res_tree.item(iid, 'values') or ()
                        if not vals:
                            continue
                        t = vals[0] if len(vals) > 0 else ''
                        l = vals[1] if len(vals) > 1 else ''
                        u = vals[2] if len(vals) > 2 else ''
                        if not t:
                            t = guess_resource_type(u)
                        res.append({"type": t, "label": l, "url": u})
                except Exception:
                    pass
            if self.project_doc is None:
                self.project_doc = {}
            self.project_doc["resources"] = res
            return True

            self._update_crumb("Resources")
        self.clear_content()
        f = self.content

        frame_res = ttk.LabelFrame(f, text="Resources")
        frame_res.pack(fill="both", expand=True, padx=6, pady=6)
        self.res_tree = ttk.Treeview(frame_res, columns=("type","label","url"), show="headings")
        for col in ("type","label","url"):
            self.res_tree.heading(col, text=col)
            self.res_tree.column(col, width=120 if col!="url" else 400, anchor="w")
        self.res_tree.pack(fill="both", expand=True)
        try:
            self.load_status.config(text="Loading resources...")
            self.update_idletasks()
        except Exception:
            pass
        # resources load indicator (no-op if UI not fully initialized)
        for r in pd.get("resources") or []:
            self.res_tree.insert("", "end", values=(r.get("type",""), r.get("label",""), r.get("url","")))
        try:
            self.load_status.config(text="")
        except Exception:
            pass

        row = ttk.Frame(frame_res); row.pack(fill="x", pady=6)
        ttk.Label(row, text="Type:").pack(side="left")
        types = sorted(list(config.RESOURCE_TYPES))
        self.quick_type = ttk.Combobox(row, values=types, width=18)
        self.quick_type.pack(side="left", padx=(4,6))
        ttk.Label(row, text="Label:").pack(side="left")
        self.quick_label = ttk.Entry(row, width=30); self.quick_label.pack(side="left", padx=4)
        ttk.Label(row, text="URL / Path:").pack(side="left", padx=(6,0))
        self.quick_url = ttk.Entry(row); self.quick_url.pack(side="left", fill="x", expand=True, padx=4)
        ttk.Button(row, text="...", width=3, command=self.choose_resource_file).pack(side="left", padx=2)
        ttk.Button(row, text="Add", command=self.add_quick_resource).pack(side="left", padx=4)

        row2 = ttk.Frame(frame_res); row2.pack(fill="x")
        ttk.Button(row2, text="Remove selected", command=self.remove_selected_resource).pack(side="left")
        self.res_preview = ttk.Label(frame_res, text="")
        self.res_preview.pack(fill="x", padx=4, pady=(6,0))

    def ensure_unique_project_dir(self, parent: Path, name: str) -> Path:
        target = parent / name
        if not target.exists():
            return target
        i = 2
        while True:
            cand = parent / f"{name} {i}"
            if not cand.exists():
                return cand
            i += 1

    def step_general_details(self, mode=None):
        pd = self.project_doc or {}

        # Validation path: read widgets and persist into project_doc
        if mode == "validate":
            try:
                vis = self.visibility_var.get().strip()
                if vis not in ("public", "private"):
                    messagebox.showwarning("Visibility", "Visibility must be either Public or Private")
                    return False
                pd["title"] = self.title_var.get().strip() or pd.get("title", "")
                pd["summary"] = self.summary_txt.get("1.0", "end").strip() or pd.get("summary", "")
                pd["visibility"] = vis or pd.get("visibility", "")
                pd["category"] = self.category_var.get().strip() or pd.get("category", "")

                # Technology mediums: support multi-select Listbox (preferred)
                if hasattr(self, 'tech_medium_list') and getattr(self, 'tech_medium_list', None) is not None:
                    try:
                        pd["tech_medium"] = [self.tech_medium_list.get(i) for i in self.tech_medium_list.curselection()]
                    except Exception:
                        pd["tech_medium"] = []
                    pd["tech_category"] = self.category_var.get().strip() or pd.get("tech_category", "")
                else:
                    # Backward compatible single-value
                    if hasattr(self, 'tech_medium_var'):
                        pd["tech_medium"] = self.tech_medium_var.get().strip()
                        pd["tech_category"] = self.category_var.get().strip() or pd.get("tech_category", "")

                # Creative specific fields
                if hasattr(self, 'creative_cat_var'):
                    pd["category"] = self.creative_cat_var.get().strip() or pd.get("category", "")
                    try:
                        pd['creative_genres'] = [self.creative_genres_list.get(i) for i in self.creative_genres_list.curselection()]
                    except Exception:
                        # keep existing if present
                        pass
                    # tiny/short pages
                    if hasattr(self, '_tiny_widgets'):
                        pd['tiny_pages'] = []
                        for cvar, ivar, _ in getattr(self, '_tiny_widgets', []):
                            pd['tiny_pages'].append({'content': cvar.get(), 'image': ivar.get()})
                    if hasattr(self, 'short_begin_var'):
                        pd['short_begin'] = self.short_begin_var.get().strip()
                        pd['short_mid'] = self.short_mid_var.get().strip()
                        pd['short_end'] = self.short_end_var.get().strip()

                # Expository specifics
                if hasattr(self, 'expo_cat_var'):
                    pd["category"] = self.expo_cat_var.get().strip() or pd.get("category", "")
                    pd["expo_topic"] = self.expo_topic_var.get().strip()

                # finalize
                self.pending_domain = self.current_domain
                self.project_doc = pd
                return True
            except Exception:
                return False

        # UI rendering path
        self.clear_content()
        f = self.content

        row = 0
        # Domain (read-only)
        ttk.Label(f, text="Domain:").grid(row=row, column=0, sticky="e", padx=4, pady=4)
        domains = [d.name for d in list_dirs(self.root_dir or Path('.'))]
        self.domain_var = tk.StringVar(value=self.current_domain)
        self.domain_cb = ttk.Combobox(f, values=domains, textvariable=self.domain_var, state="disabled")
        self.domain_cb.grid(row=row, column=1, sticky="we", padx=4, pady=4)

        row += 1
        ttk.Label(f, text="Title:").grid(row=row, column=0, sticky="e", padx=4, pady=4)
        self.title_var = tk.StringVar(value=pd.get("title", ""))
        ttk.Entry(f, textvariable=self.title_var).grid(row=row, column=1, columnspan=3, sticky="we", padx=4, pady=4)

        row += 1
        ttk.Label(f, text="Summary:").grid(row=row, column=0, sticky="ne", padx=4, pady=4)
        self.summary_txt = tk.Text(f, height=6)
        self.summary_txt.grid(row=row, column=1, columnspan=3, sticky="nsew", padx=4, pady=4)
        self.summary_txt.insert("1.0", pd.get("summary", ""))

        row += 1
        ttk.Label(f, text="Visibility:").grid(row=row, column=0, sticky="e", padx=4, pady=4)
        self.visibility_var = tk.StringVar(value=pd.get("visibility", "private"))
        vis_frame = ttk.Frame(f)
        vis_frame.grid(row=row, column=1, sticky="w", padx=4, pady=4)
        ttk.Radiobutton(vis_frame, text="Public", variable=self.visibility_var, value="public").pack(side="left", padx=4)
        ttk.Radiobutton(vis_frame, text="Private", variable=self.visibility_var, value="private").pack(side="left", padx=4)

        ttk.Label(f, text="Category:").grid(row=row, column=2, sticky="e", padx=4, pady=4)
        selected_domain = str(self.domain_var.get() or self.current_domain or "")
        categories = config.DOMAIN_CATEGORIES.get(selected_domain, [])
        self.category_var = tk.StringVar(value=pd.get("category", ""))
        self.category_cb = ttk.Combobox(f, values=categories, textvariable=self.category_var, state="readonly")
        self.category_cb.grid(row=row, column=3, sticky="we", padx=4, pady=4)

        row += 1
        # Technology: multi-select Listbox for mediums
        if selected_domain == "Technology":
            ttk.Label(f, text="Medium(s):").grid(row=row, column=0, sticky="e", padx=4, pady=4)
            self.tech_medium_list = tk.Listbox(f, selectmode='multiple', height=6, exportselection=False)
            self.tech_medium_list.grid(row=row, column=1, sticky="we", padx=4, pady=4)

            def update_tech_medium(event=None):
                cat = (self.category_var.get() or "").lower()
                if "hard" in cat or "hardware" in cat:
                    vals = config.HARDWARE_MEDIUMS
                elif "game" in cat:
                    vals = config.GAME_MEDIUMS
                else:
                    vals = config.TECH_MEDIUMS
                try:
                    existing = []
                    try:
                        existing = [self.tech_medium_list.get(i) for i in self.tech_medium_list.curselection()]
                    except Exception:
                        existing = []
                    self.tech_medium_list.delete(0, 'end')
                    for v in vals:
                        self.tech_medium_list.insert('end', v)
                    # pre-select existing values
                    existing_values = pd.get('tech_medium')
                    if isinstance(existing_values, str):
                        existing_values = [existing_values]
                    elif not existing_values:
                        existing_values = []
                    for i, v in enumerate(vals):
                        try:
                            if v in existing_values:
                                self.tech_medium_list.selection_set(i)
                        except Exception:
                            pass
                except Exception:
                    pass

            try:
                if hasattr(self, 'category_cb') and self.category_cb is not None:
                    self.category_cb.bind('<<ComboboxSelected>>', update_tech_medium)
            except Exception:
                pass
            try:
                update_tech_medium()
            except Exception:
                pass

        elif selected_domain == "Creative":
            ttk.Label(f, text="Creative Category:").grid(row=row, column=0, sticky="e", padx=4, pady=4)
            self.creative_cat_var = tk.StringVar(value=pd.get("category",""))
            self.creative_cat_cb = ttk.Combobox(f, values=config.DOMAIN_CATEGORIES.get("Creative",[]), textvariable=self.creative_cat_var, state="readonly")
            self.creative_cat_cb.grid(row=row, column=1, sticky="w", padx=4, pady=4)
            ttk.Label(f, text="Genres (multi-select):").grid(row=row, column=2, sticky="e", padx=4, pady=4)
            self.creative_genres_list = tk.Listbox(f, selectmode='multiple', height=4, exportselection=False)
            for g in config.CREATIVE_GENRES:
                self.creative_genres_list.insert('end', g)
            existing_genres = pd.get('creative_genres') or ([] if not pd.get('creative_genre') else [pd.get('creative_genre')])
            for i, g in enumerate(config.CREATIVE_GENRES):
                if g in existing_genres:
                    self.creative_genres_list.selection_set(i)
            self.creative_genres_list.grid(row=row, column=3, sticky='we', padx=4, pady=4)

            row += 1
            ttk.Label(f, text="Creative Output Type:").grid(row=row, column=0, sticky="e", padx=4, pady=4)
            self.creative_output_var = tk.StringVar(value=(pd.get("creative_output_type") or ""))
            self.creative_output_cb = ttk.Combobox(f, values=["Tiny", "Short", "Full"], textvariable=self.creative_output_var, state="readonly")
            self.creative_output_cb.grid(row=row, column=1, sticky="w", padx=4, pady=4)

            self.tiny_frame = ttk.Frame(f)
            ttk.Label(self.tiny_frame, text="Tiny Pages (Page N - content / Page N - image)").pack(anchor='w')
            self._tiny_widgets = []
            self.tiny_pages = pd.get('tiny_pages') or []
            def add_tiny_page(pref_content='', pref_image=''):
                cvar = tk.StringVar(value=pref_content)
                ivar = tk.StringVar(value=pref_image)
                rowf = ttk.Frame(self.tiny_frame)
                ttk.Label(rowf, text=f"Page {len(self._tiny_widgets)+1} - content:").pack(side='left')
                ttk.Entry(rowf, textvariable=cvar, width=50).pack(side='left', padx=4)
                ttk.Label(rowf, text="image:").pack(side='left', padx=(8,2))
                ttk.Entry(rowf, textvariable=ivar, width=30).pack(side='left', padx=4)
                ttk.Button(rowf, text="Choose…", command=lambda v=ivar: self._choose_image_for_var(v)).pack(side='left', padx=4)
                rowf.pack(fill='x', pady=2)
                self._tiny_widgets.append((cvar, ivar, rowf))
            for pg in self.tiny_pages:
                add_tiny_page(pg.get('content',''), pg.get('image',''))
            if not self._tiny_widgets:
                add_tiny_page()
            ttk.Button(self.tiny_frame, text="Add Page", command=lambda: add_tiny_page()).pack(anchor='e', pady=4)

            self.short_frame = ttk.Frame(f)
            ttk.Label(self.short_frame, text="Short form (Beginning / Middle / End)").pack(anchor='w')
            self.short_begin_var = tk.StringVar(value=(pd.get('short_begin') or ''))
            self.short_mid_var = tk.StringVar(value=(pd.get('short_mid') or ''))
            self.short_end_var = tk.StringVar(value=(pd.get('short_end') or ''))
            ttk.Label(self.short_frame, text='Beginning:').pack(anchor='w')
            ttk.Entry(self.short_frame, textvariable=self.short_begin_var).pack(fill='x', padx=4, pady=2)
            ttk.Label(self.short_frame, text='Middle:').pack(anchor='w')
            ttk.Entry(self.short_frame, textvariable=self.short_mid_var).pack(fill='x', padx=4, pady=2)
            ttk.Label(self.short_frame, text='End:').pack(anchor='w')
            ttk.Entry(self.short_frame, textvariable=self.short_end_var).pack(fill='x', padx=4, pady=2)

            def update_creative_sections(event=None):
                typ = (self.creative_output_var.get() or "").lower()
                self.tiny_frame.grid_remove()
                self.short_frame.grid_remove()
                if typ == "tiny" or (self.creative_cat_var.get() or "").lower() == "tiny":
                    self.tiny_frame.grid(row=row+1, column=0, columnspan=4, sticky='we', padx=4, pady=4)
                elif typ == "short" or (self.creative_cat_var.get() or "").lower() == "short":
                    self.short_frame.grid(row=row+1, column=0, columnspan=4, sticky='we', padx=4, pady=4)
            try:
                self.creative_output_cb.bind("<<ComboboxSelected>>", update_creative_sections)
                self.creative_cat_cb.bind("<<ComboboxSelected>>", update_creative_sections)
            except Exception:
                pass
            update_creative_sections()

            row += 3
            ttk.Label(f, text="Creative Medium Specifics:").grid(row=row, column=0, sticky='w', padx=4, pady=6)
            row += 1
            ttk.Label(f, text="If Game: Type").grid(row=row, column=0, sticky='e', padx=4, pady=4)
            self.game_type_var = tk.StringVar(value=(pd.get('game_type') or ''))
            ttk.Combobox(f, values=config.GAME_MEDIUMS, textvariable=self.game_type_var, state='readonly').grid(row=row, column=1, sticky='w', padx=4, pady=4)
            ttk.Label(f, text="Game Mechanics:").grid(row=row, column=2, sticky='e', padx=4, pady=4)
            self.game_mech_var = tk.StringVar(value=(pd.get('game_mechanics') or ''))
            ttk.Entry(f, textvariable=self.game_mech_var).grid(row=row, column=3, sticky='we', padx=4, pady=4)
            row += 1
            ttk.Label(f, text="If Script: Format (e.g., Stage, Screen)").grid(row=row, column=0, sticky='e', padx=4, pady=4)
            self.script_format_var = tk.StringVar(value=(pd.get('script_format') or ''))
            ttk.Combobox(f, values=config.SCRIPT_MEDIUMS, textvariable=self.script_format_var, state='readonly').grid(row=row, column=1, sticky='w', padx=4, pady=4)
            ttk.Label(f, text="If Article: Angle / Hook").grid(row=row, column=2, sticky='e', padx=4, pady=4)
            self.article_angle_var = tk.StringVar(value=(pd.get('article_angle') or ''))
            ttk.Entry(f, textvariable=self.article_angle_var).grid(row=row, column=3, sticky='we', padx=4, pady=4)

        elif selected_domain == "Expository":
            ttk.Label(f, text="Expository Category:").grid(row=row, column=0, sticky="e", padx=4, pady=4)
            self.expo_cat_var = tk.StringVar(value=pd.get("category",""))
            ttk.Combobox(f, values=config.DOMAIN_CATEGORIES.get("Expository",[]), textvariable=self.expo_cat_var, state="readonly").grid(row=row, column=1, sticky="w", padx=4, pady=4)
            ttk.Label(f, text="Topic:").grid(row=row, column=2, sticky="e", padx=4, pady=4)
            self.expo_topic_var = tk.StringVar(value=pd.get("expo_topic",""))
            ttk.Combobox(f, values=config.EXPOSITORY_TOPICS, textvariable=self.expo_topic_var, state="readonly").grid(row=row, column=3, sticky="we", padx=4, pady=4)

        self.content.columnconfigure(1, weight=1)
        self.content.columnconfigure(3, weight=1)

        # (Creative branch already rendered above; avoid duplicate block)

    def step_priority(self, mode=None):
        if mode == "validate":
            try:
                est_days = int(self.pr_est_days_var.get().strip() or 0)
            except Exception:
                messagebox.showwarning("Priority", "Est. days must be an integer")
                return False
            enjoyment = self.pr_enjoy_var.get().strip()
            shareability = self.pr_share_var.get().strip()
            if self.project_doc is None:
                self.project_doc = {}
            self.project_doc.setdefault("priority", {})
            self.project_doc["priority"].update({
                "est_days": est_days,
                "dimensions": {"enjoyment": enjoyment, "shareability": shareability}
            })
            return True

            self._update_crumb("Priority")
        self.clear_content()
        f = self.content

        ttk.Label(f, text="Prioritization (simple)").grid(row=0, column=0, sticky="w", padx=4, pady=4)
        ttk.Label(f, text="Provide a rough est. days and two subjective dimensions.").grid(row=1, column=0, columnspan=2, sticky="w", padx=4, pady=4)
        row = 2
        ttk.Label(f, text="Est. days:").grid(row=row, column=0, sticky="e", padx=4, pady=4)
        pd = self.project_doc or {}
        self.pr_est_days_var = tk.StringVar(value=str((pd.get("priority") or {}).get("est_days", 0)))
        ttk.Entry(f, textvariable=self.pr_est_days_var, width=8).grid(row=row, column=1, sticky="w", padx=4, pady=4)

        row += 1
        level_choices = ["None", "Very Low", "Low", "Medium", "High", "Very High"]
        ttk.Label(f, text="Enjoyment:").grid(row=row, column=0, sticky="e", padx=4, pady=4)
        self.pr_enjoy_var = tk.StringVar(value=(pd.get("priority") or {}).get("dimensions", {}).get("enjoyment", ""))
        ttk.Combobox(f, textvariable=self.pr_enjoy_var, values=level_choices, state="readonly", width=16).grid(row=row, column=1, sticky="w", padx=4, pady=4)
        ttk.Label(f, text="Shareability:").grid(row=row, column=2, sticky="e", padx=4, pady=4)
        self.pr_share_var = tk.StringVar(value=(pd.get("priority") or {}).get("dimensions", {}).get("shareability", ""))
        ttk.Combobox(f, textvariable=self.pr_share_var, values=level_choices, state="readonly", width=16).grid(row=row, column=3, sticky="w", padx=4, pady=4)

        self.content.columnconfigure(1, weight=1)
        self.content.columnconfigure(3, weight=1)

    def step_thumbnail(self, mode=None):
        if mode == "validate":
            return True

            self._update_crumb("Thumbnail")
        self.clear_content()
        f = self.content

        ttk.Label(f, text="Optional: add a thumbnail image. It will be saved as 'thumbnail.<ext>' next to _project.json.").pack(anchor="w", padx=4, pady=6)
        ttk.Button(f, text="Choose Image…", command=self.pick_thumbnail).pack(anchor="w", padx=4, pady=4)

        self.thumb_status = ttk.Label(f, text="")
        self.thumb_status.pack(anchor="w", padx=4, pady=6)
        self.thumb_img_label = ttk.Label(f)
        self.thumb_img_label.pack(anchor="w", padx=4, pady=6)
        pd = self.project_doc or {}
        tn = pd.get("thumbnail")
        if tn:
            try:
                base = GLOBAL_CONFIGURE_DIR if (GLOBAL_CONFIGURE_DIR and GLOBAL_CONFIGURE_DIR.exists()) else (self.root_dir or Path('.'))
                if self.current_domain and self.current_project:
                    proj_dir = Path(base) / self.current_domain / self.current_project
                    fp = proj_dir / tn
                    if fp.exists():
                        if PIL_AVAILABLE and Image is not None and ImageTk is not None:
                            try:
                                img = Image.open(fp)
                                img.thumbnail((240,240))
                                self._thumb_img = ImageTk.PhotoImage(img)
                                self.thumb_img_label.config(image=self._thumb_img)
                            except Exception:
                                self.thumb_status.config(text=f"Thumbnail present: {tn}")
                        else:
                            self.thumb_status.config(text=f"Thumbnail present: {tn}")
                    else:
                        self.thumb_status.config(text=f"Thumbnail present: {tn}")
                else:
                    self.thumb_status.config(text=f"Thumbnail present: {tn}")
            except Exception:
                pass

    def step_save_and_next(self, mode=None):
        if mode == "validate":
            try:
                if self.project_doc is None:
                    self.project_doc = {}
                if (self.project_doc or {}).get("status") == "idea":
                    self.project_doc["reviewed"] = False
                self.project_doc["id"] = self.project_doc.get("id", self.current_project) or self.current_project
                self.project_doc["updatedAt"] = now_iso()
                if "createdAt" not in self.project_doc:
                    self.project_doc["createdAt"] = self.project_doc["updatedAt"]
                if (self.project_doc or {}).get("status") != "idea":
                    self.project_doc["reviewed"] = now_iso()
                try:
                    self.write_overview_md()
                except Exception:
                    pass
                if not (self.root_dir and self.current_domain and self.current_project):
                    raise RuntimeError("Missing project path information")
                pj = project_json_path(self.root_dir, self.current_domain, self.current_project)
                pj.parent.mkdir(parents=True, exist_ok=True)
                save_json_file(pj, self.project_doc)

                messagebox.showinfo("Saved", f"Updated {self.current_domain}/{self.current_project}\nMoving to next unreviewed.")
                return True
            except Exception as e:
                messagebox.showerror("Move", f"Failed to save project: {e}")
                return False

            self._update_crumb("Save")
        # Ensure any live widget state is reflected in project_doc before
        # showing the final JSON preview.
        try:
            self._merge_current_into_project_doc()
        except Exception:
            pass

        self.clear_content()
        f = self.content
        ttk.Label(f, text="Ready to save changes and continue to the next unreviewed project.").pack(anchor="w", padx=4, pady=8)
        cur_rev = (self.project_doc or {}).get('reviewed', False)
        rev_text = "Reviewed: " + (str(cur_rev) if cur_rev else "Not reviewed")
        ttk.Label(f, text=rev_text).pack(anchor="w", padx=4, pady=4)
        ttk.Label(f, text="Updated JSON:").pack(anchor="w", padx=4, pady=(8,2))
        json_box = tk.Text(f, height=16)
        try:
            json_box.insert("1.0", json.dumps(self.project_doc or {}, indent=2))
        except Exception:
            json_box.insert("1.0", "{}")
        json_box.configure(state="disabled")
        json_box.pack(fill="both", expand=True, padx=4, pady=4)

        btn_frame = ttk.Frame(f)
        btn_frame.pack(anchor="w", padx=4, pady=6)

        # Replace any 'Next' navigation since this is the final step; show only
        # the two save buttons as the user requested.
        try:
            if getattr(self, 'next_btn', None) is not None:
                try:
                    self.next_btn.pack_forget()
                except Exception:
                    try:
                        self.next_btn.config(state='disabled')
                    except Exception:
                        pass
        except Exception:
            pass

        ttk.Button(btn_frame, text="Save and mark reviewed", command=lambda: self._save_with_review(True)).grid(row=0, column=0, padx=4)
        ttk.Button(btn_frame, text="Save and leave unreviewed", command=lambda: self._save_with_review(False)).grid(row=0, column=1, padx=4)
        ttk.Button(f, text="Cancel", command=self.load_first_unreviewed_or_inform).pack(anchor="w", padx=4, pady=6)

    def _save_with_review(self, mark_reviewed: bool):
        try:
            if mark_reviewed:
                self.project_doc = self.project_doc or {}
                self.project_doc['reviewed'] = now_iso()
            else:
                self.project_doc = self.project_doc or {}
                self.project_doc['reviewed'] = False
        except Exception:
            pass
        ok = self.step_save_and_next(mode="validate")
        if ok:
            # After successful save, restart the wizard at the welcome screen
            # but keep the selected root directory.
            try:
                self._after_successful_save_restart()
            except Exception:
                try:
                    self.load_first_unreviewed_or_inform()
                except Exception:
                    pass

    def _after_successful_save_restart(self):
        """Reset current project state and return the wizard to the welcome
        screen while preserving the selected root_dir."""
        try:
            # Clear project-specific state but keep root_dir
            self.project_doc = None
            self.current_domain = None
            self.current_project = None
            self.pending_domain = None
            self.pending_new_project = None
            # rebuild steps to default and go to step 0
            try:
                self.build_steps()
            except Exception:
                self.steps = [self.show_welcome]
            self.step_idx = 0
            try:
                self.update_nav()
            except Exception:
                pass
            # Render welcome which will show root as selected
            try:
                self.show_welcome()
            except Exception:
                pass
        except Exception:
            pass

    def _merge_current_into_project_doc(self):
        """Collect values from the current step widgets (status, general
        details, tags, resources) into self.project_doc without saving to disk."""
        if self.project_doc is None:
            self.project_doc = {}
        pd = self.project_doc or {}
        # Status from status_var (map display->key)
        try:
            disp = (self.status_var.get() or "").strip()
            if disp:
                # Build mapping similar to step_status_choice
                domain_allowed = config.ALLOWED_STATUS.get(str(self.current_domain or ""), [])
                ordered = [s for s in ORDERED_STATUS_PREFERENCE if s in domain_allowed]
                for s in domain_allowed:
                    if s not in ordered:
                        ordered.append(s)
                values = ordered[:]
                display_items = [config.human_label_for_status(s) for s in values]
                try:
                    idx = display_items.index(disp)
                    sel_key = values[idx]
                except Exception:
                    sel_key = disp.lower().replace(" ", "_")
                pd["status"] = sel_key
        except Exception:
            pass

        # General fields
        try:
            gen = self.collect_general_state()
            for k, v in (gen or {}).items():
                if v is not None:
                    pd[k] = v
        except Exception:
            pass

        # Tags
        try:
            tags_str = self.tags_var.get().strip() if hasattr(self, 'tags_var') else ''
            pd["tags"] = [t for t in tags_str.split() if t]
        except Exception:
            pass

        # Resources
        try:
            res = []
            if hasattr(self, 'res_tree') and self.res_tree is not None:
                for iid in self.res_tree.get_children():
                    vals = self.res_tree.item(iid, 'values') or ()
                    if not vals:
                        continue
                    t = vals[0] if len(vals) > 0 else ''
                    l = vals[1] if len(vals) > 1 else ''
                    u = vals[2] if len(vals) > 2 else ''
                    if not t:
                        t = guess_resource_type(u)
                    res.append({"type": t, "label": l, "url": u})
            pd["resources"] = res
        except Exception:
            pass

        # Reviewed flag / timestamps similar to save path but without writing
        try:
            if pd.get("status") == "idea":
                pd["reviewed"] = False
            else:
                pd["reviewed"] = pd.get("reviewed") or now_iso()
            pd["id"] = pd.get("id", self.current_project) or self.current_project
            pd["updatedAt"] = now_iso()
            if "createdAt" not in pd:
                pd["createdAt"] = pd["updatedAt"]
        except Exception:
            pass

        self.project_doc = pd

    def show_done_all(self):
        self.clear_content()
        ttk.Label(self.content, text="No unreviewed projects found.").pack(anchor="w", padx=8, pady=8)
        self.next_btn.config(state="disabled")
        try:
            self._hide_nav_back()
        except Exception:
            self.back_btn.config(state="disabled")

    # ----- Tag helpers -----
    def add_selected_tag(self):
        sel = self.tags_list.curselection()
        if not sel: return
        tag = self.tags_list.get(sel[0])
        current = [t for t in self.tags_var.get().split() if t]
        if tag not in current:
            current.append(tag)
            self.tags_var.set(" ".join(current))

    def remove_last_tag(self):
        current = [t for t in self.tags_var.get().split() if t]
        if current:
            current.pop()
            self.tags_var.set(" ".join(current))

    # ----- Resource helpers -----
    def add_quick_resource(self):
        url = self.quick_url.get().strip()
        if not url:
            messagebox.showerror("Resource", "URL or file path required")
            return
        label = self.quick_label.get().strip() or domain_from_url(url)
        seltype = ""
        try:
            seltype = self.quick_type.get().strip()
        except Exception:
            seltype = ""
        if os.path.exists(url):
            rtype = seltype or "download"
            url_to_store = str(Path(url))
        else:
            url_to_store = url
            rtype = seltype or guess_resource_type(url)
            if rtype not in config.RESOURCE_TYPES:
                rtype = guess_resource_type(url)
        self.res_tree.insert("", "end", values=(rtype, label, url_to_store))
        self.quick_url.delete(0, "end"); self.quick_label.delete(0, "end")
        try:
            self.quick_type.set("")
        except Exception:
            pass
        try:
            self.res_preview.config(text=f"Added: {rtype} {label} -> {url_to_store}")
        except Exception:
            pass

    def choose_resource_file(self):
        fp = filedialog.askopenfilename(title="Choose resource file")
        if not fp:
            return
        try:
            self.quick_url.delete(0, 'end')
            self.quick_url.insert(0, fp)
            self.res_preview.config(text=f"Selected file: {fp}")
        except Exception:
            pass

    def write_overview_md(self):
        pd = self.project_doc or {}
        if not (self.root_dir and self.current_domain and self.current_project):
            return
        assert self.root_dir is not None and self.current_domain is not None and self.current_project is not None
        # Prefer writing overview.md into the local project folder under
        # self.root_dir. Previously we favored GLOBAL_CONFIGURE_DIR which
        # caused generated overview files to land outside the project tree
        # (surprising in tests). If root_dir is not available, fall back to
        # GLOBAL_CONFIGURE_DIR when present, otherwise use current directory.
        if self.root_dir:
            proj_dir = Path(self.root_dir) / self.current_domain / self.current_project
        elif GLOBAL_CONFIGURE_DIR and GLOBAL_CONFIGURE_DIR.exists():
            proj_dir = GLOBAL_CONFIGURE_DIR / self.current_domain / self.current_project
        else:
            proj_dir = Path('.') / self.current_domain / self.current_project
        proj_dir.mkdir(parents=True, exist_ok=True)
        lines = []
        title = pd.get("title") or pd.get("id") or self.current_project
        lines.append(f"# {title}\n")
        lines.append(f"- Domain: {self.current_domain}")
        status = pd.get("status", "")
        if status:
            lines.append(f"- Status: {status}")
        for key in ("visibility","category","tech_category","tech_medium","creative_genre","expo_topic"):
            if key in pd and pd.get(key) not in (None, ""):
                label = config.FIELD_DESCRIPTIONS.get(key, key.capitalize())
                lines.append(f"- {label}: {pd.get(key)}")
        if pd.get("summary"):
            lines.append("\n## Summary\n")
            lines.append(f"{pd.get('summary','')}\n")
        pr = pd.get("priority")
        if pr:
            lines.append("\n## Prioritization\n")
            lines.append(f"- Est. days: {pr.get('est_days','')}")
            dims = pr.get('dimensions', {})
            if dims:
                lines.append("- Dimensions:")
                for k, v in dims.items():
                    lines.append(f"  - {k}: {v}")
        if pd.get("tags"):
            lines.append("\n## Tags\n")
            lines.append(" ".join(pd.get("tags") or []) + "\n")
        if pd.get("resources"):
            lines.append("\n## Resources\n")
            for r in (pd.get("resources") or []):
                lines.append(f"- {r.get('type','')} — {r.get('label','')} — {r.get('url','')}")
        if pd.get("thumbnail"):
            lines.append("\n## Thumbnail\n")
            lines.append(f"Thumbnail file: {pd.get('thumbnail')}\n")

        out = "\n".join(lines) + "\n"
        try:
            with open(proj_dir / 'overview.md', 'w', encoding='utf-8') as f:
                f.write(out)
        except Exception as e:
            try:
                messagebox.showwarning("Overview", f"Failed to write overview.md: {e}")
            except Exception:
                pass

    def remove_selected_resource(self):
        iid = self.res_tree.focus()
        if iid:
            self.res_tree.delete(iid)

    # ----- Thumbnail -----
    def pick_thumbnail(self):
        fp = filedialog.askopenfilename(title="Choose image", filetypes=[("Images","*.png *.jpg *.jpeg *.gif *.webp *.svg")])
        if not fp: return
        if not (self.root_dir and self.current_domain and self.current_project):
            messagebox.showerror("Thumbnail", "Project path not set")
            return
        assert self.root_dir is not None and self.current_domain is not None and self.current_project is not None
        # Prefer saving thumbnails into the actual project folder under the
        # selected root. Only fall back to the global configure area if the
        # project folder can't be used.
        proj_dir = Path(self.root_dir) / self.current_domain / self.current_project
        try:
            proj_dir.mkdir(parents=True, exist_ok=True)
        except Exception:
            # If we couldn't create or access the project folder, try the
            # legacy global configure directory as a last resort.
            if GLOBAL_CONFIGURE_DIR and GLOBAL_CONFIGURE_DIR.exists():
                proj_dir = GLOBAL_CONFIGURE_DIR / self.current_domain / self.current_project
        ext = Path(fp).suffix or ".png"
        target = ensure_unique_name(proj_dir / f"thumbnail{ext}")
        try:
            shutil.copy2(fp, target)
            self.thumb_status.config(text=f"Saved: {target.name}")
            self.project_doc = self.project_doc or {}
            self.project_doc["thumbnail"] = target.name
        except Exception as e:
            messagebox.showerror("Thumbnail", str(e))

    def _choose_image_for_var(self, var: tk.StringVar):
        fp = filedialog.askopenfilename(title="Choose image", filetypes=[("Images","*.png *.jpg *.jpeg *.gif *.webp *.svg")])
        if not fp: return
        var.set(fp)

    def run_prebuild(self):
        if not self.root_dir:
            messagebox.showwarning('Prebuild', 'Select a root folder first')
            return
        # Search order: prefer a script at the root, then a root/_configure_/pre-build.py,
        # then fall back to the global configure directory if present.
        pre_candidates = []
        try:
            if self.root_dir:
                pre_candidates.append(Path(self.root_dir) / 'pre-build.py')
                pre_candidates.append(Path(self.root_dir) / '_configure_' / 'pre-build.py')
        except Exception:
            pass
        try:
            # packaged script located next to this module (OPE/pre-build.py)
            packaged = Path(__file__).resolve().parent / 'pre-build.py'
            pre_candidates.append(packaged)
        except Exception:
            pass
        try:
            if GLOBAL_CONFIGURE_DIR and GLOBAL_CONFIGURE_DIR.exists():
                pre_candidates.append(GLOBAL_CONFIGURE_DIR / 'pre-build.py')
        except Exception:
            pass

        pre = None
        for cand in pre_candidates:
            if cand.exists():
                pre = cand
                break

        if pre is None:
            # Show the actual places we looked to make debugging clearer.
            searched = ", ".join(str(p) for p in pre_candidates) or str(self.root_dir)
            messagebox.showwarning('Prebuild', f'No pre-build.py found in any of: {searched}')
            return

        # Try to import & execute the script's main() in-process. If that
        # fails (missing main, import error, etc.), fall back to subprocess.
        try:
            import importlib.util, io, contextlib

            spec = importlib.util.spec_from_file_location("ope_prebuild", str(pre))
            if spec and spec.loader:
                mod = importlib.util.module_from_spec(spec)
                spec.loader.exec_module(mod)
                buf_out = io.StringIO()
                buf_err = io.StringIO()
                argv = [str(self.root_dir)] if self.root_dir else None
                with contextlib.redirect_stdout(buf_out), contextlib.redirect_stderr(buf_err):
                    if hasattr(mod, 'main'):
                        mod.main(argv)
                    elif hasattr(mod, 'run'):
                        mod.run()
                    else:
                        raise RuntimeError('No main() in module')
                try:
                    from subprocess import CompletedProcess
                    res = CompletedProcess(args=[str(pre)], returncode=0, stdout=buf_out.getvalue(), stderr=buf_err.getvalue())
                except Exception:
                    class _Res:
                        def __init__(self, stdout, stderr, returncode=0):
                            self.stdout = stdout
                            self.stderr = stderr
                            self.returncode = returncode
                    res = _Res(buf_out.getvalue(), buf_err.getvalue(), 0)
                self._show_subprocess_result('Prebuild', pre, res)
                return
        except Exception:
            # fallback to subprocess
            try:
                cmd = [sys.executable, str(pre)]
                if self.root_dir:
                    cmd.append(str(self.root_dir))
                res = subprocess.run(cmd, cwd=str(pre.parent), capture_output=True, text=True)
                self._show_subprocess_result('Prebuild', pre, res)
            except Exception as e:
                messagebox.showerror('Prebuild', str(e))


def main():
    # Print to console so terminal runs can observe that the GUI is starting.
    try:
        print("Starting Wizard GUI...", flush=True)
    except Exception:
        pass
    Wizard().mainloop()


if __name__ == "__main__":
    main()
