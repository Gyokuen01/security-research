# Frax — remainder (frxETH V2, Fraxlend remainder, Fraxtal FXB, branded assets)

- **Program:** Frax self-hosted bug bounty — max $10,000,000. Only theft-of-funds / permanent freezing, PoC required.
- **Date:** 30 November 2026
- **Result: 0 findings**

## Scope

Everything in the Frax program that the earlier sessions had not yet covered: the OperatorRegistry, frxETH V2, the remaining Fraxlend surface, FXB on Fraxtal, and the branded assets (frxUSD and friends).

## Method

Read the remaining contracts against their audits (notably the March 2024 frxETH V2 audit and the October 2024 follow-up), verified fixes live, and checked the economic state of each subsystem.

## What was checked — and closed

- **frxETH V2 + March 2024 audit:** all fixes verified live. The V2 system is practically empty / in wind-down — minimal value at risk.
- **OperatorRegistry:** reviewed; no access-control or accounting candidate.
- **Fraxlend remainder:** the pairs and modules not covered in the core session; nothing actionable.
- **FXB 2029 + 2055 on Fraxtal: 26.2M FXB with zero LFRAX backing.** This looks alarming until you read the trust model: the ChainSecurity audit (§2.3) documents that FXB backing is funded by the admin, not enforced by the code. It is a documented trust assumption, not a code bug — and not a bounty finding.
- **Branded assets (≈84 frxUSD):** all 1:1 backed; no accounting drift.

## Lessons

- "Unbacked" and "under-collateralised" are not the same thing. When the audit explicitly documents that backing is an admin-funded trust assumption, the absence of on-chain backing enforcement is intended behaviour. The write-up that matters is the one that says so, rather than a finding that gets rejected as intended.
