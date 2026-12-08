# PoC — FraxNet USTB arb refutation + deposit sweep

Fork-based Foundry tests from the FraxNet hunt (30 Nov 2026). These are
**negative** tests: they prove a hypothesis wrong and measure what is actually
at stake. Nothing here is a finding.

## How to read the results

These tests are written as **exploit attempts** — the assertions encode what
an attacker would need to be true. Their *failure* is the result:

- `UstbArb.t.sol` — `test_RWA_arb_small` and `test_RWA_arb_max` assert the
  11.3x payout (10,000 frxUSD -> ~$112,969 USDC). They **fail**, because
  `redeemRWA` returns ~1:1 (~$9,999 for 10,000 frxUSD). The failure *is* the
  refutation: the contracts value USTB 1:1, and the apparent 11.3x multiple
  came from misreading the price feed's decimals.
  `test_direct_custodian_redeem_blocked` passes (direct custodian redemption
  reverts for a non-allowlisted attacker). Expected: **1 pass, 2 fail**.
- `DepositSweep.t.sol` / `DepositSweep2.t.sol` (+ `DepositAddrs.sol`, 910
  addresses) — assert zero nonzero balances across all FraxNet deposit
  contracts. They **fail** because dust exists: **20 nonzero USDC, 9 nonzero
  frxUSD, 6 nonzero ETH** across 910 deposits, totalling ≈ $12. The counts
  are the measurement; there is no stranded value and no accounting error at
  scale. Expected: **fail with the counts above**.

## Run

```bash
export PATH=$HOME/.foundry/bin:$PATH
forge test -vv
```

Forks Ethereum mainnet at block 26,525,989 via `https://ethereum.publicnode.com`.
Nothing is broadcast; no mainnet state is touched.

See `../writeups/frax-fraxnet.md` for the full write-up.
