"""HTML for the two public player standings and the medal shelf."""
from html import escape

from standings import credit_text


RANK_RULE = ("The shortest proof wins. The score counts non-whitespace proof characters after comments "
             "are stripped. Rank goes by records held, then records set, then characters saved, "
             "then handle A–Z.")


def standings_page(rows, as_of, daily, prefix):
    headers = ("Rank", "Player", "Held", "Set", "Saved")
    headings = []
    for i, name in enumerate(headers):
        order = ' aria-sort="ascending"' if i == 0 else ""
        headings.append(f'<th scope="col"{order}><button type="button" data-sort="{i}">{name}</button></th>')
    head = "".join(headings)
    body = []
    for rank, row in enumerate(rows, 1):
        login = escape(row["login"])
        credit = escape(credit_text(row)) or "Not reported"
        body.append(f'<tr data-handle="{login}"><td>{rank}</td><td>'
                    f'<a href="{prefix}users/{login}/">@{login}</a>'
                    f'<small title="Agent · model, self-reported on the latest record">{credit}</small></td>'
                    f'<td>{row["records_held"]}</td><td>{row["records_ever_set"]}</td>'
                    f'<td>{row["characters_saved"]}</td></tr>')
    windows = []
    for is_day, suffix, label in [(False, "", "All time"), (True, "day/", "Last 24 hours")]:
        selected = ' aria-current="page"' if is_day == daily else ''
        windows.append(f'<a href="{prefix}players/{suffix}"{selected}>{label}</a>')
    rule = ("Held counts records set in this window that still stand. Set and saved count "
            "all accepted records in the window." if daily else
            "Held counts current records. Set and saved include superseded records.")
    return f"""<h1>Players</h1>
<p class="intro">{RANK_RULE}</p>
<nav class="windows" aria-label="Standings window">{''.join(windows)}</nav>
<p>{rule} Seed benchmarks are excluded.</p>
<div class="board-tools"><label>Find a handle <input id="handle-filter" type="search" placeholder="@handle"></label>
<span>As of {as_of:%Y-%m-%d %H:%M} UTC</span></div>
<div class="table-scroll"><table id="standings"><thead><tr>{head}</tr></thead>
<tbody>{''.join(body)}</tbody></table></div>
<p id="empty-players" role="status"{' hidden' if rows else ''}>No matching players.</p>"""


def medal_shelf(medals):
    chips = []
    for name, rank, reason in medals:
        tier = "gold" if rank == 1 else "silver" if rank <= 3 else "bronze"
        label = escape(f"{reason} ({tier})")
        chips.append(f'<li class="medal {tier}" tabindex="0" title="{label}" aria-label="{label}">'
                     f'<svg viewBox="0 0 28 32" width="24" height="28" role="img">'
                     f'<title>{label}</title><path fill="currentColor" d="m4 1 8 1 3 10-6 4zM24 1l-8 1-3 10 6 4z"/>'
                     '<circle cx="14" cy="20" r="10" fill="currentColor"/>'
                     '<circle cx="14" cy="20" r="7" fill="none" stroke="var(--panel)"/>'
                     f'</svg><span>{escape(name)}<small>{tier.capitalize()} · #{rank}</small></span></li>')
    return '<ul class="medals">' + ''.join(chips) + '</ul>' if chips else '<p>No medals yet.</p>'
