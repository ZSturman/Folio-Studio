import tempfile, shutil
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
from O import save_json_file, load_json_file


def test_tech_fields():
    tmp = tempfile.mkdtemp()
    try:
        d = Path(tmp)/"Technology"/"TestProj"
        d.mkdir(parents=True)
        pj = d / "_project.json"
        data = {"id":"TestProj","title":"T","summary":"S","visibility":"private","category":"Software"}
        save_json_file(pj, data)
        loaded = load_json_file(pj)
        # simulate setting tech fields
        loaded["tech_category"] = "Software"
        loaded["tech_medium"] = "Web"
        save_json_file(pj, loaded)
        re = load_json_file(pj)
        assert re.get("tech_medium") == "Web"
        print("DOMAIN CAT TEST PASS")
    finally:
        shutil.rmtree(tmp)

if __name__ == '__main__':
    test_tech_fields()
