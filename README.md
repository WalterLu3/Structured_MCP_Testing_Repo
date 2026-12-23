# Structured MCP Testing Repository

This repository contains models, scripts, and computational experiments for studying structured equilibrium problems. It supports two main workflows:

- Generate mixed complementarity problem (MCP) instances, including MCPs with variational inequality (VI) structure, and add new test problems.
- Reproduce the thesis experiments on PATHVI, linear algebra basis packages, stochastic optimization, and stochastic equilibrium.

General MCP/VI extraction uses `extractProblem.py` from the repository root. Stochastic optimization and stochastic equilibrium experiments are run directly from their respective directories.

## Requirements

- **Python 3** for the extraction scripts. These scripts use only the Python standard library.
- **GAMS** for running models and experiments, with the `gams` executable available on your `PATH` and a valid license for the selected model size and solvers. Listing, registration, and extraction only require Python.
- **PATH** for solving MCPs.
- **An MPEC solver**, such as NLPEC or KNITRO, for the MPCC, QPCC, LPCC, MPEC, QPEC and LPEC models.
- **MPSGE**, as included with GAMS, for MPSGE models.
- **EMP support**, including JAMS or ReSHOP as required by the selected model. The stochastic equilibrium algorithms and several stochastic optimization experiments use ReSHOP, including its embedded modeling syntax. Other experiments use PATHNLP or an LP/NLP solver.
- **An experimental PATH build** for the PATHVI crash method and the experimental basis package options. Availability depends on the solver build; these options should not be assumed to exist in a standard installation.
- **A compiled UMFPACK basis library** when testing the UMFPACK option.

The optional Jacobian visualization tool also requires `gams.transfer` and Matplotlib. See [visualization_tool/README.md](visualization_tool/README.md).

The [`solver/`](solver/) directory contains an experimental PATHVICRASH build for macOS on Apple Silicon. See the [installation instructions](solver/README.md) to register it in GAMS as `pathvicrash`.

## Repository layout

| Path | Purpose |
| --- | --- |
| [`extractProblem.py`](extractProblem.py) | Register, list, or extract models individually or from a text list. |
| [`problems.json`](problems.json) | Central registry of types, problem names, source files, and detected runtime options. |
| [`problems.txt`](problems.txt) | Example names-only list for batch extraction. |
| [`MCP/`](MCP/) | Standard MCP models, including selected MCPLIB problems and MCP models of the GAMS Model Library. |
| [`VI/`](VI/) | Standalone models with VI structure and supporting experiments. |
| `NCP/`, `LCP/`, `AVI/` | Complementarity and VI models of the more specific types described in [Problem types](#problem-types), including the MCP models of the GAMS Model Library. |
| `MPCC/`, `QPCC/`, `LPCC/`, `MPEC/`, `QPEC/`, `LPEC/` | Optimization problems with complementarity or equilibrium constraints; see [Problem types](#problem-types). |
| `EMP/`, `MPSGE/` | Models that need EMP information or MPSGE to specify them, including the MPSGE models of the GAMS Model Library; see [Problem types](#problem-types). |
| [`VI/LINLib/`](VI/LINLib/) | LINLib instances and scripts for reformulating continuous LPs (and QPs, QCPs) as VIs/MCPs; the LP and QP exports are in `AVI/`, the QCP exports in `VI/`. |
| [`VI/vimod/`](VI/vimod/) | Additional VI datasets and experiment scripts. |
| [`VI/small_test/`](VI/small_test/) | Small VI examples and solver option files. |
| [`stochastic_optimization/`](stochastic_optimization/) | Clear Lake stochastic optimization models and solution algorithms. |
| [`stochastic_equilibrium/`](stochastic_equilibrium/) | Stochastic equilibrium models, scenario-tree data, and risk decomposition algorithms. |
| [`reshop_demo/`](reshop_demo/) | Additional ReSHOP demonstrations. |
| [`visualization_tool/`](visualization_tool/) | Tools for inspecting Jacobian structure. |

## Getting started

Clone the repository and change to its root directory:

```bash
git clone https://github.com/WalterLu3/Structured_MCP_Testing_Repo.git
cd Structured_MCP_Testing_Repo
```

The examples below use `python3`; `python` can be used if it points to Python 3.

List the standalone model names available for extraction:

```bash
python3 extractProblem.py list --type MCP
python3 extractProblem.py list --type VI
```

`list` also selects by the type of problem a model poses, in any folder, and by metadata tag (see [Model metadata](#model-metadata)):

```bash
python3 extractProblem.py list --math-type LCP
python3 extractProblem.py list --type EMP --math-type AVI
python3 extractProblem.py list --tag multiple-solutions
```

Extract an MCP model and run a small instance with PATH:

```bash
python3 extractProblem.py extract \
    --type LCP \
    --select bai_huang

cd tempMCPs
gams bai_huang.gms mcp=path --dimension=10
cd ..
```

The source is copied unchanged to `tempMCPs/bai_huang.gms`, retaining its default dimension of 200. The GAMS call above overrides that value for this run. The `tempMCPs/` folder is created automatically and ignored by Git. Extracted models with different names can coexist; extracting the same name again replaces that file after a successful copy. Names are shared across types, so models with the same `--select` value would use the same output path; `addProblem` therefore keeps names unique across types. An existing root-level `tempMCP.gms` is left untouched.

To extract several registered models, put one name per line in a text file, such as the included [`problems.txt`](problems.txt):

```text
# problems.txt
agg
bai_huang
dirkse2
```

```bash
python3 extractProblem.py extractList --file problems.txt
```

The command looks up each name across all types in `problems.json`; no `--type` is needed. This example copies the sources to `tempMCPs/agg.gms`, `tempMCPs/bai_huang.gms`, and `tempMCPs/dirkse2.gms`. Their defaults and parameter references are preserved. Extraction does not compile or execute the models.

Blank lines and comments starting with `#` are ignored. Repeated names are extracted once. Each configurable model should define its own defaults so it can be run independently after extraction.

Unknown names, names registered under multiple types, missing source files, and copying errors are reported, and the command continues with later names. Resolve ambiguous names with the single-model `extract --type ... --select ...` command. A final summary reports extracted, skipped, and failed entries. The exit status is nonzero if any entries failed; skipping duplicates alone is successful. The input file path is relative to the caller's working directory; outputs always go into this repository's `tempMCPs/` folder.

## Extracting problem instances

The examples below assume the repository root as the current directory:

```text
python3 extractProblem.py extract --type PROBLEM_TYPE --select MODEL_NAME
```

| Argument | Description |
| --- | --- |
| `--type` | Required. Selects the type folder, such as `MCP` or `VI`; see [Problem types](#problem-types). |
| `--select` | Required. Selects the model name without the `.gms` extension. |

The root script copies `<type>/<model>.gms` to `<repository>/tempMCPs/<model>.gms`, regardless of the directory from which the script is invoked. It prints the completed output path. The source is copied byte for byte, including parameter defaults, `%...%` references, solve statements, and any code that writes `poly.txt`. A failed copy preserves the previous output.

The Python extractor accepts only `--type` and `--select`; model parameters are supplied directly to GAMS when running the copied file. Each parameterized source should define defaults using this pattern:

```gams
$if not set dimension $set dimension 200
```

For example, extract the thesis MCP example and run it with its default dimension of 200:

```bash
python3 extractProblem.py extract \
    --type LCP \
    --select bai_huang

cd tempMCPs
gams bai_huang.gms mcp=path
cd ..
```

To use another dimension, run `gams bai_huang.gms mcp=path --dimension=543` from `tempMCPs/`. This overrides the default for that run without editing the copied file.

To extract an existing VI-structured MCP, use the Bertsekas optimal control model:

```bash
python3 extractProblem.py extract \
    --type VI \
    --select bert_oc
```

This VI model has a fixed mesh in its source file.

Extraction requires no GAMS installation and does not validate GAMS syntax. Compilation and execution happen when the copied model is run with GAMS. Extraction copies only the selected `.gms` file; any include files or external data must be made available separately. A source model that uses EMP still requires the corresponding EMP solver when executed.

GAMS writes relative output files, including `poly.txt`, in the run's working directory. Run models from `tempMCPs/` to keep these files beside the extracted source. Solver option files and any other runtime inputs must also be available in that working directory. Running `gams tempMCPs/<model>.gms` from the repository root instead uses the repository root as the working directory.

The `list` command reads the central [`problems.json`](problems.json) registry and prints registered model names for the requested type in alphabetical order. Only models whose source files exist locally are printed; missing registered files produce warnings on standard error. Unregistered files and helper scripts are not listed. For example, the dataset loader `VI/vimod.gms` is not registered as a standalone problem.

The registry includes the large generated models excluded from Git. Their registrations remain valid when the corresponding files are missing from a checkout; generate the files locally to make them available for listing and extraction. Consult the collection-specific documentation for model inputs. The thesis's `exampleVI` is an example users can add rather than an existing registered problem.

Help is available with:

```bash
python3 extractProblem.py --help
python3 extractProblem.py extract --help
```

The registered type folders are described in [Problem types](#problem-types); more can be added with `addType`. The numerical data in pre-generated LP models are fixed at generation time. Use the GAMS entry points below for stochastic experiments.

### Generating the LINLib LP collection

Export the continuous LPs in `VI/LINLib/instances/` as standalone `AVI/<instance>.gms` models (each is the affine VI of an LP over its polyhedral feasible set):

```bash
python3 VI/LINLib/generate_instances.py --verify
```

Each generated file includes GAMS code that writes its own `poly.txt` before the final solve. For example, `AVI/agg.gms` contains the MCP formulation for `agg` and the matching polyhedral row information. The original GDX file is not required to run that exported model.

The batch generator skips non-LP instances and existing output files. Use `--select agg` to select an instance or `--overwrite` to rebuild exports. With `--verify`, it checks each model's poly writer in a temporary directory with the final solve disabled. Each export begins with its [metadata block](#model-metadata). Results are recorded in `VI/LINLib/generation_report.json`. See the [LINLib instructions](VI/LINLib/README.md) for filtering, fallback exports, and additional options.

Generate any missing LINLib model before selecting it for extraction. For example:

```bash
python3 VI/LINLib/generate_instances.py --select agg --verify
python3 extractProblem.py extract --type AVI --select agg
```

The extractor requires the selected `.gms` file to exist; missing models produce an error with a suggestion to use the `list` command.

### Generating QPs from the LINLib LPs

With `--qtype`, the generator adds a quadratic term with a chosen condition number to each LP, turning it into a QP over the same feasible set: `F(x) = c + qscale*Q*x` with `Q = D` (`--qtype diag`) or `Q = G D G'` (`--qtype householder`, three random Householder reflections, as in Moré and Toraldo's and Dai and Fletcher's test problems). `D` has eigenvalues from 1 to `10^qcond`. The export is named after the instance and the options, for example `VI/agg_qh4.gms`, and its header records how to regenerate it:

```bash
python3 VI/LINLib/generate_instances.py --select agg --qtype householder --qcond 4 --verify
```

The repository includes `AVI/<lp>_qh4` and `AVI/<lp>_qh8` for ten Netlib LPs (afiro, adlittle, sc50a, blend, share2b, israel, agg, bandm, scfxm1, 25fv47). See the [LINLib instructions](VI/LINLib/README.md#quadratic-programs-with-chosen-conditioning) for the other options.

With `--qcp`, the generator also exports LINLib's 26 continuous QCPs (linear objective, convex quadratic constraints) as VIs over their feasible sets, with `poly.txt` listing only the linear rows; see the [LINLib instructions](VI/LINLib/README.md#quadratically-constrained-programs-qcps).

## PATHVI experiments

The PATHVI experiments compare three crash configurations: PNewton, Lemke ray start, and PATHVI ray start. First extract a model with VI structure, such as `bert_oc`, as shown above.

Create or edit `tempMCPs/path.opt` with one of the following configurations.

**PNewton**

```text
crash_method pnewton
```

**Lemke ray start**

```text
crash_method none
crash_perturb 0
lemke_start first
```

**PATHVI ray start**

```text
crash_method pathvi
pathvi_filename poly.txt
```

Run the extracted model with the configured PATH solver and enable its option file:

```bash
cd tempMCPs
gams bert_oc.gms mcp=path optfile=1
cd ..
```

This command assumes the intended PATH build is registered as `path` in GAMS. If it is registered under another solver name, use that name and its corresponding option filename.

The PATHVI configuration requires `poly.txt`, containing one polyhedral row name per line. For the standalone `bert_oc` example, the extracted `bert_oc.gms` writes this file before its solve statement. With the commands above, it is written to `tempMCPs/poly.txt`. Other models and reformulations must provide the matching row information in the working directory. The names must match the model being solved.

Run each configuration separately and compare the solution status, timings, and iteration counts in the GAMS listing and solver output. Additional examples are available under [`VI/`](VI/).

## Linear algebra basis package experiments

These experiments compare the solution times obtained with different basis factorization and update packages. Generate an MCP instance such as `bai_huang`, then select one method in `tempMCPs/path.opt`:

```text
factorization_method lusol
```

The thesis considers `lusol`, `blu_lusol`, `highs`, `conopt`, and `umfpack`. Use a PATH build that supports the selected method.

For UMFPACK, specify both the method and the path to the compiled basis library:

```text
factorization_method umfpack
factorization_library_name /absolute/path/to/compiled/umfpack_basis_library
```

Run the generated model with the option file enabled:

```bash
cd tempMCPs
gams bai_huang.gms mcp=path optfile=1
cd ..
```

Use the same instance, starting point, and other solver options when comparing packages. Preserve each run's listing or log before running the next configuration.

## Stochastic optimization experiments

These experiments use the Clear Lake stochastic optimization example to compare the Rockafellar–Uryasev and equilibrium formulations, as well as direct solution methods and decomposition algorithms. Solution times and PATH iteration counts are used to assess performance.

Starting from the repository root, change to the experiment directory and run the main GAMS script:

```bash
cd stochastic_optimization
gams clearlak-ecvarup_main.gms \
    --nstage=4 \
    --nchildren=3 \
    --randomSeed=1 \
    --experimentType=RU-PATH
```

| Option | Description | Default in the main script |
| --- | --- | --- |
| `--nstage` | Number of stages in the scenario tree. | `4` |
| `--nchildren` | Number of child nodes at each nonterminal node. | `3` |
| `--randomSeed` | Random seed used during data generation. | `1` |
| `--experimentType` | Formulation or solution method to run. | `checkSame` |
| `--iterationLimit` | Iteration limit used by the selected decomposition experiment. | `10` |

Common `--experimentType` values are `RU`, `RU-PATH`, `Equilibrium`, `PD-PATH`, `PD-PATH-LP`, and `PD-PATH-NLP`. The example explicitly selects `RU-PATH`; see the main script for additional choices and parameters.

The main files are:

- [`clearlak-ecvarup_main.gms`](stochastic_optimization/clearlak-ecvarup_main.gms): parameter defaults and experiment selection.
- [`clearlak-ecvarup_model.gms`](stochastic_optimization/clearlak-ecvarup_model.gms): shared variables, equations, data, and models.
- [`experiments/`](stochastic_optimization/experiments/): implementations of the solution methods.

## Stochastic equilibrium experiments

These experiments compare the success rates and solution times of algorithms based on risk decomposition for stochastic equilibrium problems.

Starting from the repository root, change to the experiment directory and run:

```bash
cd stochastic_equilibrium
gams main.gms \
    --data=tree3 \
    --randomSeed=1 \
    --quad=10 \
    --lambda=0.3 \
    --alpha=0.74 \
    --demandType=1 \
    --algorithm=PD-PATH
```

| Option | Description | Default |
| --- | --- | --- |
| `--data` | Scenario-tree dataset: `tree2` or `tree3`, loaded from the matching `.gdx` file. | `tree3` |
| `--randomSeed` | Random seed used during data generation. | `1` |
| `--quad` | Weight controlling the quadratic cost terms in the agents' objectives. | `10` |
| `--lambda` | Risk-aversion weight between expectation and CVaR; use a value in `[0, 1]`. | `0.3` |
| `--alpha` | CVaR confidence level; use a value in `[0, 1)` because the implementation divides by `1 - alpha`. | `0.74` |
| `--demandType` | Demand specification: `1`, `2`, or `3`. | `1` |
| `--algorithm` | Solution algorithm. | `PATH` |
| `--iterationLimit` | Iteration limit for the decomposition algorithms. | `100` |
| `--problemType` | Model variant; the example uses the original equilibrium model, `normal`. | `normal` |

The risk measure combines expectation and conditional value-at-risk:

$$
(1-\lambda)\mathbb{E}(\cdot) + \lambda\operatorname{CVaR}_{\alpha}(\cdot).
$$

For the default `normal` problem type, algorithm choices include `PATH`, `PATH-RN`, `PD`, `PD-PATH`, `PD-CC-PATH`, `PD-TrustRegion-PATH`, and `PD-LineSearch-PATH`. Additional algorithms and model variants are selected in [`main.gms`](stochastic_equilibrium/main.gms).

The main files are:

- [`main.gms`](stochastic_equilibrium/main.gms): experiment execution and algorithm selection.
- [`parameters.gms`](stochastic_equilibrium/parameters.gms): input parameters and their default values.
- [`data_dispatch.gms`](stochastic_equilibrium/data_dispatch.gms): data generation and scenario-tree loading.
- [`model_dispatch.gms`](stochastic_equilibrium/model_dispatch.gms): shared equilibrium models.
- [`algorithms/`](stochastic_equilibrium/algorithms/): implementations of the solution algorithms.
- [`FischerBurmeisterMacros/`](stochastic_equilibrium/FischerBurmeisterMacros/): residual evaluation for the demand specifications.

## Registering problem types and models

### Problem types

The type folders are collections of models written in GAMS. They document the models themselves, not the performance of solvers or the validity of solutions, which are assessed outside this repository. A model file should therefore not select a solver, set solver options, option files or limits, or record solver results. The one exception is `option emp=reshop;` in a model written in ReSHOP's syntax (`embeddedCode reshop`), which the default EMP solver, JAMS, cannot read; we prefer that syntax to the older EMP information file for new EMP models. Solutions reported in the model's source may be quoted in its documentation.

Each model is stored in the folder of the most specific type that describes the problem it poses:

| Type | Problem |
| --- | --- |
| `MCP` | Mixed complementarity problem: nonlinear F, general bounds on the variables. |
| `NCP` | Nonlinear complementarity problem: nonlinear F; each variable has one finite bound or is fixed. |
| `LCP` | Linear complementarity problem: as `NCP`, with affine F. |
| `VI` | Variational inequality: nonlinear F over a general set. Convexity of the set is not tested. |
| `AVI` | Affine VI: affine F over a polyhedral set, including an affine MCP with general bounds. |
| `MPCC` | Nonlinear program with complementarity constraints. |
| `QPCC` | Quadratic objective, linear constraints, and linear complementarity constraints. |
| `LPCC` | As `QPCC`, with a linear objective. |
| `MPEC` | Optimization problem with a VI or other equilibrium problem as a constraint. |
| `QPEC` | Quadratic objective, linear constraints, and an AVI constraint. |
| `LPEC` | As `QPEC`, with a linear objective. |
| `EMP` | Model solved `using emp`, which needs its EMP information to be fully specified. |
| `MPSGE` | Model written in MPSGE, which generates its MCP. |

The type is judged on the problem the model poses, after these simplifications, none of which changes the problem:

- A fixed variable, with equal lower and upper bounds, is removed together with its matched row, since the pair imposes no condition.
- A row matched to a free variable is an equation. In the optimization types it is an ordinary constraint of the outer problem.
- A one-sided bound, x >= l or x <= u, is equivalent to x >= 0 after shifting or reflecting the variable.

For example, an LCP may contain fixed variables and variables with a single finite lower or upper bound. A complementarity model whose variables are all free is a square system of equations and stays in `MCP`. An optimization model with no complementarity pairs left after these simplifications is an ordinary NLP, QP or LP, not an MPEC test problem.

Bounds are often set at run time, so the type is judged on the models that GAMS generates, not on the source text alone.

Each file poses one test problem, which may come in several instances that differ in data or starting point. Select the instance with a runtime option that has a default, such as `run` in [`MCP/kojshin.gms`](MCP/kojshin.gms), so that each GAMS call solves one instance, and document the option's values in the file. The file goes in the folder of the most specific type that covers all of its instances: for example, a file whose instances are LCPs and NCPs goes in `NCP/`. A file whose instances include both complementarity and optimization problems should be split. Other solves are allowed only as part of the model and must be documented, such as an NLP that computes a starting point.

The classes are nested: for example, an LCP is also an NCP, an AVI, and an MCP, and an LPCC is also a QPCC and an MPCC. Choose the most specific one. The complementarity types are solved with GAMS model type `MCP` and the optimization types with `MPEC`. Models that need EMP information or MPSGE go in `EMP/` or `MPSGE/`, whatever their mathematical type.

Models registered before these types were added have moved to the most specific type that fits: `kojshin` to `NCP/`, `bai_huang` to `LCP/`, `dirkse2`, `bert_oc` and `opt_cont` to `AVI/`, and the LINLib LP and QP exports to `AVI/`. When a model moves, `extract` with its old `--type` still finds it through `problems.json`, with a note giving the new type, provided the name is registered under exactly one other type. The EMP models `genlingnep1`-`genlingnep5` have moved from `VI/` to `EMP/`.

### Adding a type

Register a new type and create its folder with:

```bash
python3 extractProblem.py addType --type NCP
```

This adds `NCP` to the top-level `types` array in `problems.json` and creates `NCP/` beside the script. The folder includes an empty `.gitkeep` file so Git can track it before any models are added. An existing real directory with the same name can also be registered; its contents are preserved. Duplicate type names, including case variants, are rejected. Type names must start with a letter and contain only letters, digits, underscores, or hyphens.

The registry records empty types separately from their problems:

```json
{
  "types": ["MCP", "VI", "NCP"],
  "problems": []
}
```

The command preserves all existing problem records; the empty array above only illustrates the structure. A newly registered type has no listed problems until model files and corresponding problem records are added.

```bash
python3 extractProblem.py list --type NCP
```

Import and register a model under the new type, then extract it with the same command structure:

```bash
python3 extractProblem.py addProblem --type NCP --file /path/to/myProblem.gms
python3 extractProblem.py extract --type NCP --select myProblem
```

### Adding a problem

Import a `.gms` source file and register it with:

```bash
python3 extractProblem.py addProblem --type MCP --file /path/to/file/newProblem.gms
```

The type must already be registered. The filename determines the problem name: this example copies the file to `MCP/newProblem.gms` and adds its record to the `problems` array in [`problems.json`](problems.json). The original source is kept. Relative source paths are resolved from the directory where the command is run; destination paths are relative to the repository containing the script.

The problem is then available for listing and extraction:

```bash
python3 extractProblem.py list --type MCP
python3 extractProblem.py extract --type MCP --select newProblem
```

A file already in the intended type folder can be registered in place:

```bash
python3 extractProblem.py addProblem --type MCP --file MCP/myMCP.gms
```

A name already registered under any type, including case variants, is rejected, because extracted models share `tempMCPs/`. Existing destination files are not overwritten; to register an existing unregistered model, pass that file's own path. If copying or saving the registry fails, the new copy is removed and existing files are preserved. The command imports only the specified file, so use standalone models or make their include/data dependencies available separately. Registration copies and records the source without compiling or solving it.

Each problem record contains its name without the `.gms` extension, its registered type, its repository-relative source path, detected runtime option names, and the fields of the model's metadata block, if it has one (see [Model metadata](#model-metadata)). For example:

```json
{
  "name": "myMCP",
  "type": "MCP",
  "file": "MCP/myMCP.gms",
  "options": ["dimension"]
}
```

Each `(type, name)` pair must be unique, and `file` must match `<type>/<name>.gms`. `addProblem` also rejects a name registered under another type. Keep parameter defaults in the GAMS source. Removing an entry removes that problem from the listing without deleting its source file.

Define defaults for all configurable inputs in the GAMS source before registering a model. This lets each example run independently. The registry describes available options; parameter values are supplied directly to GAMS.

The registry controls `list` and `extractList`. Single-model extraction continues to select an existing `.gms` file directly using `--type` and `--select`.

### Discovering and updating runtime options

List the configurable options of a registered model with:

```bash
python3 extractProblem.py listOpt --type LCP --select bai_huang
```

The command reads the current GAMS source, prints its options and an example GAMS call, and checks them against `problems.json`. Replace `VALUE` in the printed example with the desired value. Models with no detected options display `(none)`. Listing is read-only; stale or missing metadata produces a warning with the refresh command and a nonzero exit status.

After editing a model's configurable inputs, refresh its metadata with:

```bash
python3 extractProblem.py updateProblem --type LCP --select bai_huang
```

`updateProblem` rescans the registered source and replaces that record's `options` array and its metadata fields (see [Model metadata](#model-metadata)). It preserves the source, the record's other fields, and other records; a scanning, validation, or saving failure leaves the registry unchanged. `addProblem` performs the same detection automatically for new models. Models without configurable inputs have `"options": []`.

Detection follows this repository convention, with matching names and a nonempty default:

```gams
$if not set dimension $set dimension 200
set i /1*%dimension%/;
```

Declarations and references are matched case-insensitively, and duplicate names are listed once. A `$setglobal` assignment is also supported with the same `$if not set` guard. Every declared option must have a `%name%` reference in the source. An unused declaration or a guard that sets a different name is reported as an error. Ordinary internal variables such as `%console%` are not exposed just because they are referenced.

This is a source convention, not a full GAMS parser: detection skips `*` comment lines, `$ontext`/`$offtext` blocks, `/* ... */` comments, and `$onecho`/`$onechoV` blocks, and stops at an unconditional `$exit`. It does not expand include files, evaluate conditional branches, or interpret custom comment delimiters. Keep public option defaults and references in the registered source using the pattern above. Registration and metadata checks do not compile or solve GAMS models.

### Model metadata

A model file may begin with a metadata block: lines starting with `*!`, one field per line. GAMS reads them as comments, so the model runs as before. For example:

```gams
*! title: Convex QP with N/4 linear constraints
*! source: CUTE problem CVXQP2, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: scalable
```

The block is the run of `*!` lines at the start of the file; later `*!` lines are ordinary comments. Every field is optional, and each may appear once:

| Field | Meaning |
| --- | --- |
| `title` | One line saying what the model is. |
| `source` | The collection and the original name (GAMS Model Library, MCPLIB, MPECLib, PrincetonLib, LINLib), or who contributed the model. |
| `reference` | The publication, where there is one. |
| `math-type` | The type of problem the model poses, one of the registered types other than `EMP` and `MPSGE`. Models in `EMP/` and `MPSGE/` state it, since their folder does not say (for example, `hs035` in `EMP/` poses an LCP). In other folders the folder is the math-type, and the field is given only where they differ. |
| `tags` | Words from the list below, separated by commas. A tag may be followed by a qualifier in parentheses, such as the instances it applies to: `multiple-solutions (run 4-8)`. |

Tags describe the model, never a solver's performance:

| Tag | Meaning |
| --- | --- |
| `fixed-vars` | Some variables are fixed (equal bounds) in the generated model. |
| `linear-equations` | Every variable that is not fixed is free, and F is affine: a square system of linear equations. |
| `nonlinear-equations` | Every variable that is not fixed is free, and F is nonlinear: a square system of nonlinear equations. |
| `poly.txt` | The model declares VI structure by writing `poly.txt` (see [Models with VI structure](#models-with-vi-structure)). |
| `emp-vi` | The model declares VI structure in its EMP information. |
| `multiple-solutions` | The problem has more than one solution, for the instances given in parentheses. Recorded only where a second solution was found; its absence does not show uniqueness. |
| `scale-indeterminate` | The solutions form a ray (for example, an MPSGE model with no price fixed as numeraire), for the instances given. |
| `nonconvex` | The source states that the problem is nonconvex. |
| `scalable` | The model's size is set by a `dimension` option. |

`addProblem` and `updateProblem` read the block and store its fields in the model's record, next to `options`; `tags` becomes an array:

```json
{
  "name": "cvxqp2",
  "type": "EMP",
  "file": "EMP/cvxqp2.gms",
  "options": ["dimension"],
  "title": "Convex QP with N/4 linear constraints",
  "source": "CUTE problem CVXQP2, from PrincetonLib (GAMS World)",
  "reference": "Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160",
  "math-type": "AVI",
  "tags": ["scalable"]
}
```

The block in the file is the authority. To correct a model's metadata or add something learned later, edit its block and run `updateProblem`, which replaces the record's metadata fields with those in the file (removing any the file no longer has). An unknown field or tag, a repeated field, or an empty value is reported as an error and leaves the registry unchanged. Records without metadata remain valid. The tests check that `problems.json` agrees with the blocks of all model files in the checkout, so a forgotten `updateProblem` makes them fail.

`list` filters on the metadata. `--math-type T` selects the models that pose a problem of type `T`, whichever folder they are in: an `EMP` or `MPSGE` model by its `math-type`, any other model by its `math-type` if given, else by its folder. `--tag` selects models with that tag, whatever its qualifier, and may be repeated to require several tags. The filters combine with each other and with `--type`; with no filter, `list` prints every registered model. Names are printed alone, one per line, so the output can be saved and passed to `extractList`:

```bash
python3 extractProblem.py list --math-type LCP --tag multiple-solutions > lcp-multi.txt
python3 extractProblem.py extractList --file lcp-multi.txt
```

### MCP models

Add a standalone `.gms` file directly to `MCP/`. Its filename becomes the name used with `--select`. Include the variables, equations, complementarity pairings, starting point, and solve statement.

For a model with configurable size, use `%dimension%` with a default in the source. Users can optionally supply `--dimension` when calling GAMS. For example:

```gams
$if not set dimension $set dimension 10
set i /1*%dimension%/;

positive variable x(i);
equation f(i);

f(i).. x(i) - 1 =g= 0;
model myMCP /f.x/;

solve myMCP using mcp;
```

Save this example as `MCP/myMCP.gms`, then register and extract it from the repository root:

```bash
python3 extractProblem.py addProblem --type MCP --file MCP/myMCP.gms
python3 extractProblem.py extract --type MCP --select myMCP

cd tempMCPs
gams myMCP.gms mcp=path
gams myMCP.gms mcp=path --dimension=20
cd ..
```

### Models with VI structure

Add a standalone `.gms` file directly to `VI/`, or to `AVI/` for an affine VI. For a VI already expressed as an MCP, include code that writes the polyhedral row names to `poly.txt` before the solve statement. For example, if the polyhedral equations are named `e3`, `e4`, `e5`, and `e6`:

```gams
file polystructure / 'poly.txt' /;
put polystructure;
put 'e3'/;
put 'e4'/;
put 'e5'/;
put 'e6'/;
putclose polystructure;
```

For indexed equations, write the names of the individual equation instances, as illustrated in [`AVI/bert_oc.gms`](AVI/bert_oc.gms). If EMP reformulates the model, the row names must correspond to the generated MCP. Prefer names to row numbers such as `e12`, which depend on the order the EMP solver chooses. ReSHOP names a row `cons(1,2)` as `cons_1_2`; see [`EMP/genlingnep1.gms`](EMP/genlingnep1.gms). To use `poly.txt` with PATHVICRASH on such a model, put `subsolveropt 1` in `reshop.opt` beside `pathvicrash.opt` and run `gams genlingnep1.gms mcp=pathvicrash optfile=1`. Add a dimension parameter only if the model supports varying its size.

Register and extract a newly added `VI/myVI.gms` model with:

```bash
python3 extractProblem.py addProblem --type VI --file VI/myVI.gms
python3 extractProblem.py extract --type VI --select myVI
```

## Contributing a problem

Submit new problems through a pull request. If you do not have write access, fork the repository on GitHub and clone your fork; otherwise, work in a clone of the original repository. Create a branch before adding the problem:

```bash
git switch -c add-new-problem
```

Include the `.gms` source with parameter defaults, its entry in `problems.json` (updated automatically by `addProblem`), and any required supporting inputs. Document the model's source or reference, parameters, and how to run it, and start the file with its [metadata block](#model-metadata). Place the model in the most specific folder described in [Problem types](#problem-types). For VI and AVI models, include the code that writes the matching `poly.txt`. Generated copies in `tempMCPs/`, listings, and logs should be excluded; updating the example batch list `problems.txt` is optional.

After registering and testing the model as described above, stage the source, registry, and any added documentation or supporting inputs, then commit and push the contribution. For example:

```bash
git add MCP/newProblem.gms problems.json
git commit -m "Add newProblem MCP model"
git push -u origin add-new-problem
```

On GitHub, open a pull request from this branch to the original repository's `main` branch. Describe the model and report the test commands and results. A maintainer reviews the contribution and merges it. See the [GitHub contribution guide](https://docs.github.com/en/get-started/exploring-projects-on-github/contributing-to-a-project) for the fork and pull request steps.

## Licence

The repository is distributed under the MIT License; see [`LICENSE`](LICENSE). The `solver/` directory is not covered by it, and models taken from other collections keep the terms of their source, as recorded in each model's header and in `LICENSE`.

## Outputs and reproducibility

GAMS normally writes a listing (`.lst`) alongside other generated files in the working directory. Inspect both the model status and solver status before comparing timings or iteration counts. Individual experiments may also display residuals, timing summaries, or generate additional data files.

Keep the same problem parameters and random seed to reproduce the generated data with the same implementation and software environment. For performance comparisons, record the GAMS and solver versions, experimental solver build, basis library, option files, and hardware. Some experiments generate or overwrite option files in their own directories; inspect the selected algorithm when changing solver settings.

## Extraction checks

Run the extraction unit tests with:

```bash
python3 -B -m unittest discover -s tests
```

To include integration checks with an installed, licensed GAMS executable:

```bash
python3 -B tests/test_extract_problem.py --gams-tests
```

The unit tests verify unchanged copies, copying failure handling, batch extraction, registration and metadata without GAMS, and that `problems.json` agrees with the metadata blocks of the model files in the checkout. The integration checks run copied models in temporary repositories to verify GAMS defaults, command-line overrides, and an exported LP's polyhedral row writer.
