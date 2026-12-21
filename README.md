# Collatz Formal (Lean 4)

A Lean 4 formalization project around the Collatz conjecture.

> **Status: work in progress.** This is an ongoing research effort.
> Nothing here is a proof of the Collatz conjecture; the full proof goal
> has not been reached, and parts are still being built.

## What is this

Machine-checked (Lean 4) components related to the Collatz problem —
definitions, arithmetic lemmas and partial results — developed step by step
with continuous verification.

## Layout

- `Collatz/` — the Lean 4 library sources.
- `.github/workflows/` — continuous integration (build and checks).
- `.ci/` — machine-generated CI receipts (status snapshots).

## Building

Requires the Lean toolchain pinned in `lean-toolchain`.

```
lake build
```

## Notes

Sources carry `sorry` placeholders where results are not yet established.
The CI pipeline reports the current count; a non-zero count simply means the
work is unfinished.
