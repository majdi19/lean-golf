from html.parser import HTMLParser
import json
from pathlib import Path
import subprocess
import sys

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "site"))
from theorem_pages import SITE


class Metadata(HTMLParser):
    def __init__(self, page):
        super().__init__()
        self.meta = {}
        self.feed(page.read_text())

    def handle_starttag(self, tag, attrs):
        if tag == "meta":
            values = dict(attrs)
            self.meta[values.get("property", values.get("name"))] = values.get("content")


def test_all_routes_have_a_real_share_card_and_static_badges(tmp_path):
    subprocess.run([sys.executable, ROOT / "site/build.py", "--root", ROOT / "tests/fixtures",
                    "--out", tmp_path, "--as-of", "2026-11-29T12:00:00Z"], check=True)
    for page in tmp_path.rglob("index.html"):
        meta = Metadata(page).meta
        assert meta["og:title"] and meta["og:description"]
        assert meta["twitter:card"] == "summary_large_image"
        assert meta["og:image"].startswith(SITE)
        relative = meta["og:image"][len(SITE):]
        with Image.open(tmp_path / relative) as im:
            assert im.format == "PNG"
            assert im.size == (1200, 675 if relative == "card.png" else 630)
        if page.parent.name in ("inf-primes", "fixture-player"):
            assert page.parent / "card.png" == tmp_path / relative
    for name, value in [("records-held", "1"), ("players", "1"), ("theorems", "1"), ("checked", "checked by CI")]:
        badge = json.loads((tmp_path / "badges" / (name + ".json")).read_text())
        assert badge["schemaVersion"] == 1 and badge["message"] == value
    brief = (tmp_path / "theorems/inf-primes/agent.txt").read_text()
    assert "Current record: 26 characters" in brief
    assert (ROOT / "tests/fixtures/theorems/inf-primes/Statement.lean").read_text().strip() in brief
    assert "lake exe golfcheck theorems/inf-primes theorems/inf-primes/Record.lean" in brief
