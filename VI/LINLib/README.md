# LINLib Model Library

This is a large collection of linear and quadratic models. Some of the the instances also contain discrete variables. Models are from https://github.com/GAMS-dev/gamsworld/tree/master/LINLib (details of each model can also found in this link)

## Generate standalone MCP models

From the repository root, export the continuous LP instances to `AVI/<instance>.gms`:

```bash
python3 VI/LINLib/generate_instances.py --verify
```

For example, `instances/agg.gdx` produces `AVI/agg.gms`. Each exported file contains the MCP formulation and GAMS code that recreates its matching `poly.txt` before the final solve. The exported model can be run without the original GDX file or the Python extraction helper:

```bash
cd AVI
gams agg.gms mcp=path
```

`poly.txt` is written in the run's working directory. For a PATHVI run, enable a solver option file containing `crash_method pathvi` and `pathvi_filename poly.txt`, using a PATH build that supports those options.

To generate only selected instances, or rebuild existing exports:

```bash
python3 VI/LINLib/generate_instances.py --select agg agg2 --verify
python3 VI/LINLib/generate_instances.py --overwrite --verify
```

The generator uses `instances/` as its input directory and `AVI/` as its output directory by default (`VI/` for the QCPs of `--qcp`, whose feasible sets are not polyhedral). Existing output files are skipped unless `--overwrite` is supplied. Other directories can be selected with `--instances-dir` and `--output-dir`.

Only continuous LPs are exported by default, with `--quad=0` (continuous QCPs too with `--qcp`; see below). Instances with discrete variables, quadratic terms, or cones are skipped. The summary and per-instance results are recorded in `generation_report.json`; failed conversions have diagnostic logs in `generation_logs/`.

Most exports preserve the JAMS-generated MCP source and insert the polyhedral row writer. The row names come from the exported complementarity pairs because JAMS can remove rows during preprocessing. Consecutive row names are written with compact GAMS loops, and models with no polyhedral rows create an empty file. If JAMS rejects a continuous LP before writing a model, `export_lp_mcp.gms` exports its affine VI's KKT system directly, retaining fixed bounds, constant constraints, and ranged rows. The report identifies these fallback exports.

With `--verify`, the generator executes a temporary copy of each new model with its final solve disabled and checks that it recreates the expected row list. This checks the standalone source and polyhedral metadata without solving the benchmark instances.

Packaging tests can be run with `python3 -B -m unittest discover -s VI/LINLib -p 'test_generate_instances.py'`. The optional GAMS regression test, `python3 -B VI/LINLib/test_generate_instances.py --gams-tests`, also checks the direct exporter on a small LP with equality, inequality, and ranged constraints.


## Quadratic programs with chosen conditioning

The generator can add a quadratic term to each continuous LP, so the export is the KKT system of the QP

    min c'x + 1/2 qscale x'Qx   subject to the LP's constraints,

written as the VI `F(x) = c + qscale*Q*x` over the LP's feasible set. `Q` has eigenvalues `d_j = 10^((j-1)/(n-1)*qcond)`, so with no negative or zero eigenvalues it is positive definite with condition number `10^qcond` and the QP has a unique solution.

| Option | Default | Meaning |
|---|---|---|
| `--qtype` | `none` | `none` (the LP), `diag` (`Q = D`) or `householder` (`Q = G D G'`, `G = (I - 2 p3 p3')(I - 2 p2 p2')(I - 2 p1 p1')` with random unit vectors `p_k`) |
| `--qcond` | 4 | log10 of the condition number |
| `--qscale` | 1 | multiplier of `Q` |
| `--qseed` | 1 | random seed |
| `--qneg` | 0 | fraction of negative eigenvalues (a nonconvex QP; the KKT system is still an AVI) |
| `--qzero` | 0 | fraction of zero eigenvalues (never the first or last) |

`Q` is never formed. For `householder`, `G'x` and `G(DG'x)` go through six free variables (the scalars `p_k'y` of the reflections), defined by six linear equations that are part of the VI map, so the VI's constraint set and `poly.txt` are exactly the LP's. Each row of `F` has a handful of nonzeros, so large LPs stay sparse.

The export is named `<instance>_q<type><qcond>`, with any other option that differs from its default appended (`agg_qh4`, `agg_qd8`, `agg_qh4s2` for seed 2). Its header documents the construction and the command that regenerates it. QPs are exported through JAMS only; an LP that needs the direct fallback exporter is reported as failed.

References: J. J. Moré and G. Toraldo, Algorithms for bound constrained quadratic programming problems, Numerische Mathematik 55 (1989) 377–400; Y.-H. Dai and R. Fletcher, Projected Barzilai–Borwein methods for large-scale box-constrained quadratic programming, Numerische Mathematik 100 (2005) 21–47.

## Quadratically constrained programs (QCPs)

LINLib also has 26 continuous QCPs (families `cl`, `q`, `qt`, `qssp` and `nql`): a linear objective with convex quadratic constraints. With `--qcp` they are exported too, as the KKT system of the VI `F(x) = c` over the QCP's feasible set:

```bash
python3 VI/LINLib/generate_instances.py --select cl3a13l1 --qcp --verify
```

`poly.txt` then lists only the linear rows: rows whose exported definitions contain a product of variables are left out, since they are not polyhedral. The export keeps the instance name and gets a header saying so. Without `--qcp`, QCPs are skipped as before, and `--qcp` cannot be combined with `--qtype`.

## What does the experiment do?

We reformulate an LP problem as an AVI problem, and solve it using PATH and PATHVI as crash method.

You can run the experiment in the following way.

`bash virun_buff.sh <instance_name>`

where instance_name is the name of the GDX file in `instances/` folder (e.g. `10teams.gdx`).

** Note that the script will only run on the problems which are LP problems and only contain continuous variables, as there are some MIP problems and quadratic problems in LINLIB.

The result will be stored in a created folder `logs/` and the running log of PATH and PATHVI as crash method will be concatenated and stored in `logs/<instance_name>.log`.

## Change of PATH options and PATHVI options

The normal PATH option is specified in path.opt and the PATHVI as crash is specified in pathvicrash.opt.

