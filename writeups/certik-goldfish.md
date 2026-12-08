# CertiK — Goldfish

- **Program:** CertiK Hunt (invite-only; researcher access applied for 30 Nov 2026, pending). Max payout $250,000.
- **Date:** 30 November 2026
- **Result: 0 findings**

## Scope

Goldfish protocol — contracts:

| Contract | Address |
|---|---|
| GGBR token | `0x7e2ac793f3E692f388e66c7DC28F739d13B0B71A` |
| Factory | `0xeEd4c1aB31BBb95f53C66DCF40c58880F6F070A6` |
| Redemption | `0x7856001E687694212697d67e810b0E05E0d4A046` |
| KYCRegistry | `0x3E807E417D59A32F0ee97325A7676b4E8d9EF48e` |

## Method

Read both published audits end to end — CertiK (April 2026, 16 findings) and Cyfrin (October 2025, 6 findings) — then verified every fix against live on-chain state, and checked the admin/governance configuration directly.

## What was checked — and closed

- **All 22 audit findings' fixes verified live.** Nothing regressed, nothing left unfixed.
- **Governance verified on-chain:** 48-hour timelock + 2-of-3 multisig. Admin actions are time-delayed and multi-signed, which closes the fast-privilege-escalation paths outright.
- **7 low-confidence observations** were noted during review; every one of them is gated behind admin action with no user-facing impact, so none of them is a finding.

## Lessons

- Two independent audits plus a timelock + multisig is a hard combination to beat from the outside. The remaining risk in a system like this is governance behaviour, not code — and governance behaviour is not a smart-contract finding.
