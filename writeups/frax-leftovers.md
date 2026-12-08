# Frax — leftovers (EtherRouter, CurveLsdAmo, GDollar, FXB holders)

- **Program:** Frax self-hosted bug bounty — max $10,000,000. Only theft-of-funds / permanent freezing, PoC required.
- **Date:** 30 November 2026
- **Result: 0 reward candidates**

## Scope

The remaining corners of the Frax codebase: the EtherRouter, CurveLsdAmo (2,691 lines, fully read), GDollar (641 lines), the alleged "siloed custodian", the Fraxtal branded-asset deployer, and the full holder distribution of Fraxtal FXB (522,000 Transfer logs).

## What was checked — and closed

- **CurveLsdAmo:** fully read (2,691 lines). No candidate.
- **GDollar:** fully read (641 lines). No candidate.
- **"Siloed custodian":** does not exist on the live deployment. Closed.
- **Fraxtal branded-asset deployer:** reviewed; no candidate.
- **FXB holder distribution:** 522,000 Transfer logs fetched and aggregated; no concentration or accounting anomaly worth pursuing.

## Two observations proven on fork — and why they are NOT reward candidates

Two behaviours in the EtherRouter were proven on a mainnet fork at block 26,526,320 (`poc/frax-obs1/test/Obs1.t.sol`, 5/5 tests pass):

- **OBS-1:** a specific call path panics with `0x32` (array out-of-bounds).
- **CAND-01:** a related path loops forever and runs out of gas.

Both are real, reproducible defects. They are nevertheless **not** bounty candidates, for three reasons, and I did not submit them as such:

1. **They are variants of a known audit finding** — Frax Security Cartel finding 3.2.3 already covers this class of defect; the deployed fix for it is defective, but the class itself is known.
2. **The trigger is timelock-only.** Only the timelock can stage the state that makes these paths reachable; an outside attacker cannot.
3. **Live value at risk is ≈ $0.** There is nothing meaningful for the defect to freeze or steal.

The honest assessment: at most an informational note to the Frax team that the 3.2.3 fix is defective — not a reward claim. The PoC is included in this repo because the verification work is real and checkable, not because the observations are worth a payout.

## PoC

- `poc/frax-obs1/` — `Obs1.t.sol` (5/5 tests pass on a mainnet fork). The holder-distribution fetch script used during the sweep is not included (it depends on local tooling); the sweep's conclusion is recorded above.

## Lessons

- Proving a bug is only half the job. The other half is asking whether it is new, whether anyone can trigger it, and whether anything is at stake. A proven bug that fails all three questions is a note, not a finding — and writing it up that way is what keeps a researcher credible.
