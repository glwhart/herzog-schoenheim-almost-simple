# Check of Menon's Lean proof for solvable groups (14 Dec 2026)

For one family of groups (socle PΩ₈⁺(pᶠ) with p odd and f ≥ 60, Remark 5.3 of the paper) the proof uses
Menon's theorem that every finite solvable group satisfies the Herzog–Schönheim conjecture: M. Menon,
arXiv:2611.11002v1 (Nov 2026). The preprint has not been refereed. Its Lean 4 proof is at
github.com/Jostamon/erdos274-hs-solvable, commit d701dec (2 Oct 2026), 8,877 lines, Lean 4.35.0-rc2 with
Mathlib from its cache. We built and checked it on the BYU cluster (job 16377105, 13 min):

1. `lake build` of the whole project from the author's sources: 2277 jobs, no errors. No `sorry` and no
   warning outside `Challenge.lean`, which only states the problem.
2. Our own statement (`MyCheck.lean`, written by us from the definition of a coset partition: every element
   of G lies in exactly one of g_i H_i, k ≥ 2) proved from the author's `herzog_schonheim_solvable`.
   `our_HS_finite_solvable`, `herzog_schonheim_solvable` and `erdos_274_solvable` depend only on
   propext, Classical.choice, Quot.sound. OURCHECK_OK in `build.log`. (`MyCheckM.lean` is the
   module-syntax variant, kept in case the plain file failed; it was not needed.)
3. `leanchecker Solution` (job 16378404, `lc.log`) exits 0, but by default it replays only the declarations
   of the final module and trusts the compiled files of the modules it imports, which hold almost all of
   the proof. The line "leanchecker exit 0" in `build.log` is the exit code of the `tail` after the pipe in
   `build.sbatch`, not of `leanchecker`. The full replay from scratch, `leanchecker --fresh Solution`
   (job 16378590, `lcfresh.log`), rechecks every declaration of the proof and of the parts of Mathlib it
   imports in Lean's kernel: 12 min, exit 0.

Before building, grep found no `native_decide`, `#eval`, `run_cmd` or IO code, and no `axiom`,
`implemented_by` or `extern` declarations in the author's files.

The mathlib cache download (`fetch.sh`, run on the login node because compute nodes have no internet)
failed for every file until `SSL_CERT_FILE` pointed at `/etc/pki/tls/certs/ca-bundle.crt`. In the scripts
and logs here the user name in the scratch paths is replaced by `$USER` (`%u` in the `#SBATCH` line).

Remaining trust: the Lean kernel and Mathlib's definitions. No human has read the formal proof.
