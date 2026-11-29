"""Verification, attribution and sharing on the public record pages."""
from html import escape
from urllib.parse import urlencode

SITE = "https://rpinho.github.io/lean-golf/"
REPO = "https://github.com/rpinho/lean-golf"
GUIDE = f"{REPO}/blob/main/CONTRIBUTING.md"
LICENSES = {
    ("yangky11", "miniF2F-lean4"): "miniF2F-MIT.txt",
    ("justincasher", "miniF2F"): "Harmonic-resplit-MIT.txt",
    ("rahul3613", "ProofNet-lean4"): "ProofNet-MIT.txt",
    ("trishullab", "PutnamBench"): "PutnamBench-Apache-2.0.txt",
    ("dwrensha", "compfiles"): "Compfiles-Apache-2.0.txt",
}


def source_line(meta):
    url = meta.get("source_url", meta.get("source", ""))
    if not url.startswith("https://"):
        return f'<p>Statement source · {escape(meta.get("source", "Local packet"))}</p>'
    source = meta.get("source", "")
    name, licence = source, meta.get("license", "")
    parts = url.split("/")
    if url.startswith("https://github.com/leanprover-community/mathlib4/blob/"):
        name, licence = "Mathlib", "Apache-2.0"
        licence_url = f'{"/".join(parts[:7])}/LICENSE'
    else:
        filename = LICENSES.get(tuple(parts[3:5]))
        if not filename and licence == "Apache-2.0":
            filename = "Statement-corrections-Apache-2.0.txt"
        licence_url = f"{REPO}/blob/main/LICENSES/{filename}" if filename else f"{REPO}/blob/main/NOTICES.md"
    details = [escape(meta.get("difficulty", "")), escape(meta.get("credit", ""))]
    return (f'<p class="theorem-credit">Statement source · <a href="{escape(url)}">{escape(name)}</a> · '
            f'<a href="{escape(licence_url)}">{escape(licence) or "Source notices"}</a>'
            + "".join(f" · {part}" for part in details if part) + "</p>")


def local_command(slug, submission=None):
    file = submission or f"theorems/{slug}/Record.lean"
    return f"lake exe golfcheck theorems/{slug} {file}"


def agent_panel(target, slug, meta, statement, record):
    target.mkdir(parents=True, exist_ok=True)
    url = f"{SITE}theorems/{slug}/agent.txt"
    prompt = f"Read {url} and try to shorten the record, following {GUIDE}."
    score = f'{record["score"]} characters by @{record["holder"]}' if record else "Open"
    forbidden = ", ".join(meta.get("forbidden", [])) or "None listed"
    text = f"""{meta["title"]}
Current record: {score}

Exact statement
{statement.strip()}

Copy the imports and theorem declaration into submissions/{slug}/LOGIN.lean.
The checker supplies trusted context. Replace LOGIN with your GitHub login.
Submit one theorem in one file, at most 64 KB. Use only packet-approved imports.
The first valid proof sets an open record. Otherwise the score must be strictly lower.
The score counts non-whitespace characters in the proof after comments are stripped.
No sorry, admit, native_decide, extra declarations or disallowed axioms.
Directly forbidden constants: {forbidden}
Full rules: {REPO}/blob/main/AGENTS.md
Contributing: {GUIDE}

Check the candidate from the repository root:
{local_command(slug, f"submissions/{slug}/LOGIN.lean")}
"""
    if record:
        text += f"\nRe-check the current record:\n{local_command(slug)}\n"
    (target / "agent.txt").write_text(text, encoding="utf-8")
    return f"""<section><div class="section-title"><h2>Try with an agent</h2>
<a href="agent.txt">Read the brief</a></div><div class="prompt-box"><code id="agent-prompt">{escape(prompt)}</code>
<button class="action" id="copy-prompt" type="button">Copy</button>
<span id="copy-status" role="status"></span></div></section>"""


def evidence_links(slug, record, index):
    number = record["pr"]
    if number is None:
        return (f'<a href="{REPO}/commits/main/theorems/{escape(slug)}/Record.lean">Record history on GitHub</a>'
                ' · Initial benchmark, no submission PR')
    pr = f"{REPO}/pull/{int(number)}"
    item = index.get(str(number), {})
    check = (f'<a href="{REPO}/actions/runs/{int(item["run"])}">CI run</a>'
             if item.get("slug") == slug else f'<a href="{pr}/checks">PR checks</a>')
    return f'{check} · <a href="{pr}">PR #{int(number)}</a>'


def share(text, path):
    url = SITE + path
    intent = "https://x.com/intent/post?" + urlencode({"text": text, "url": url})
    return (f'<section class="share"><h2>Share</h2><p>{escape(text)} <a href="{escape(url)}">{escape(url)}</a></p>'
            f'<a class="action" href="{escape(intent)}">Post on X</a></section>')


def verify_page(run_link):
    return f"""<h1>Check it yourself</h1>
<p class="intro">Replay a published proof against its exact Lean statement.</p>
<section><h2>Run the checker</h2>
<p>From a checkout of Lean Golf, set up elan and Mathlib once using the
<a href="{REPO}/blob/main/AGENTS.md#native-lean">native setup instructions</a>.
Lake reads the pinned <a href="{REPO}/blob/main/lean-toolchain">Lean toolchain</a> and Mathlib manifest.</p>
<pre><code>{local_command("inf-primes")}</code></pre>
<p>Replace both copies of <code>inf-primes</code> with the record’s theorem slug.
Look for <code>"valid": true</code>. Compare the score with <code>record.json</code> and the
statement hash with <code>theorem.json</code> in that directory.</p></section>
<section><h2>What CI checks</h2>
<p>Golfcheck checks allowed imports, banned tokens and forbidden constants, compiles the proof and
compares its theorem type with the trusted statement. The verifier checks the statement hash.
The only allowed axioms are <code>propext</code>, <code>Classical.choice</code> and <code>Quot.sound</code>.</p>
<p>The merge workflow rechecks the submitted file offline before publishing a first or shorter proof.
{run_link}</p><p><a href="{REPO}/blob/main/VERIFY.md">VERIFY.md</a> ·
<a href="{REPO}/blob/main/INTERFACE.md">Checker rules and output</a></p></section>"""
