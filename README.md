# Pebble CAPE Submissions

This repository hosts [Pebble](https://github.com/HarmonicLabs/pebble) submission sources for the [UPLC-CAPE benchmark](https://github.com/IntersectMBO/UPLC-CAPE).

## Repository Structure

- `benchmarks/`: Contains the source code for the benchmarks (following CAPE naming conventions).
  - `fibonacci_naive_recursion/`: Naive recursive Fibonacci implementation.
  - `factorial_naive_recursion/`: Naive recursive Factorial implementation.
  - `factorial/`: Iterative Factorial implementation (the open-optimization `factorial` scenario).
  - `fibonacci/`: Iterative Fibonacci implementation (the open-optimization `fibonacci` scenario).
- `third_party/pebble/LICENSE`: the Apache-2.0 license of HarmonicLabs/pebble, which covers `benchmarks/factorial/factorial.pebble` and `benchmarks/fibonacci/fibonacci.pebble`. Both are Michele Nuzzi's `examples/uplc-cape/src` files from HarmonicLabs/pebble, copied unchanged. They are the same at `v0.5.0` and `v0.6.0`.
- `flake.nix`: Nix flake defining the development environment.
- `package.json`: Node.js project configuration and build scripts.

## Prerequisites

- [Nix](https://nixos.org/download.html) with [flakes enabled](https://nixos.wiki/wiki/Flakes).

## Setup

1. Enter the development shell:

   ```bash
   nix develop
   ```

   This provides `bun`, `nodejs` and `git`.

2. Install project dependencies (including the Pebble CLI, pinned to 0.6.0):

   ```bash
   bun install
   ```

## Building Benchmarks

To compile the benchmark sources into both UPLC Flat (binary) and textual UPLC formats:

```bash
bun run build
```

This will generate `.uplc` files (textual UPLC format) in the respective benchmark directories:
- `benchmarks/fibonacci_naive_recursion/fibonacci_naive_recursion.uplc`
- `benchmarks/factorial_naive_recursion/factorial_naive_recursion.uplc`
- `benchmarks/factorial/factorial.uplc`
- `benchmarks/fibonacci/fibonacci.uplc`

Note: `.flat` files (binary format) and their `.flat.map` source maps are generated as intermediate build artifacts but are not committed (excluded via `.gitignore`).

Each script compiles with `pebble export -o` and converts flat to text with `pebble uplc pretty --canonical`. The build needs no other tool.

You can also compile them individually:

```bash
bun run compile:fib
bun run compile:fact
bun run compile:factorial
bun run compile:fibonacci
```

To clean generated files:

```bash
bun run clean
```

## Output Formats

- **`.uplc` files**: Human-readable textual UPLC representation in S-expression syntax (primary output for CAPE benchmarking)
- **`.flat` files**: Binary UPLC Flat format, generated as intermediate build artifact (gitignored, not committed)

## Protocol Version

Pebble 0.4.4 and later compile `if` to a `case` on the built-in `Bool` that `lessThanInteger` returns. Casing on built-in types needs protocol version 11 (van Rossem), so the UPLC runs only on an evaluator that supports it, such as the one in UPLC-CAPE. `aiken uplc eval` from Aiken 1.1.19 rejects it with `attempted to case a non-const`; Aiken 1.1.24 runs it.
