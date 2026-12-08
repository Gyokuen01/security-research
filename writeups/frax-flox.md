# Frax — Flox (Fraxtal)

- **Program:** Frax self-hosted bug bounty — max $10,000,000. Only theft-of-funds / permanent freezing, PoC required.
- **Date:** 30 November 2026
- **Result: 0 findings**

## Scope

Flox on Fraxtal (chain ID 252) — the Fraxtal-native system: its contracts, token flows, and cross-chain touchpoints with mainnet Frax.

## Method

Mapped the full Flox system on Fraxtal, read the deployed contracts, and worked through 10 hypotheses about bridging, minting, and accounting between Fraxtal and mainnet.

## What was checked — and closed

- **Total value in the system: ≈ 1.62 FRAX.** The entire economic surface under review was worth under two FRAX at the time — there was effectively nothing to steal or freeze, which bounds any finding's impact to ~$0 regardless of the bug.
- **10 hypotheses closed**, including bridge accounting, mint authority, and cross-chain message handling. None produced a live exploitable path.

## Lessons

- Always size the prize before hunting the bug. A critical-severity bug in a system holding ~$1.60 is still a ~$0 finding. Value-at-risk is part of the scope, not an afterthought.
