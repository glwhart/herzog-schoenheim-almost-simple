# Software versions used for the computations

Recorded 27 Nov 2026 from the cluster environment, the Julia project in `env/` (`Project.toml` and
`Manifest.toml`).

| software | version |
|---|---|
| Julia | 1.11.7 |
| GAP.jl | 0.17.11 |
| GAP | 4.16.1 (GAP_jll 400.1600.106, GAP_lib_jll 400.1600.100) |
| SmallGrp (SmallGroups library) | 1.7.0 |
| CTblLib (character table library) | 1.3.11 |
| TomLib (tables of marks) | 1.2.11 |
| ClassicalMaximals | 1.1 (Hauck, Horn, Pfersdorff, Seeger, Siccha) |
| AtlasRep | 2.1.12 |
| PrimGrp | 4.0.3 |
| TransGrp | 3.6.5 |

The GAP packages live in the Julia depot on `/nobackup/autodelete` (see `env.sh`), which the cluster may
purge. The Manifest pins every version, so the environment can be rebuilt with `Pkg.instantiate()`.
