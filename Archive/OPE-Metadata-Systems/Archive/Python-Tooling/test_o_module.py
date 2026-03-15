import json
from pathlib import Path
import tempfile
import shutil

# import functions/classes from O.py
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from O import save_json_file, load_json_file, project_json_path


def write_sample(root):
    domain = "Creative"
    project = "3d_models"
    d = Path(root) / domain / project
    d.mkdir(parents=True)
    data = {
      "id": project,
      "domain": domain,
      "title": "3D Models",
      "summary": "Brief overview.",
      "visibility": "private",
      "tags": [],
      "resources": [{"type":"website","label":"this guy","url":"test.com"}],
      "createdAt": "2025-07-25T06:40:39.366132-07:00",
      "updatedAt": "2025-09-21T14:15:47.289316+00:00",
      "reviewed": "2025-09-21T14:15:47.292285+00:00",
      "status": "in_progress",
      "category": "Other",
      "priority": {"type":"","status":"","deadline":None,"est_days":0,"dimensions":{},"deps":[]},
      "thumbnail": "thumbnail.png",
      "mvp": ["Test of a minimum viable bulet","A second one"],
      "todo": ["Heres the first thing left to do","And the second"],
      "estimate": "2 hrs",
      "have_resources": True,
      "have_skills": True
    }
    pj = Path(root) / domain / project / "_project.json"
    save_json_file(pj, data)
    return domain, project, pj


def test_save_and_load():
    tmp = tempfile.mkdtemp()
    try:
        domain, project, pj = write_sample(tmp)
        loaded = load_json_file(pj)
        assert loaded.get('title') == '3D Models'
        # modify and save
        loaded['title'] = '3D Models Edited'
        save_json_file(pj, loaded)
        reloaded = load_json_file(pj)
        assert reloaded['title'] == '3D Models Edited'
        print('TEST PASS')
    finally:
        shutil.rmtree(tmp)

if __name__ == '__main__':
    test_save_and_load()
