from collections import defaultdict
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "site"), str(ROOT / "scripts")]
from records import totals
from standings import SEED, day_board, first_records, initial_records, instant, lead_change, medal_ranks
from players import medal_shelf


def event(login, slug, day, pr, score=8, previous=None, **credit):
    return dict(holder=login, slug=slug, utc=f"2026-11-{day}T12:00:00Z", pr=pr, score=score,
                previous=previous, **credit)


def test_windows_and_changes_include_intermediate_leaders():
    cutoff = event("beth", "one", 28, 1)
    a = event("amy", "two", 29, 2)
    b = event("beth", "three", 29, 3)
    b["utc"] = "2026-11-29T12:01:00Z"
    a["utc"] = "2026-11-29T11:59:00Z"
    old = event("amy", "four", 27, 4)
    current = {e["slug"]: e for e in [old, cutoff, a, b]}
    more = event("beth", "two", 29, 5, 3, a)
    more["utc"] = "2026-11-29T12:00:00Z"
    current["two"] = more
    history = [old, cutoff, a, more, b]
    as_of = instant(more["utc"])
    rows = day_board(current, history, as_of)
    assert [(r["login"], r["records_held"], r["records_ever_set"], r["characters_saved"])
            for r in rows] == [("beth", 1, 1, 5), ("amy", 0, 1, 0)]
    assert lead_change({}, history, {}, {}, as_of) == ("amy", "beth", as_of)
    assert day_board(current, history, instant("2026-12-01T12:00:00Z")) == []


def test_archive_first_solver_pioneer_and_competition_ties():
    seed = event(SEED, "seed", 27, None)
    a = event("alice", "x", 28, 1)
    b = event("beth", "x", 29, 2)
    c = event("alice", "seed", 29, 3, 5, seed)
    records, history = {"x": b, "seed": c}, [a, b, c]
    by_slug = defaultdict(list, {"x": [a, b], "seed": [c]})
    first = first_records(records, by_slug, {("x", a["utc"], 1)})
    assert {slug: e["holder"] for slug, e in first.items()} == {"seed": SEED, "x": "beth"}
    initial = initial_records(records, history)
    users = [r for r in totals(records, history) if r["login"] != SEED]
    medals = medal_ranks(users, first, initial, history)
    assert "First solver ×1" in [m[0] for m in medals["beth"]]
    assert "First solver ×1" not in [m[0] for m in medals["alice"]]
    assert all(("Most records held", 1, "Most records held: 1, #1 of 2") in m for m in medals.values())
    assert "silver" in medal_shelf(medals["beth"])
    assert "bronze" in medal_shelf([("Pioneer", 4, "Fourth player")])
    assert lead_change({}, [a, b], {"x": a}, {"x": instant("2026-11-28T16:00:00Z")},
                       instant(b["utc"]))[1] == "beth"


def test_brief_lead_changes_inside_window_and_obsolete_attribution():
    early = event("a", "x", 27, 1)
    chase = event("b", "y", 28, 2)
    take = event("b", "z", 29, 3, agent="Old tool", agent_model_self_reported=True)
    regain = event("a", "z", 29, 4, 5, take)
    regain["utc"] = "2026-11-29T13:00:00Z"
    last = event("b", "other", 29, 5)
    last["utc"] = "2026-11-29T14:00:00Z"
    activity = [early, chase, take, regain]
    assert lead_change({}, activity, {}, {}, instant(regain["utc"])) == ("b", "a", instant(regain["utc"]))
    daily = day_board({"z": regain, "other": last}, activity + [last], instant(last["utc"]))
    row = next(r for r in daily if r["login"] == "b")
    assert (row["records_held"], row["records_ever_set"]) == (1, 2)
    assert "agent" not in row and "agent_model_self_reported" not in row
