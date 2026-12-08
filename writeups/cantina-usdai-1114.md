# Cantina — USDai Finding #1114

- **Program:** Cantina — USDai (competition/bounty).
- **Finding:** [#1114 — "Pre-existing delegations to a later-blacklisted delegatee remain effective — blacklisted address retains voting power"](https://cantina.xyz/code/32e64f2e-5f01-4a0b-bbe3-76f32c17b99f/findings/1114)
- **Severity assessed:** Low
- **Submitted:** 28 November 2026 (resubmission, no fee)
- **Status: REJECTED 30 November 2026 — $0, final**

## What this is

A real finding, rejected on scope — not on validity. It is not a failed hunt
and not a false positive. The program's rules did not pay for this category,
so the payout is $0 regardless of the bug being genuine.

## Triager comment (verbatim)

> "The bounty page lists 'Any blacklisting inconsistency' as out of scope."

The rejection is about the program's scope rules. The triager did not dispute
that the behaviour exists.

## Mechanism (high level)

USDai's governance token supports vote delegation, and the protocol has an
admin blacklist for addresses that should be cut off from governance. The
audit's known issue USDAI-1 covered blacklisting, and the fix addressed it —
but only in one direction:

- **What the fix did:** it stopped *new* delegations involving a blacklisted
  address.
- **What the fix missed:** it did nothing about delegations that *already
  existed* before the address was blacklisted.

So an address that received delegations first and was blacklisted afterwards
keeps the voting power from those pre-existing delegations. The blacklist is
not retroactive: it blocks the front door and leaves the votes that are
already inside untouched. A blacklisted delegatee therefore retains governance
influence that the blacklist was supposed to remove.

No exploit steps and no proof-of-concept against the live contracts are
published here — the mechanism above is enough to understand the issue, and
the program already ruled on it.

## Why $0

The bounty page explicitly lists "Any blacklisting inconsistency" as out of
scope. This finding is, by definition, a blacklisting inconsistency. It was
rejected the moment it was categorised, whatever its technical merit. The
payout is $0, and the decision is final — the USDai path through Cantina is
closed.

## Lessons

- **Read the scope exclusions before submitting, not after.** A genuine bug
  in an explicitly out-of-scope category pays $0. Validity and payability are
  two different questions, and only the second one decides the reward.
- **Forward-only fixes are a recurring incomplete-fix pattern.** When a fix
  blocks a bad state from being created but does not clean up the bad state
  that already exists, the vulnerability survives in the pre-existing data.
  Checking whether enforcement is retroactive — not just whether the front
  door is locked — is worth doing in every audit.
