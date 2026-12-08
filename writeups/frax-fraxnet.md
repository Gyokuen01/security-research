# Frax — FraxNet (USTB deposits)

- **Program:** Frax self-hosted bug bounty — max $10,000,000. Only theft-of-funds / permanent freezing, PoC required.
- **Date:** 30 November 2026
- **Result: 0 findings — the main hypothesis was refuted by a fork PoC**

## Scope

FraxNet — the deposit contracts that hold USTB (Ondo's tokenised US Treasury product) on behalf of Frax, on Fraxtal.

## Method

The headline hypothesis was an arbitrage: that the FraxNet deposit contracts valued USTB at a multiple of its real price, so a depositor could mint far more than the deposit was worth. Rather than argue it from the code, I tested it on a Fraxtal fork at block 26,525,989.

## What was checked — and closed

- **USTB arbitrage hypothesis (11.3x, ~$3.465M): REFUTED by fork PoC.** The contracts value USTB 1:1. The apparent multiple came from misreading the price feed's decimals. `poc/frax-fraxnet/test/UstbArb.t.sol` reproduces the refutation.
- **910 deposit contracts swept** (`poc/frax-fraxnet/test/DepositSweep2.t.sol`, address list in `test/DepositAddrs.sol`): total dust across all of them ≈ $12. No stranded value, no accounting error at scale.
- **Zellic audit (20 findings):** all checked against live state; no missed fix, no regression.

## PoC

- `poc/frax-fraxnet/` — `UstbArb.t.sol` (arb refutation), `DepositSweep.t.sol` / `DepositSweep2.t.sol` + `DepositAddrs.sol` (910-deposit sweep). Run with `forge test` (forks Fraxtal via `https://rpc.frax.com`).

## Lessons

- The most valuable PoC in this repo is a negative one. A $3.4M "finding" that dies on a fork is worth more than a $3.4M claim that was never tested — it is the difference between research and guessing.
- Decimal handling in price feeds is the single most common source of phantom findings in this kind of work. Check the feed's decimals before the arithmetic, not after.
