# CertiK — stake.link

- **Program:** CertiK Hunt (invite-only; researcher access applied for 30 Nov 2026, pending). Max payout $250,000.
- **Date:** 30 November 2026
- **Result: 0 findings — the main candidate was refuted by an 11/11 fork PoC**

## Scope

stake.link — live contracts:

| Contract | Address |
|---|---|
| StakingPool | `0xb8b295df2cd735b15BE5Eb419517Aa626fc43cD5` |
| PriorityPool | `0xDdC796a66E8b83d0BcCD97dF33A6CcFBA8fd60eA` |
| OperatorVCS | `0x4852e48215a4785ee99b640caced5378cc39d2a4` |
| CommunityVCS | `0xac12290b097f6893322f5430627e472131fbc1b5` |
| FFC (proxy) | `0xd2e7381d8d3FcC97C1b4d88761bDBc8Dd26a0200` |
| LINK token | `0x514910771AF9Ca656af840dff83E8264EcF986CA` |

## Method

The main candidate was a deposit-limit underflow: the theory was that raising the Chainlink deposit limit could let an operator overfill the vault. Rather than submit the theory, I built a fork PoC that executes the exact sequence — limit increase, deposits, withdrawals, and the heal path — and ran it 11 times.

## What was checked — and closed

- **CAND-01 (operator overfill via deposit-limit increase): REFUTED — 11/11 fork tests pass.** The overfill cannot happen: the accounting fails closed, and the permissionless heal path works as designed. The hypothesis was wrong, and the PoC is what proved it.
- **One further observation** was drafted as a report (Low severity). Its details are not published here: the draft is pending platform access, and the finding is not yet disclosed to the vendor. Status: draft report (Low), pending platform access.

## Lessons

- This is the second hunt in this repo where the PoC killed the finding instead of confirming it (see also [FraxNet](frax-fraxnet.md)). That is the system working as intended: a refuted candidate is a good outcome, because an untested claim submitted as a finding is how researchers lose credibility with triagers.
- Fail-closed accounting plus a permissionless heal path is a strong design pattern. When both are present and both work on a fork, the "what if the limit moves" class of attack is dead.
