# RedStone Settle

- **Program:** HackenProof — "RedStone Settle Smart Contracts, API, Webapp", max $50,000, no submission fee. Launched 27 November 2026; 0 submissions at the time of research (2 by 2 December).
- **Date:** 30 November 2026
- **Result: 0 findings — 8/8 negative-verification PoC**

## Scope

- **SnapMidas proxy** `0xdEEF55CD91aDb852fC6F7eb50a2411696Fd292Fe` (Ethereum mainnet) — a vault holding ~$20.1M of tokenised T-Bills (mTBILL).
- **SnapOpenEden proxy** `0x4e8e43608e0a07BC8335f768a02571314F76a734` — paused and empty ($0).
- Web/API surface was **not** hunted (smart contracts only).

Note: the "150 points" requirement and $10 fee that appear in some write-ups about RedStone belong to a different program (RedStone Smart Contracts, max $250,000, 219 submissions). They do not apply here.

## Method

Read the full scope (825 lines), verified the deployed bytecode is functionally identical to the public repo at commit `f06cfcc`, checked every finding in the Nethermind audit (NM-1163 — 0 Critical, 0 High) against live state, then built a fork PoC that exercises the sell path directly rather than arguing from the code.

## What was checked — and closed

- **Nethermind NM-1163 audit:** all findings' fixes verified live.
- **18 hypotheses closed**, covering price-feed manipulation, discount arithmetic, filler accounting, pause/unpause authority, exposure caps, and token-listing checks.
- **Fork PoC, 8/8 tests pass** (mainnet fork, block 26,528,000 — `poc/redstone-settle/test/SnapVerify.t.sol`):
  - live state is consistent (Midas open, OpenEden paused, vault liquidity ~$20.1M, exposure == accounted == RWA balance, quote ~$1.079/mTBILL);
  - selling 1 mTBILL pays **exactly** the quote (1,079,357 USDC base units), with exposure, accounted balance, and token balance each moving by exactly 1e18 — no overpayment, no underpayment;
  - a sale above `maxAmountIn` reverts (`MAX_EXPOSURE`);
  - selling an unlisted token reverts (`NOT_ACCEPTED`);
  - a `minOut` above the quote reverts (`MIN_OUT`) — the seller cannot force overpayment;
  - `sellReceived` reverts without a filler (`NOT_FILLER`);
  - `unpause` is owner-only;
  - the paused OpenEden SNAP rejects sales (`PAUSED`).

## PoC

- `poc/redstone-settle/` — `SnapVerify.t.sol`, run with `forge test -vv` (forks mainnet via `https://ethereum.publicnode.com`). This is a negative verification: it proves the sell path behaves exactly as designed. It is not a finding.

## Lessons

- A fresh, quiet program is not the same as a vulnerable one. RedStone Settle was 3 days old with 0 submissions when I hunted it — the best possible setup for a new finding — and the code still held. The audit was good, the deployment matched the repo, and the money math was exact.
- Negative PoCs are worth writing. "I tested the exact thing an attacker would test, and it pays exactly the quote" is a stronger statement than "I read the code and didn't see anything."
