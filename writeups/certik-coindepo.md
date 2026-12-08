# CertiK — Coin Depo

- **Program:** CertiK Hunt (invite-only; researcher access applied for 30 Nov 2026, pending). Max payout $20,000.
- **Date:** 30 November 2026
- **Result: 0 findings**

## Scope

Coin Depo — a CeFi product whose on-chain surface is a token plus three vesting contracts:

| Contract | Address |
|---|---|
| CoinDepoToken | `0xb40725714Fe8C547C5b0C1472CBa3554eFa81718` |
| CoindepoPoolsVesting | `0x958d515c2e74c5be85093d7ecd6dea4644932ef7` |
| CoindepoSaleDistribution | `0xa59baabfa67482ed463f6291582a714c258700ec` |
| CoindepoReserves | `0x008bDaAaA89eeE663Bca7147A3a0B0B4b5Bd0762` |

## Method

Verified that the deployed bytecode matches the public repository byte-for-byte, then reviewed the token and vesting logic for accounting and access-control issues.

## What was checked — and closed

- **Deployed code is byte-for-byte identical to the public repo.** No hidden logic, no proxy trick — what you read is what is live.
- **CAND-01 / CAND-02: informational only.** Two observations were recorded (a LayerZero endpoint delegate held by the deployer EOA, and a stale `ADMIN_ROLE` entry in PoolsVesting). Neither is exploitable and neither affects user funds — they are notes, not findings.
- No accounting error, no access-control gap, and no vesting-schedule manipulation was found.

## Lessons

- CeFi projects with a thin on-chain surface are mostly trust, not code. When the on-chain part is a straightforward token + vesting schedule and it matches the repo exactly, the honest result is "nothing here" — and the work is still worth recording, because the next reviewer should not have to redo the byte-for-byte check.
