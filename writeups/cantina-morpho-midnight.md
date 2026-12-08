# Cantina — Morpho Midnight Adapter (competition)

- **Program:** Cantina audit competition — Morpho Midnight Adapter. Prize pool $400,000 if a High was valid, $150,000 if the highest valid finding was Medium, $40,000 if only Low/Info. First submission fee $30 USDC (not paid). **Competition closed 3 December 2026.**
- **Date:** November 2026
- **Result: 2 Low findings, PoC-verified — not submitted**

## Scope

The Midnight Adapter — Morpho vaults' forced-sell (liquidation) adapter, including `Midnight.sol` and the `setIsWhitelistedWithSig` signature-based whitelist flow.

## Findings (PoC-verified, high-level summary)

### [LOW] Curator can drop `minForceSellPrice` to 0 instantly — forced sale dumps ~1%

The curator can lower the minimum forced-sell price to zero in a single transaction, with no timelock, and the next forced sale then executes at whatever the market takes — around a 1% dump on the position in the PoC (order book ~100e18, proceeds ~1.06e18). The audit drafts (12 Oct) described this parameter as timelocked; the timelock was removed in commit `60fbbd79` (21 Nov), while the NatSpec at L55 still claims it is timelocked.

Caveat, stated plainly: the timelock removal looks deliberate, so a judge may rule this intended behaviour rather than a bug. It is recorded as a Low with that caveat, not oversold as a Medium.

### [LOW] Stale `setIsWhitelistedWithSig` overrides a newer direct whitelist/revoke

A signed whitelist message that was created earlier can be submitted after a newer direct whitelist/revoke, and it overwrites the newer state. The signature path has no freshness check against direct admin actions, so an old signature silently undoes a newer admin decision. PoC-verified (2 tests). Duplicate risk was assessed as moderate against TrustSec finding TRST-R-5 — different contract, different nonce handling, different impact.

## Hypotheses refuted by PoC

- **C1 (stale-offer hidden debt): dead.** Killed by the `SellerIsLiquidatable` check (`Midnight.sol:469`) — the state the hypothesis needed cannot exist.
- **Hunter B flagship (reentrancy gate): dead.** Killed by `STATICCALL` — the call the hypothesis relied on cannot mutate state.

## Why it was not submitted

The $30 first-submission fee was not paid, and the competition closed on 3 December 2026. With 0 Medium/High findings, the expected payout from two Lows did not justify the fee. The work is published here as research instead.

## Lessons

- Read the NatSpec, then read the git history. The most interesting Low in this competition was not in the code — it was in the gap between what the NatSpec claimed (timelocked) and what the commit history did (removed the timelock).
- A competition with a submission fee changes the math for Low findings. That is a legitimate reason not to submit, and it is better to say so than to pretend the findings were never made.
