import webbrowser
import tkinter as tk
from tkinter import ttk
from pathlib import Path
from typing import Optional


def list_dirs(path: Path):
    try:
        return sorted([p for p in path.iterdir() if p.is_dir()], key=lambda p: p.name.lower())
    except Exception:
        return []


class FileViewer:
    """Simple file viewer window. Initialized with a parent Tk and a base path.

    Usage:
        FileViewer(parent, base_path).show()
    """
    def __init__(self, parent: tk.Tk, base_path: Optional[Path]):
        self.parent = parent
        self.base = Path(base_path) if base_path else None
        self.win: Optional[tk.Toplevel] = None
        self.tree: Optional[ttk.Treeview] = None

    def show(self):
        if self.win and tk.Toplevel.winfo_exists(self.win):
            try:
                self.win.lift()
                return
            except Exception:
                pass
        self.win = tk.Toplevel(self.parent)
        title = f"Files: {self.base}" if self.base else "Files"
        self.win.title(title)
        self.win.geometry("800x600")

        frame = ttk.Frame(self.win)
        frame.pack(fill='both', expand=True, padx=8, pady=8)

        self.tree = ttk.Treeview(frame, columns=("kind",), show="tree")
        self.tree.pack(fill='both', expand=True, side='left')
        scrollbar = ttk.Scrollbar(frame, orient='vertical', command=self.tree.yview)
        scrollbar.pack(side='right', fill='y')
        self.tree.configure(yscrollcommand=scrollbar.set)

        self.tree.bind("<Double-1>", self._on_double)
        if self.base and self.base.exists():
            root_iid = self.tree.insert("", "end", text=str(self.base), open=True, values=("dir", str(self.base)))
            self._insert_dir_children(root_iid, self.base)

    def _insert_dir_children(self, parent_iid, dir_path: Path):
        if not self.tree:
            return
        try:
            entries = sorted(dir_path.iterdir(), key=lambda p: (0 if p.is_dir() else 1, p.name.lower()))
        except Exception:
            return
        for p in entries:
            if p.is_dir():
                iid = self.tree.insert(parent_iid, "end", text=p.name, open=False, values=("dir", str(p)))
                # placeholder to enable open event
                self.tree.insert(iid, "end", text="•", values=("placeholder", ""))
            else:
                self.tree.insert(parent_iid, "end", text=p.name, values=("file", str(p)))

    def _on_double(self, event=None):
        if not self.tree:
            return
        iid = self.tree.focus()
        if not iid:
            return
        vals = self.tree.item(iid, "values") or ("")
        if not vals:
            return
        kind = vals[0]
        if kind == "file":
            path = vals[1]
            try:
                webbrowser.open(Path(path).as_uri())
            except Exception:
                pass
        elif kind == "dir":
            # expand/collapse or populate children
            kids = self.tree.get_children(iid)
            if kids and self.tree.item(kids[0], "values")[0] == "placeholder":
                for k in kids:
                    self.tree.delete(k)
                try:
                    self._insert_dir_children(iid, Path(vals[1]))
                except Exception:
                    pass
