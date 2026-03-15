"""Helper utilities extracted from the original O.py for reuse across modules.
"""
import os
import json
from pathlib import Path
from datetime import datetime, timezone
from typing import Optional


CONFIGURE_DIR = Path(os.environ.get("PORTFOLIO_CONFIGURE_DIR", "_configure_")).expanduser()


def is_ignored_dir(name: str) -> bool:
    return name.startswith("_") and name.endswith("_")


def now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()


def list_dirs(path: Path):
    if not path or not path.exists():
        return []
    return sorted([p for p in path.iterdir() if p.is_dir() and not is_ignored_dir(p.name)], key=lambda p: p.name.lower())


def list_all_projects(root: Path):
    out = []
    if not root or not root.exists():
        return out
    for d in list_dirs(root):
        for p in list_dirs(d):
            out.append((d.name, p.name))
    return out


def project_json_path(root: Optional[Path], domain: str, project: str) -> Path:
    # Always prefer the local project's _project.json path for saves and
    # standard read/write operations. Previously this function returned a
    # path inside CONFIGURE_DIR when the local file didn't exist, which
    # caused writes to go into the global configure area. That behavior
    # is surprising for save operations and makes smoke tests write files
    # outside the test tree. Return the local path; callers can still
    # consult CONFIGURE_DIR explicitly if they want alternate locations.
    base = root if (root and isinstance(root, Path)) else Path('.')
    local_path = base / domain / project / "_project.json"
    return local_path


def load_json_file(p: Path):
    with p.open("r", encoding="utf-8") as f:
        return json.load(f)


def save_json_file(p: Path, data: dict):
    tmp = p.with_suffix(".json.tmp")
    try:
        tmp.parent.mkdir(parents=True, exist_ok=True)
    except Exception:
        pass
    with tmp.open("w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    tmp.replace(p)


def guess_resource_type(url: str) -> str:
    u = (url or "").lower()
    if "github.com" in u:
        return "github"
    if "gitlab.com" in u:
        return "gitlab"
    if "overleaf.com" in u:
        return "overleaf"
    if "docs.google.com/document" in u:
        return "gdoc"
    if "docs.google.com/presentation" in u:
        return "gslide"
    if u.endswith(".pdf"):
        return "pdf"
    if any(u.endswith(ext) for ext in (".md", ".markdown")):
        return "markdown"
    if any(x in u for x in ("youtube.com", "youtu.be", ".mp4", ".webm", ".mov", ".mkv", ".avi", ".m4v")):
        return "video"
    if any(u.endswith(ext) for ext in (".mp3", ".wav", ".flac", ".aac", ".m4a", ".ogg")):
        return "audio"
    if any(u.endswith(ext) for ext in (".png", ".jpg", ".jpeg", ".gif", ".webp", ".svg")):
        return "image"
    if any(k in u for k in ("kaggle.com/datasets", "huggingface.co/datasets")):
        return "dataset"
    return "website"


def domain_from_url(url: str) -> str:
    try:
        from urllib.parse import urlparse
        return urlparse(url).netloc or url
    except Exception:
        return url


def ensure_unique_name(base: Path) -> Path:
    if not base.exists():
        return base
    stem = base.stem
    ext = base.suffix
    n = 2
    while True:
        cand = base.with_name(f"{stem} {n}{ext}")
        if not cand.exists():
            return cand
        n += 1


def move_project_to_ideas(project_dir: Path):
    # retained as a no-op for compatibility
    return project_dir
