from html import unescape
import json
from pathlib import Path
import re
import sys
from urllib.parse import parse_qs, urlparse

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "site"))
from evidence import update
from theorem_pages import SITE, evidence_links, share, source_line


def test_evidence_requires_success_on_the_published_revision():
    day = "2026-11-28T01:00:00Z"
    pr = dict(number=4, merged_at=day, base="main", repo=8, sha="a", branch="golf")
    run = dict(id=12, conclusion="success", created_at=day, repo=8, sha="a", branch="golf")
    records = {"one": dict(pr=4, utc=day)}
    wrong = [dict(run, sha="b"), dict(run, repo=9), dict(run, conclusion="failure"),
             dict(run, branch="another"), dict(run, created_at="2026-11-29T00:00:00Z")]
    assert update({}, [pr], wrong, records) == {}
    index = update({}, [pr], [run, *wrong], records)
    assert index == {"4": dict(slug="one", head="a", run=12)}
    assert "actions/runs/12" in evidence_links("one", records["one"], index)
    assert "pull/4/checks" in evidence_links("different", records["one"], index)
    assert "/pull/" not in evidence_links("one", {"pr": None}, index)


def test_sources_and_intents():
    for slug, filename in [("minif2f-mathd_algebra_422", "Harmonic-resplit-MIT.txt"),
                           ("inf-primes", "0df444a360eaa60ab8c11dca51a86af692955474/LICENSE")]:
        meta = json.loads((ROOT / "theorems" / slug / "theorem.json").read_text())
        assert filename in source_line(meta)
    text = 'A & B: shortest proof is now 7 characters, by @player, on Lean Golf. Checked by CI.'
    body = share(text, "theorems/a/")
    url = unescape(re.search(r'href="(https://x.com/intent/post[^"]+)', body)[1])
    assert parse_qs(urlparse(url).query) == dict(text=[text], url=[SITE + "theorems/a/"])
    assert text in unescape(body)
