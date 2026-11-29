RESULT: no
Shipped: local CI replay with leanchecker and nanoda. Both accepted all 60 distinct Lean Golf records, including all 46 current records. The all-issues applicability check remains open for the runtime defect in #15241.

The replay and compiler-trust controls passed. The inventory covers all 23 published entries. Twenty-one have a relevant fix in v4.33.1, one was a Lean 3 stale-cache incident, and the correction for #15241 postdates the pin. Its upstream C regression has no demonstrated false-proof counterpart through Golf. The submitted Lean model checks below do not close that gap. No false statement was accepted in this job.

## Published issues

Bernstein lists 23 dated Lean entries. The installed arm64 release reports commit `819816b2e0a3bf405af45ae5c7af2491d8f5bee6`. Each linked commit below was checked with `git merge-base --is-ancestor FIX v4.33.1` in Lean's repository. The table distinguishes the specific defect from the administrative closure of its issue. A positive ancestry result establishes that the commit landed. It does not establish checker soundness. [Inventory](https://cr.yp.to/proofs/falseccp.html) · [Release](https://github.com/leanprover/lean4/releases/tag/v4.33.1)

| Bernstein ID and report | Fix and inclusion in v4.33.1 | What the evidence covers |
| --- | --- | --- |
| [20170124 · Custom prelude and quotient declarations](https://github.com/leanprover/lean3/commit/0ba60e62d7db6577e6a8008908ffdc13a5976e41) | [0ba60e62](https://github.com/leanprover/lean4/commit/0ba60e62d7db6577e6a8008908ffdc13a5976e41) (yes) | Lean 3 kernel fix in the common history. |
| [20171217 · Equation compiler and tactic-block matches (#1890)](https://github.com/leanprover/lean3/commit/8b835f9ab6127866123c24f93207bec5306e30dc) | [8b835f9a](https://github.com/leanprover/lean4/commit/8b835f9ab6127866123c24f93207bec5306e30dc) (yes) | Lean 3 frontend propagated the wrong recursion metadata. The commit fixes the reported case. |
| [20180409 · Silent overflow (#1956)](https://leanprover-community.github.io/archive/stream/113488-general/topic/silent.20overflow.html) | [429edd7a](https://github.com/leanprover/lean4/commit/429edd7a5e33e4ad3f5e4980f74b132c1de1bb23) (yes) | Lean 3 frontend suppressed a checking exception for an example. Lean 3 fix e201ee2a has this counterpart in Lean 4 history. Golf requires a compiled, named theorem. |
| [20210131 · Contradiction? (Nat.mod)](https://leanprover-community.github.io/archive/stream/270676-lean4/topic/Contradiction.3F.html) | [3fa1f355](https://github.com/leanprover/lean4/commit/3fa1f355eb4b717a1b1f59e1bb8f1a9d32b45ca6) (yes), [36e70e9a](https://github.com/leanprover/lean4/commit/36e70e9a0871cddc102ba8360bd663516afb5850) (yes) | Runtime/kernel numeral reduction, including the companion Int.mod change. No compiler-trust axiom required. |
| [20210308 · #6572 crashes leanchecker](https://leanprover.zulipchat.com/#narrow/channel/144837-PR-reviews/topic/.236572.20crashes.20leanchecker) | Lean 3 only. No release patch identified. | Lean 3 cache incident. The thread identifies a stale .olean after a per-file hash collision and confirms rebuilding the file resolved it. No Lean release fix identified or applicable as a cherry-pick. Golf compiles the submission in a fresh directory. A module-only replay trusts imports. Nanoda checks the exported proof dependencies. |
| [20220225 · Magical witness](https://leanprover-community.github.io/archive/stream/270676-lean4/topic/magical.20witness.html) | [db38bc40](https://github.com/leanprover/lean4/commit/db38bc404388b6b7ea2fe4589f417265a988eb95) (yes) | Kernel projection check. The elaborator also gained a check, but the kernel fix is the relevant one. |
| [20220806 · #1433 — lean_nat_mod returns a wrong value](https://github.com/leanprover/lean4/issues/1433) | [386b0a75](https://github.com/leanprover/lean4/commit/386b0a75bcbccb2934cdc58d7d447b0e302865d1) (yes) | Runtime arithmetic used in kernel reduction. Source bans on native_decide do not cover this primitive. |
| [20221018 · Bug in kernel level normalization (#1781)](https://leanprover-community.github.io/archive/stream/270676-lean4/topic/Bug.20in.20kernel.20level.20normalization.html) | [a086d217](https://github.com/leanprover/lean4/commit/a086d217a5f9d4c7e30bca92b8cc87795875570c) (yes) | Kernel universe normalization. |
| [20230127 · Meaning of DefinitionSafety.partial](https://leanprover.zulipchat.com/#narrow/channel/270676-lean4/topic/.E2.9C.94.20Meaning.20of.20.60DefinitionSafety.2Epartial.60/with/324113328) | [decb0885](https://github.com/leanprover/lean4/commit/decb08858f4d426918d719feba04563869cfd0fe) (yes) | Kernel handling of safe declarations that reference partial definitions. Source restrictions on partial are an additional layer. |
| [20230227 · #2125 — self-referential indices in inductives](https://github.com/leanprover/lean4/issues/2125) | [0da281fa](https://github.com/leanprover/lean4/commit/0da281fab48d353e9da080d81dc7d736836f84b6) (yes) | Kernel inductive-declaration check. |
| [20231010 · Soundness bug: native_decide leakage (#2654, #2662)](https://leanprover-community.github.io/archive/stream/270676-lean4/topic/soundness.20bug.3A.20native_decide.20leakage.html) | [833e778c](https://github.com/leanprover/lean4/commit/833e778cd59f292205cbbf526d29772b11bcd298) (yes), [97f5ad78](https://github.com/leanprover/lean4/commit/97f5ad78045e52a54d12af19d93a604ceea8092f) (yes) | Compiler-trust dependency tracking. The fix makes the dependency visible to an axiom collector. Replay with the same kernel alone is insufficient. |
| [20250423 · #8060 — Nat.pow reduction](https://github.com/leanprover/lean4/pull/8060) | [57915af2](https://github.com/leanprover/lean4/commit/57915af218086affceebcb9135811df05e5af083) (yes) | Kernel numeral reduction. |
| [20250524 · hasLooseBVars is not conservative](https://leanprover-community.github.io/archive/stream/270676-lean4/topic/Soundness.20bug.3A.20hasLooseBVars.20is.20not.20conservative.html) | [6940d2c4](https://github.com/leanprover/lean4/commit/6940d2c4ff7b3df698df032dcffe5b18e6f17c30) (yes), [837193b5](https://github.com/leanprover/lean4/commit/837193b5ec5de12f194374461befc8b7e1807f4a) (yes) | Level and Expr metadata. The initially proposed #8554 was closed unmerged. The shipped fixes are #8559 and #8560. |
| [20260301 · #12746 — projection index truncation](https://github.com/leanprover/lean4/issues/12746) | [be096670](https://github.com/leanprover/lean4/commit/be0966703b92ba5e40901ac420c8ef416b719973) (yes), [de275a3c](https://github.com/leanprover/lean4/commit/de275a3c8c923c2cc6dfa6d53205d8c91f5911c1) (no) | The exact conversion reported in #12746 was guarded by #14632. The pinned type_checker.cpp (lines 237–245, 250, 446) validates the index before narrowing. The broader #16279 later closed the issue. Its absence alone would misclassify this entry. |
| [20260722 · #14484 — missing check on an opaque declaration](https://github.com/leanprover/lean4/issues/14484) | [472f5c03](https://github.com/leanprover/lean4/commit/472f5c03e9ca231419199bcae3697898c346b9ee) (yes) | A metaprogram exposed a missing kernel check. Restricting source tactics is distinct from fixing the kernel. |
| [20260725 · Counterexample to the Lean Conjecture (#14577)](https://leanprover.zulipchat.com/#narrow/channel/270676-lean4/topic/Counterexample.20to.20the.20Lean.20Conjecture.20.28Soundness.20Bug.29/near/613316580) | [f839b65b](https://github.com/leanprover/lean4/commit/f839b65ba4ddbd1079a2327e5a101d7211203742) (yes) | Kernel inductive declaration. The discussion also records historical disagreement and shared failures among external checkers. |
| [20260731 · #14613 — recognize sorts as Prop up to normalization](https://github.com/leanprover/lean4/pull/14613) | [c8f4a42d](https://github.com/leanprover/lean4/commit/c8f4a42dedf288d266daf7256c0c2139d48e550b) (yes) | Kernel proof irrelevance and normalized universes. |
| [20260731-2 · #14616 — reject references to nested auxiliary types](https://github.com/leanprover/lean4/pull/14616) | [39f44348](https://github.com/leanprover/lean4/commit/39f44348a1bf21e76cc276c84f9947e6a017055b) (yes) | The reported declaration used metaprogramming, but the defect was in the kernel. |
| [20260817 · #14806 — order-independent definitional equality cache](https://github.com/leanprover/lean4/pull/14806) | [c1816434](https://github.com/leanprover/lean4/commit/c181643429983ef2908315c1eb6a1ccdbaa66086) (yes) | Kernel conversion cache. |
| [20260818 · #14807 — require a sort in is_prop](https://github.com/leanprover/lean4/pull/14807) | [68eb29f1](https://github.com/leanprover/lean4/commit/68eb29f17fb4a01d170c2574a48c1cb6ac96f52d) (yes), [c1782919](https://github.com/leanprover/lean4/commit/c1782919b67059caf92418eec1a64cd45a6d44c6) (yes) | Kernel projection and proof irrelevance. The PR reports that an earlier nanoda shared the defect. Includes the inductive-header follow-up. |
| [20260818-2 · #14833 — require GMP 6.3.0](https://github.com/leanprover/lean4/pull/14833) | [ec32614f](https://github.com/leanprover/lean4/commit/ec32614fa5a711cf2177c395a07a5b59bfc77f00) (yes) | Build requirement for official releases. Numeral arithmetic depends on the linked implementation. |
| [20260819 · #14838 — freeze objects on reference-count overflow](https://github.com/leanprover/lean4/pull/14838) | [e969d773](https://github.com/leanprover/lean4/commit/e969d773d91fe12927171850109fb8aa84684f7b) (yes) | Runtime reference counting. See the separate cascade fix below. |
| [20260920 · #15241 — preserve sticky counts in deletion cascades](https://github.com/leanprover/lean4/pull/15241) | [85460834](https://github.com/leanprover/lean4/commit/85460834fdf2deef8016319c888f6279a12fb832) (no) | Runtime reference counting. This later correction to #14838 is absent from the pin. Lean Golf false acceptance is unverified. |

Twenty-one entries have a relevant fix in the pin. The Lean 3 stale-cache report has an upstream diagnosis and a successful rebuild. One later runtime fix, #15241, is missing. The release still has the earlier deletion-cascade implementation. The upstream regression in the fixing PR exercises the C runtime. No issue-specific false-proof reproduction was run through Golf for that entry, so its applicability to a Golf submission is **unverified**. The ordinary negative control `theorem LeanGolf.fixture : False := by decide` exited 1 at submission compilation with “Tactic `decide` proved that the proposition False is false”. It supplies no evidence about the runtime defect. [Pinned runtime](https://github.com/leanprover/lean4/blob/v4.33.1/src/runtime/object.cpp#L334) · [Corrective PR and regressions](https://github.com/leanprover/lean4/pull/15241)

The corrective PR does contain a pure Lean model. I extracted its true theorem `isNeverFreed_unsigned` and its five model abbreviations into a scratch packet. Running `lake -q --no-build exe golfcheck ../issue-15241 ../issue-15241/Candidate.lean` with replay enabled exited 1 at compilation. The upstream `bv_decide` proof reported a “potentially spurious counterexample” because the pinned tactic abstracted two abbreviations. With the same statement and explicit unfolding, the public checker again exited 1, this time with `disallowed axiom isNeverFreed_unsigned._native.bv_decide.ax_1_5`. This checks the model proof against Golf's policy. Neither invocation exercises the C runtime or accepts a false statement. The scratch input and both JSON verdicts are in `issue-15241/`. [Upstream model theorem](https://github.com/leanprover/lean4/blob/85460834fdf2deef8016319c888f6279a12fb832/tests/elab/rc_model.lean#L299)

The 20231010 entry concerns tracking compiler trust. Ordinary use of `native_decide` was explicitly excluded by Bernstein. The 20180409 entry concerns frontend error reporting. An example command that fails to report an exception supplies no named theorem for replay. For 20171217, upstream located the error in the Lean 3 equation compiler. The report does not establish how a fresh replay of that historical certificate would behave. For 20210308 the external checkers actually reported failure on stale compiled data, and a clean rebuild resolved it. These frontend and cache incidents are the entries for which an independent read of the compiled result changes the evidence available. The 20220225, 20260722, 20260725 and 20260731-2 reports illustrate why a metaprogram in the report is insufficient evidence for an elaborator-only classification. Their fixes address kernel checks. Re-running the same affected kernel could reproduce the same decision.

## Compiler-trust controls

The public command was `lake -q --no-build exe golfcheck PACKET FILE` on a fresh fixture declaring `LeanGolf.fixture : True`. The repository already had distinct controls for `Lean.trustCompiler`, `@[implemented_by]` and `@[extern]`. The source fixture count was 47 before and after, and there were 56 Lean files under `tests/controls` before and after. Four new compiled-certificate test cases and three replay-failure test cases live in Python.

| Input in tests/controls | Public exit | Observed reason |
| --- | ---: | --- |
| source/native-decide.lean | 1 | source lint failed: banned token native_decide |
| source/of-reduce-bool.lean | 1 | source lint failed: banned token Lean.ofReduceBool |
| source/qualified-of-reduce-bool.lean | 1 | source lint failed: banned token Lean.ofReduceBool |
| source/compiler-axiom.lean | 1 | disallowed axiom Lean.trustCompiler |
| source/implemented-by.lean | 1 | source lint failed: banned token @[ |
| source/extern.lean | 1 | source lint failed: banned token @[ |
| axiom/native-config.lean | 1 | disallowed axiom LeanGolf.fixture._native.decide.ax_1_1 |

The four compiled fixtures prove only `True`. Calling the existing `--verify` entry point directly isolated the axiom policy. The native tactic produced `LeanGolf.fixture._native.native_decide.ax_1_1`. The direct trust proof produced `Lean.trustCompiler`. Each spelling of `ofReduceBool` produced both `Lean.ofReduceBool` and `Lean.trustCompiler`, with the former in the rejection reason. The internal command exited 0 when it returned a certificate verdict containing a rejection reason. The public command maps that reason to exit 1. The two original `ofReduceBool` source snippets are lint fixtures, so they cannot stand in for this compiled check.

## Record acceptance

Both the read-only PR check and the default-branch verifier invoke `scripts/in-container.sh`. That trusted script enables record replay before invoking the existing `golfcheck`. Only after statement identity, fingerprint, local declaration policy and axiom checks succeed does the record path run Lean's bundled `leanchecker GolfSubmission`. It then exports the named theorem and its transitive dependencies from the same scratch object and streams them to nanoda. The pipe propagates failure from either executable. Nanoda requires the named theorem to be present and permits only `propext`, `Classical.choice` and `Quot.sound`. The checker emits a successful score only after both replay processes succeed. The original proof checks retain their shared 120-second deadline. The two added checks share a separate 120-second deadline. The container allows 20 seconds for setup beyond those budgets. The writer receives its usual receipt only after the trusted verifier succeeds.

The Lean toolchain itself pins lean4checker. Its executable was renamed `leanchecker` when it moved upstream. Its normal module replay trusts imports and shares the compiler's Lean kernel implementation. Nanoda is the independent Rust checker. It rechecks the proof's exported dependency closure, including the library declarations that the proof actually uses. The pinned exporter and the conversion from `.olean` to its interchange format remain part of the trust boundary. Agreed results on this finite catalog cannot exclude shared checker or runtime defects. No statistical holdout applies to this exact replay. [Upstream lean4checker notice](https://github.com/leanprover/lean4checker) · [Pinned exporter](https://github.com/leanprover/lean4export/tree/15f6055e299ad5b89345e533cc2192f4cc00f659) · [Pinned nanoda](https://github.com/ammkrn/nanoda_lib/tree/90b9055e25a4e4a3fd0ad324649af8576dfa5754)

There is no v4.33.1 exporter tag. The v4.33.0 exporter was built using the actual v4.33.1 toolchain and produced format 3.1.0. On minif2f-mathd_numbertheory_101, leanchecker replayed the submission in 8.25 s, export took 4.30 s, and nanoda checked 221 declarations in 0.34 s. The trial used a file to measure each process. With the default optional axiom-printing setting and no print destination, nanoda also reported one pretty-printer diagnostic. The CI configuration disables axiom printing and requests the named declaration for presence checking. On the saved export the named record then returned 0 with “Checked 221 declarations with no errors”. Substituting a missing theorem name returned 1. Lean4Lean revision 61ff34dd built against v4.33.1 in 90.91 s and checked the same single local theorem against its imports in 63.28 s. Nanoda was first in the requested order and is the independent checker required by CI. [Lean4Lean revision](https://github.com/digama0/lean4lean/tree/61ff34ddcc852e9cec61a73f3e688b6b2011b78e)

## Replay results and local commits

| Comparison | Outcome |
| --- | --- |
| All current `theorems/*/Record.lean` | 46/46 passed both checkers, with the recorded score and statement fingerprint |
| Superseded proofs for live theorems | 9/9 passed against their original packets |
| Archived theorem packets | 5/5 passed against the formal statements present when the proofs were accepted |
| Distinct complete packets | **60/60 passed**, across ten seeds and 50 subsequent record events |
| Native suite on the merged local main | **140 passed** in 424.74 s; process exit 0 |
| Per-proof elapsed time | Sum 3,497.59 s for the 60 successful checks, range 11.97–211.98 s |
| Resumed sweep | 3,120.13 s elapsed. Five successes carried over from the same code. Largest individual RSS reported by `/usr/bin/time -l` was 5,878,202,368 bytes |

The job harvested 106 rows. It re-used a result for the 46 live packets where all four files matched a historical input byte for byte. The 60 distinct proofs were actually checked. All 106 rows were matched back to Git at their recorded revisions, including both the proof and reference bytes. Historical verification concerns the formal statement in that revision. It preserves the five archives and their original status.

The first implementation made the two replays share the original proof-checking clock. It recorded 16 successes and four timeouts in 20 completed attempts. Two timeouts occurred in the original stages and two during replay. After the clocks were separated, an initial run recorded five successes and three timeouts in eight completed attempts. Both experimental runs started under a shell already at niceness 10, so the extra adjustment yielded niceness 20. The resumed sweep used the requested effective niceness 10. An isolated original-path check of minif2f-aime_1984_p5 returned 0 at score 155 in 86.71 s. The final two-checker run accepted each of the four originally timed-out records with the published score and fingerprint. No timeout was counted as a pass.

The original repository suite had 116 passes and seven failures in 439.86 s. All seven failures were stale assertions that the seed account still held the current record. Each corresponding proof had passed. The revised test checks the original seed holder against the first historical event and the current holder's proof bytes and metadata against the winning submission and final event. Before the upstream merge, the final replay code passed all 130 tests in 612.62 s.

| Local commit | Change |
| --- | --- |
| `bc1bc0f6c5ef357c6b86e9ee5d5e33433b0f3e14` | Require both replay processes before issuing a successful record verdict, pin the tools and add controls |
| `c253d05fb1a0afed73824a54a0af5607b5141c3f` | Preserve the original proof deadline and give the two replays a separate bounded deadline |
| `162cd97b0e8c445659c98c2df563bb7da8ea2cf7` | Merge the upstream leaderboard metadata changes on local main |

The frozen corpus was from `4c77a37b6912692527b8322ffd40aed078556dd6`. Upstream main reached `d3ab755e1c9819c551496fafb0e04759b88fe58a` during the job. The entire theorem tree, history, toolchain, native checking inputs and replay binaries used for this experiment stayed identical across the merge. The code is committed locally. `egress-gate scan` passed on all nine changed repository files, including this report. Docker's daemon was unavailable, so verification used the pinned native arm64 toolchain. The Linux image and hosted Actions run remain unverified.

## Reproduction

Use the local Lean Golf commits listed above and Mathlib packages matching `lake-manifest.json`. From the parent of the three checkouts, the native build and replay commands are:

```sh
export PATH="$HOME/.elan/bin:$HOME/.cargo/bin:$PATH"
git -C lean4export checkout --detach 15f6055e299ad5b89345e533cc2192f4cc00f659
git -C nanoda_lib checkout --detach 90b9055e25a4e4a3fd0ad324649af8576dfa5754
(cd lean4export && ELAN_TOOLCHAIN=leanprover/lean4:v4.33.1 lake build lean4export)
(cd nanoda_lib && cargo +1.94.0 build --release --locked -j 2)
export PATH="$PWD/lean4export/.lake/build/bin:$PWD/nanoda_lib/target/release:$PATH"
cd lean-golf
```

Run the following in the Lean Golf checkout. The Dockerfile supplies the equivalent build steps for CI.

```sh
export PATH="$HOME/.elan/bin:$PATH"
ulimit -Sn 4096
export LEAN_NUM_THREADS=2
lake build golfcheck
python3 -m pytest -q tests tests/check_workflows.py
export LEAN_GOLF_RECORD_REPLAY=1
for record in theorems/*/Record.lean; do
  lake -q --no-build exe golfcheck "${record%/*}" "$record" || exit 1
done
```

The job's `replay.py` additionally checks each published score and statement hash and extracts historical proof and reference files at their original commits. Run `python3 replay.py` from the job root at effective niceness 10 with the Lean Golf, lean4export and nanoda_lib checkouts as siblings. The raw rows are in `REPLAY.jsonl`. The interrupted shared-clock and initial separate-clock runs are retained in `FIRST_REPLAY.jsonl` and `SECOND_REPLAY.jsonl`. To reproduce the actual resume, use `python3 replay.py SECOND_REPLAY.jsonl`. A clean run needs no checkpoint. `CONTROLS.json` contains both the process exits and the returned verdicts for the compiler controls.

## Referee verdict

- **CONTROLS:** No assumption overrode the controls. `CONTROLS.json` records seven public exits of 1 and four compiled-certificate rejections. Three replay-failure tests separately forced leanchecker, the exporter and nanoda to fail. The public result was invalid in all three.
- **CONTRADICTING:** No contrary outcomes were discarded from the verdict. `FIRST_REPLAY.jsonl` retains four timeouts, `SECOND_REPLAY.jsonl` retains three, and `REPLAY.jsonl` identifies each successful record result. The missing #15241 correction and both unsuccessful model attempts are reported above.
- **LABELS:** No issue-closure date or record-holder label established the result. The pinned `src/kernel/type_checker.cpp:237` confirms the earlier #12746 range guard despite a later closing commit. The final harvest checked 60 distinct raw proof/packet combinations against Git, including their scores and statement hashes. The original tests exposed seven obsolete seed-holder labels.

**New scientific finding:** No. The delivered result is an engineering change and an exact replay of published records. Closing the runtime question requires evidence specific to #15241. A toolchain update to a release containing its correction, followed by the same full replay with a matching Mathlib, would remove that particular missing patch. A Linux CI run would separately establish the image build and hosted timings.
