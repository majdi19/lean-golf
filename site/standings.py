"""Public standings derived from accepted records. Seeds are house benchmarks."""
from collections import Counter, defaultdict
from datetime import datetime, timedelta, timezone
import subprocess

from records import characters_saved


SEED = "lean-golf-seed"


def instant(utc):
    value = datetime.fromisoformat(utc.replace("Z", "+00:00"))
    if value.utcoffset() is None:
        raise ValueError("Expected a timestamp with a UTC offset")
    return value.astimezone(timezone.utc)


def rank_key(row):
    return (-row["records_held"], -row["records_ever_set"], -row["characters_saved"], row["login"])


def credit_text(record):
    if record.get("agent_model_self_reported") is True:
        return " · ".join(record[k] for k in ("agent", "model") if record.get(k))
    return ""


def in_window(utc, as_of):
    return as_of - timedelta(hours=24) < instant(utc) <= as_of


def day_board(records, history, as_of):
    rows = {}
    for event in history:
        login = event["holder"].lower()
        if login == SEED or not in_window(event["utc"], as_of):
            continue
        row = rows.setdefault(login, dict(login=login, records_held=0, records_ever_set=0,
                                          characters_saved=0))
        row["records_ever_set"] += 1
        row["characters_saved"] += characters_saved(event)
        current = records.get(event["slug"])
        if current and all(current.get(k) == event[k] for k in ("pr", "utc", "holder")):
            row["records_held"] += 1
        for key in ("agent", "model", "agent_model_self_reported"):
            row.pop(key, None)
            if key in event:
                row[key] = event[key]
    return sorted(rows.values(), key=rank_key)


def event_key(slug, event):
    return (slug, event["utc"], event["pr"])


def first_records(records, by_slug, archived):
    first = {}
    for slug, record in records.items():
        events = by_slug[slug]
        candidates = [events[0].get("previous"), *events] if events else [record]
        first[slug] = next(e for e in candidates if e and event_key(slug, e) not in archived)
    return first


def initial_records(records, history):
    initial = records.copy()
    for e in reversed(history):
        if e["previous"] is None:
            initial.pop(e["slug"], None)
        else:
            initial[e["slug"]] = e["previous"]
    return initial


def medal_ranks(players, first, initial, history):
    solvers = Counter(e["holder"].lower() for e in first.values())
    joined = {}
    for e in [*initial.values(), *history]:
        login = e["holder"].lower()
        when = instant(e["utc"])
        joined[login] = min(when, joined.get(login, when))
    pioneers = sorted((joined[row["login"]], row["login"]) for row in players)
    medals = defaultdict(list)
    for label, key in [("Most records held", "records_held"), ("Most characters saved", "characters_saved"),
                       ("Most records set", "records_ever_set"), ("First solver", None)]:
        scores = {row["login"]: row[key] if key else solvers[row["login"]] for row in players}
        for login, score in scores.items():
            rank = 1 + sum(v > score for v in scores.values())
            if score > 0 and rank <= 10:
                name = f"First solver ×{score}" if key is None else label
                medals[login].append((name, rank, f"{label}: {score}, #{rank} of {len(players)}"))
    for rank, (_, login) in enumerate(pioneers[:10], 1):
        medals[login].append(("Pioneer", rank, f"Pioneer: player #{rank} by first recorded proof, of {len(players)}"))
    return medals


def archive_times(root):
    """History contains acceptances; git dates the separate withdrawal of a record."""
    if not (root / ".git").exists():
        return {}
    output = subprocess.check_output([
        "git", "-C", str(root), "log", "--format=@%ct", "--name-only",
        "--diff-filter=A", "--no-renames", "--", "data/statement-archive/*/record.json",
    ], text=True)
    dates = {}
    for line in output.splitlines():
        if line.startswith("@"):
            when = datetime.fromtimestamp(int(line[1:]), timezone.utc)
        elif line:
            dates[line.split("/")[-2]] = when
    return dates


def lead_change(initial, history, archives, withdrawals, as_of):
    """Replay all three ranking counters, including intermediate lead changes."""
    timeline = [(instant(e["utc"]), slug, e, False) for slug, e in initial.items()]
    timeline.extend((instant(e["utc"]), e["slug"], e, False) for e in history)
    timeline.extend((when, slug, archives[slug], True) for slug, when in withdrawals.items()
                    if slug in archives)
    held = {}
    counts = defaultdict(lambda: dict(records_held=0, records_ever_set=0, characters_saved=0))
    old = change = None
    for when, slug, e, withdrawn in sorted(timeline, key=lambda item: item[0]):
        if when > as_of:
            break
        if withdrawn and (slug not in held or event_key(slug, e) != event_key(slug, held[slug])):
            continue
        if slug in held:
            counts[held.pop(slug)["holder"].lower()]["records_held"] -= 1
        if not withdrawn:
            held[slug] = e
            row = counts[e["holder"].lower()]
            row["records_held"] += 1
            row["records_ever_set"] += 1
            if "previous" in e:
                row["characters_saved"] += characters_saved(e)
        entries = (dict(login=login, **row) for login, row in counts.items() if login != SEED)
        top = min(entries, key=rank_key, default={}).get("login")
        if top and top != old and when > as_of - timedelta(hours=24):
            change = (old, top, when)
        old = top
    return change
