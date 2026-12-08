# Frax — FXB (Frax Bonds)

- **Program:** Frax self-hosted bug bounty — max $10,000,000. Only theft-of-funds / permanent freezing, PoC required.
- **Date:** 30 November 2026
- **Result: 0 findings**

## Scope

FXB (Frax Bonds) — the tokenised debt system. Factory `0x7a07D606…` and the five FXB tokens in circulation at the time.

## Method

Read the FXB contracts against the Trail of Bits audit (October 2023), verified each audit fix against live state, and worked through 12 hypotheses about backing, redemption, and maturity handling.

## What was checked — and closed

- **Backing: all five FXB tokens are exactly 1:1 backed.** No under-collateralisation, no accounting drift between issued FXB and backing assets.
- **Trail of Bits October 2023 audit (2 High findings):** both fixes verified live — the vulnerable code paths no longer exist on-chain.
- **12 hypotheses closed**, covering redemption timing, maturity edge cases, factory configuration, and interaction with the Fraxlend AMOs. None produced a live, exploitable path.

## Lessons

- A system that is exactly 1:1 backed and has had its two known Highs fixed leaves very little room: the remaining questions are about admin trust (who funds the backing) rather than code bugs, and trust-model questions are not bounty findings.
