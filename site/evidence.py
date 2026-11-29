"""Resolve record PRs to successful Check submission runs for the same GitHub revision."""
import argparse
import json
from pathlib import Path
import sys
from urllib.request import urlopen
from urllib.error import URLError

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from records import current_records

REPOSITORY = "https://api.github.com/repos/rpinho/lean-golf"
INDEX = Path(__file__).with_name("check-runs.json")


def github_rows(endpoint, key=None):
    url = f"{REPOSITORY}/{endpoint}&per_page=100"
    while url:
        with urlopen(url, timeout=15) as response:
            data = json.load(response)
            yield from data[key] if key else data
            url = next((part.split(">")[0].strip(" <") for part in response.headers.get("Link", "").split(",")
                        if 'rel="next"' in part), None)


def update(existing, pulls, runs, records):
    result = {}
    pulls = {pr["number"]: pr for pr in pulls if pr["merged_at"] and pr["base"] == "main"}
    by_head = {}
    for run in runs:
        if run["conclusion"] == "success":
            by_head.setdefault((run["repo"], run["branch"], run["sha"]), []).append(run)
    for slug, record in records.items():
        number = record["pr"]
        if number is None:
            continue
        key = str(number)
        old = existing.get(key, {})
        if old.get("slug") == slug:
            result[key] = old
        pr = pulls.get(number)
        if pr and pr["merged_at"] == record["utc"]:
            candidates = by_head.get((pr["repo"], pr["branch"], pr["sha"]), [])
            matches = [r for r in candidates if r["created_at"] <= pr["merged_at"]]
            if matches:
                run = max(matches, key=lambda r: (r["created_at"], r["id"]))
                result[key] = dict(slug=slug, head=pr["sha"], run=run["id"])
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=INDEX)
    args = parser.parse_args()
    records = current_records(INDEX.parents[1])
    existing = json.loads(INDEX.read_text())
    index = update(existing, [], [], records)
    missing = {r["pr"] for r in records.values() if r["pr"] is not None and str(r["pr"]) not in index}
    if missing:
        try:
            pulls = []
            for p in github_rows("pulls?state=closed"):
                if p["number"] in missing and p["head"]["repo"]:
                    pulls.append(dict(number=p["number"], merged_at=p["merged_at"], base=p["base"]["ref"],
                                      repo=p["head"]["repo"]["id"], branch=p["head"]["ref"], sha=p["head"]["sha"]))
            heads = {p["sha"] for p in pulls}
            runs = [dict(id=r["id"], conclusion=r["conclusion"], created_at=r["created_at"],
                         repo=r["head_repository"]["id"], branch=r["head_branch"], sha=r["head_sha"])
                    for r in github_rows("actions/workflows/check.yml/runs?event=pull_request", "workflow_runs")
                    if r["head_sha"] in heads and r["head_repository"]]
            index = update(existing, pulls, runs, records)
        except (URLError, TimeoutError) as error:
            print(f"Public Actions lookup unavailable ({error}). New records link to PR checks.", file=sys.stderr)
    args.out.write_text(json.dumps(index, indent=2, sort_keys=True) + "\n")
    count = sum(r["pr"] is not None for r in records.values())
    print(f"Matched {len(index)} of {count} published PRs to successful revision-specific checks.")


if __name__ == "__main__":
    main()
