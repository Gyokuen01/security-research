# PoC — RedStone Settle SNAP negative verification (NOT a finding)

HackenProof program "RedStone Settle Smart Contracts, API, Webapp", max $50,000.
Scope: SnapMidas proxy `0xdEEF55CD91aDb852fC6F7eb50a2411696Fd292Fe`,
SnapOpenEden proxy `0x4e8e43608e0a07BC8335f768a02571314F76a734` (Ethereum mainnet).

## What this proves

The sell path pays EXACTLY feed-minus-discount and every safeguard holds live.
There is no overpayment, no unpaid sale, and no unprivileged extraction path.
8/8 tests PASS on a local mainnet fork (block 26528000, publicnode RPC).
Nothing is broadcast; no mainnet state is touched.

| Test | What it proves |
|---|---|
| `test_liveState` | Live config/invariants: Midas open, OE paused, vault liquidity ~$20.1M, exposure == accounted == RWA balance, quote ~$1.079/mTBILL |
| `test_sellPaysExactlyQuote` | Selling 1 mTBILL pays exactly the quote (1,079,357 USDC base units); exposure/accounted/balance each move by exactly 1e18 |
| `test_sellAboveMaxExposureReverts` | Sale above `maxAmountIn` reverts `MAX_EXPOSURE` |
| `test_sellUnlistedReverts` | Sale of an unlisted token (USDC) reverts `NOT_ACCEPTED` |
| `test_sellMinOutAboveQuoteReverts` | `minOut` above the quote reverts `MIN_OUT` (seller cannot force overpayment) |
| `test_sellReceivedNonFillerReverts` | `sellReceived` reverts `NOT_FILLER` (no filler set on mainnet) |
| `test_unpauseNonOwnerReverts` | `unpause` is owner-only |
| `test_sellPausedReverts` | The paused OpenEden SNAP rejects sales with `PAUSED` |

## Run

```bash
cd poc/redstone-settle
export PATH=$HOME/.foundry/bin:$PATH
forge test -vv
```

Fork: Ethereum mainnet block 26528000 via `https://ethereum.publicnode.com`.
