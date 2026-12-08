# Security Research — Gyokuen

Independent smart contract security research by **Rizki Zakirrullah (Gyokuen)**.

- GitHub: [Gyokuen01](https://github.com/Gyokuen01)
- Email: rizkijeki22@gmail.com
- Focus: **EVM smart contract security — Solidity, Foundry, fork-based proof-of-concept verification**

## Approach

1. **Read the code and the known audits first.** Before claiming anything new, I check the target against its published audits and known findings. Most ideas die here — and that is the point.
2. **Hunt for genuinely new bugs.** I look for logic errors, access-control gaps, accounting mistakes, and unsafe interactions that the audits missed.
3. **Verify with a fork-based PoC before claiming.** A candidate is only a finding after a Foundry test against a mainnet fork proves (or refutes) it. Hypotheses that fail the PoC are recorded as refuted, not hidden.
4. **Report honestly.** A hunt that ends with zero findings is still written up with its methodology, so the work is checkable. Nothing here is exaggerated: no paid bounties are claimed, no paid audits are claimed, and no finding is claimed that does not exist.

## Write-ups

All research below was done in November–December 2026. Statuses reflect the state of the work at the time of writing.

| Write-up | Target / program | Date | Result |
|---|---|---|---|
| [Frax — core hunt](writeups/frax-core.md) | Frax (Fraxlend, frxETH, Fraxswap) — self-hosted program, max $10,000,000 | 30 Nov 2026 | 0 findings |
| [Frax — FXB](writeups/frax-fxb.md) | Frax Bonds (FXB) | 30 Nov 2026 | 0 findings |
| [Frax — Flox](writeups/frax-flox.md) | Flox (Fraxtal) | 30 Nov 2026 | 0 findings |
| [Frax — FraxNet](writeups/frax-fraxnet.md) | FraxNet (USTB deposits) | 30 Nov 2026 | 0 findings — main arb hypothesis refuted by fork PoC |
| [Frax — remainder](writeups/frax-remainder.md) | frxETH V2, Fraxlend remainder, Fraxtal FXB, branded assets | 30 Nov 2026 | 0 findings |
| [Frax — leftovers](writeups/frax-leftovers.md) | CurveLsdAmo, GDollar, FXB holder distribution, EtherRouter | 30 Nov 2026 | 0 reward candidates — 2 observations proven on fork, but variants of a known audit finding |
| [RedStone Settle](writeups/redstone-settle.md) | RedStone Settle (HackenProof, max $50,000) | 30 Nov 2026 | 0 findings — 8/8 negative-verification PoC |
| [CertiK — Goldfish](writeups/certik-goldfish.md) | Goldfish ($250,000 max) | 30 Nov 2026 | 0 findings |
| [CertiK — Alchemix](writeups/certik-alchemix.md) | Alchemix ($150,000 max) | 30 Nov 2026 | 0 findings |
| [CertiK — Coin Depo](writeups/certik-coindepo.md) | Coin Depo ($20,000 max) | 30 Nov 2026 | 0 findings |
| [CertiK — stake.link](writeups/certik-stakelink.md) | stake.link ($250,000 max) | 30 Nov 2026 | 0 findings — main candidate refuted by 11/11 fork PoC |
| [Cantina — Morpho Midnight Adapter](writeups/cantina-morpho-midnight.md) | Morpho Midnight Adapter competition (closed 3 Dec 2026) | Nov 2026 | 2 Low findings, PoC-verified — not submitted (submission fee) |
| [Cantina — USDai Finding #1114](writeups/cantina-usdai-1114.md) | USDai (Cantina) | 28–30 Nov 2026 | Rejected — out of scope, $0; real behaviour, unpaid category |

## Proof-of-concept code

Fork-based Foundry PoCs that were verified during the hunts above:

- [`poc/frax-fraxnet/`](poc/frax-fraxnet/) — FraxNet USTB arb refutation + 910-deposit sweep (Frax hunt).
- [`poc/frax-obs1/`](poc/frax-obs1/) — EtherRouter panic / infinite-loop verification (Frax leftovers; see the write-up for the honest severity assessment).
- [`poc/redstone-settle/`](poc/redstone-settle/) — RedStone Settle SNAP negative verification, 8/8 tests pass (proves the sell path pays exactly the quote).

Nothing in `poc/` is broadcast and no mainnet state is touched. RPC endpoints used are public (e.g. `https://ethereum.publicnode.com`, `https://rpc.frax.com`).

## Responsible disclosures

- Responsible disclosure to Mekari (Nov 2026) — hardcoded API key / PII exposure, acknowledged, under review.

## What this repo is not

- It is not a list of paid audits. I have not been paid for an audit.
- It is not a list of paid bounties. No bounty payout is claimed anywhere here.
- It does not contain live, unreported vulnerabilities. Findings that were still in the disclosure process at the time of writing are omitted entirely; only their existence as a pending report is noted where applicable.
