# Frax — core hunt

- **Program:** Frax self-hosted bug bounty — max $10,000,000 (lower than 10% of exploit value). In scope only theft-of-funds and permanent freezing of funds, with a PoC required (Foundry/Hardhat against a mainnet fork). Submission via secret GitHub Gist. No fee.
- **Date:** 30 November 2026
- **Result: 0 findings**

## Scope

- **Fraxlend** (v3.0.0 vs v3.1.0 diffed) — 71 pairs swept.
- **frxETH** — minter, vault, redemption queue.
- **Fraxswap** — TWAMM.

## Method

Read the verified contracts, diffed Fraxlend v3.0.0 against v3.1.0, and checked every candidate against the known audits (Trail of Bits, Code4rena, Sherlock, Zellic, Frax Security Cartel) before spending PoC time on it.

## What was checked — and closed

- **frxETH: 2 real issues found — both already known.** They are duplicates of Code4rena findings (H-01 from the 2022-09 contest and NAZ-H1). Not new, not submittable.
- **Fraxlend v3.0.0 → v3.1.0:** the diff was reviewed; no new bug introduced or exposed by the changes.
- **Fraxswap TWAMM:** reviewed; closed, no candidate.
- **Trail of Bits FBSRO-5 (Frax Bonds / Fraxlend):** checked against live state — moot on the live deployment.
- **71 Fraxlend pairs:** swept for accounting and liquidation anomalies; nothing actionable.

## Lessons

- The highest-value step in this hunt was not the code reading — it was the duplicate check. The two genuine frxETH issues were both already-public findings; submitting them would have been a waste of a submission and of the triager's time.
- Frax's codebase at this point in its lifecycle is heavily audited and mostly in wind-down for several subsystems, so the remaining surface is small and the expected value of a fresh hunt is low. That is a finding about the program, not about the code.

## PoC

No PoC was produced for this session: nothing survived the known-findings check far enough to need one. (Fork PoCs for the Frax program exist in this repo under `poc/frax-fraxnet/` and `poc/frax-obs1/` — from the FraxNet and leftovers sessions.)
