# Check it yourself

From a Lean Golf checkout with [elan and the Mathlib cache ready](AGENTS.md#native-lean), run one command. Replace both copies of `inf-primes` with any recorded theorem's slug.

```sh
lake exe golfcheck theorems/inf-primes theorems/inf-primes/Record.lean
```

Lake uses [lean-toolchain](lean-toolchain) and the [pinned Mathlib revision](lake-manifest.json). A valid proof exits with status 0 and prints one JSON object. Compare `score` with the packet's `record.json`, and `statement_hash` with its `theorem.json`.

This runs the proof's Lean code natively with no sandbox, in the same process tree that prints the verdict. The checker rejects syntax outside its allowlist before compiling, but for a proof from someone you don't know, use the [Docker check](AGENTS.md#docker): `GITHUB_REPOSITORY=rpinho/lean-golf python3 scripts/ci.py local theorems/SLUG FILE.lean` runs the CI's two-container check with no network.

Golfcheck checks the allowed imports, banned tokens and forbidden constants. It compiles the single theorem and compares its type with the trusted statement. Its axioms must be a subset of `propext`, `Classical.choice` and `Quot.sound`. The verifier checks the statement hash. The score counts non-whitespace proof characters after comments are stripped. [Checker interface](INTERFACE.md)

The PR check tests the proposed file. The merge workflow independently verifies the exact submitted blob offline on the default branch and publishes a first or strictly shorter proof. Open **CI run** and **PR** on a player-held theorem page to inspect its evidence. The original house benchmarks predate submission PRs. [Example PR #44](https://github.com/rpinho/lean-golf/pull/44) · [CI run for that proof](https://github.com/rpinho/lean-golf/actions/runs/46199580684) · [Merge workflow](.github/workflows/merge.yml)
