# AGENTS.md

This file provides guidance to coding agents (Claude Code, Codex) when working with code in this repository.

## Project Overview

This is a benchmark submission repository for the [UPLC-CAPE benchmark](https://github.com/IntersectMBO/UPLC-CAPE) using the [Pebble programming language](https://github.com/HarmonicLabs/pebble). Pebble is a TypeScript-like language that compiles to UPLC (Untyped Plutus Core) for Cardano smart contracts. The `*_naive_recursion` benchmarks are intentionally simple recursive implementations without optimizations to test raw UPLC performance; `factorial` and `fibonacci` are the open-optimization scenarios and use iterative loops.

## Development Commands

### Setup

```bash
# Enter Nix development shell (provides bun, nodejs, git)
nix develop

# Install dependencies including Pebble CLI
bun install
```

### Building

```bash
# Build all benchmarks (generates both .flat and .uplc files)
bun run build

# Build individual benchmarks
bun run compile:fib     # fibonacci_naive_recursion.pebble → .flat + .uplc
bun run compile:fact    # factorial_naive_recursion.pebble → .flat + .uplc
bun run compile:factorial  # factorial.pebble → .flat + .uplc
bun run compile:fibonacci  # fibonacci.pebble → .flat + .uplc

# Clean generated files
bun run clean
```

### Build Pipeline

Each compilation script performs two steps, both with the locked Pebble CLI:

1. **Pebble → Flat**: Compile Pebble source to UPLC Flat binary format
   ```bash
   pebble export --function-name <fn> --entry benchmarks/{scenario}/{scenario}.pebble -o benchmarks/{scenario}/{scenario}.flat
   ```
   Pebble 0.6.0 writes the program to the `-o` path, with a source map next to it (`{scenario}.flat.map`, gitignored). It also writes both files to `./out/`. Do not rely on `-o` with Pebble 0.5.0 or older: the compiler started writing `out/out.flat` without waiting for it, and the CLI copied that file to the `-o` path at once. The copy could get the previous build's program, a partly written file, or fail on a clean checkout; 0.6.0 waits for both writes. The scripts on the older branches copy `out/out.flat` themselves after `pebble export` exits.

2. **Flat → UPLC**: Convert binary to textual UPLC
   ```bash
   pebble uplc pretty --canonical -i benchmarks/{scenario}/{scenario}.flat -o benchmarks/{scenario}/{scenario}.uplc
   ```
   Do not bring back `aiken uplc decode`: Aiken 1.1.19 prints some `constr` fields without separating spaces (for example `(constr 0i_6[ ... ]i_7[ ... ])` in `fibonacci`), and the text no longer parses as the same program. Aiken 1.1.24 fixes this, but one converter for all four benchmarks keeps the text of every CAPE row in one style.

## Architecture

### Compilation Pipeline

```
.pebble source
    ↓ pebble export
.flat binary (gitignored)
    ↓ pebble uplc pretty --canonical
.uplc textual (committed)
    ↓
UPLC-CAPE execution
```

**Output formats:**
- **`.uplc` files**: Textual UPLC in S-expression syntax (primary output, committed to repo)
- **`.flat` files**: Binary UPLC Flat format (temporary build artifact, gitignored)

**Important**: UPLC-CAPE only uses textual `.uplc` files. The `.flat` files are generated only as an intermediate step because Pebble CLI outputs flat format, which `pebble uplc pretty --canonical` then converts to textual format.

### CAPE Naming Conventions

Benchmarks follow CAPE repository conventions:
- **Scenario naming**: `{algorithm}_{optimization_strategy}` (e.g., `fibonacci_naive_recursion`)
- **Directory structure**: One directory per scenario containing all related files
- **File naming**: All files in a scenario directory share the same base name

### Pebble Language Basics

- **Syntax**: TypeScript-like with type annotations
- **Types**: `int`, function return types required
- **Functions**: Standard function syntax with typed parameters
- **Benchmarks**: naive recursive implementations (no memoization or tail-call optimization) in `*_naive_recursion`; iterative loops in `factorial` and `fibonacci`

Example:
```pebble
function fib( n: int ): int {
    if( n <= 1 ) return n;
    return fib( n - 2 ) + fib( n - 1 );
}
```

## Adding New Benchmarks

Follow CAPE naming conventions when adding new scenarios:

1. **Choose scenario name**: Use pattern `{algorithm}_{strategy}` (e.g., `fibonacci_size`, `factorial_exbudget`)

2. **Create directory**: `benchmarks/{scenario_name}/`

3. **Write Pebble source**: `benchmarks/{scenario_name}/{scenario_name}.pebble`

4. **Add compilation script** to `package.json`:
   ```json
   "compile:new": "pebble export --function-name fnName --entry benchmarks/{scenario}/{scenario}.pebble -o benchmarks/{scenario}/{scenario}.flat && pebble uplc pretty --canonical -i benchmarks/{scenario}/{scenario}.flat -o benchmarks/{scenario}/{scenario}.uplc"
   ```

5. **Update `build` script**: Add `&& bun run compile:new` to build chain

6. **Update documentation**: Add scenario description to README.md

### Common Optimization Strategies

Based on other CAPE submissions:
- `naive_recursion`: Baseline recursive implementation (current)
- `size`: Code-size optimization
- `exbudget`: Execution budget optimization
- `prepacked`: Pre-computed data optimizations

## Branch Model

UPLC-CAPE pins each Pebble row to a commit of this repository and names a branch in the row's `source/README.md`. Each compiler version has a long-lived branch named `pebble-<version>`:

- `main`: the latest compiler version, currently 0.6.0.
- `pebble-0.6.0`: the branch the 0.6.0 rows name. It has the same history as `main` until `main` moves to the next version.
- `pebble-0.5.0`: frozen at 0.5.0. It contains both 0.5.0 pins, `b13c02e8` (the two `*_naive_recursion` rows) and `ac5e4f9c` (`factorial` and `fibonacci`). Its `*_naive_recursion` scripts convert flat to text with `aiken uplc decode` from Aiken 1.1.19.
- `pebble-0.4.4`: frozen at 0.4.4. It contains both 0.4.4 pins, `f8fad765` (fibonacci) and `22089ad1` (factorial).
- `pebble-0.1.2`: frozen at 0.1.2. It contains both 0.1.2 pins, `ebb35dbe` (fibonacci) and `a906d905` (factorial). It still converts flat to text with `scripts/flat-to-uplc.js`, whose output has trailing commas.

Never delete or rebase these branches: a fresh clone cannot check out an unreachable pin. Do not move an old branch to newer tooling, because its job is to rebuild the exact UPLC that UPLC-CAPE pins. A fix that applies to several versions, such as a source bug, lands on each affected branch as its own commit, and each affected CAPE row is re-pinned.

To bump the compiler, do the bump on a feature branch, fast-forward `main` to it, and create `pebble-<new version>` at the new `main` head.

## Key Dependencies

- `@harmoniclabs/pebble-cli` (v0.6.0, pinned exactly) - Pebble to UPLC compiler, and the flat-to-text converter. Its output cases on built-in `Bool`, which needs protocol version 11 (van Rossem); `aiken uplc eval` 1.1.19 cannot run it, 1.1.24 can
- Bun runtime for fast package management and script execution
- Node.js 26 (`nodejs_26`), which runs the `pebble` binary
- Nix flake for reproducible development environment

## UPLC Conversion

All four benchmarks convert flat to text with `pebble uplc pretty --canonical` (see Build Pipeline). Its output:
- Is the UPLC concrete syntax that plutus-core parses, in `(program VERSION ...)` form
- Names each variable by its binding depth: `a` for the outermost `lam`, `b` for the next one inside it, and so on, so sibling lambdas reuse names
- Encodes back to the same flat bytes (checked with `aiken uplc encode` from Aiken 1.1.24 for all four 0.6.0 programs)

To compare two builds, compare the `.flat` bytes. The text is not a reliable comparison across converters: UPLC-CAPE's `pretty-uplc` formatter keeps the variable names, so the same program printed by Aiken (`i_0`) and by Pebble (`a`) formats differently.
