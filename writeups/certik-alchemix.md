# CertiK — Alchemix

- **Program:** CertiK Hunt (invite-only; researcher access applied for 30 Nov 2026, pending). Max payout $150,000.
- **Date:** 30 November 2026
- **Result: 0 findings**

## Scope

Alchemix V3 — AlchemistV3, the Transmuter, MYT (yield-token) vaults, and 12 adapters. This is one of the most-reviewed codebases in DeFi: the Immunefi competition alone produced 67 Critical and ~176 High reports.

## Method

Read the V3 contracts and the audit history, then worked the highest-value hypothesis first: curator/operator privilege escalation in the vaults.

## What was checked — and closed

- **CAND-01 (vault takeover via curator): CLOSED.** The hypothesis was that a curator operator could take over a vault. On-chain, the sole operator of the curator is the V3 admin Safe itself (`0xF56D66…`) — there is no privilege to escalate to, because the operator already is the admin. No separation to break, no finding.
- **Latent note:** this closes only as long as the operator stays the admin Safe. If Alchemix ever appoints a *different* curator operator, the hypothesis comes back to life and should be re-tested. Recorded here so the next review does not have to rediscover it.
- **Remaining surface:** reviewed against the audit history; nothing new surfaced.

## Lessons

- Check who the privileged addresses actually are before building an escalation theory. A "curator can do X" finding is only interesting if the curator is someone other than the admin — here, it was the admin wearing a different hat.
- A codebase with 67 Criticals already found in competition is a warning sign in both directions: it means the code was heavily attacked (so the easy bugs are gone), and it means the remaining bugs, if any, are subtle.
