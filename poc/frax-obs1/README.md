# PoC — EtherRouter OBS-1 / CAND-01 verification

Fork-based Foundry tests from the Frax leftovers hunt (30 Nov 2026).
5/5 tests pass on a mainnet fork at block 26,526,320.

## What this proves

- **OBS-1:** a specific call path in the EtherRouter panics with `0x32`
  (array out-of-bounds).
- **CAND-01:** a related path loops forever and runs out of gas.

## Why this is NOT a reward candidate

Both behaviours are real and reproducible, but they are **not** submitted as
findings, for three reasons (see `../writeups/frax-leftovers.md`):

1. They are variants of a known audit finding (Frax Security Cartel 3.2.3)
   whose deployed fix is defective — the class is already known.
2. The trigger is timelock-only; an outside attacker cannot stage it.
3. Live value at risk is ≈ $0.

The PoC is included because the verification work is real and checkable, not
because the observations are worth a payout.

## Run

```bash
export PATH=$HOME/.foundry/bin:$PATH
forge test --fork-url https://eth.drpc.org --fork-block-number 26526320 -vv
```

Forks Ethereum mainnet at block 26,526,320. The tests have no in-code fork
setup — the `--fork-url` / `--fork-block-number` flags are required.
`https://ethereum.publicnode.com` no longer serves this block (pruned;
earliest available 26,577,769 as of 9 Dec 2026), so use `https://eth.drpc.org`
(or `https://1rpc.io/eth`). A first cold-cache run can be flaky on a public
RPC; a re-run passes 5/5. Nothing is broadcast; no mainnet state is touched.
