// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";

/// @notice PoC for OBS-1 + CAND-01 (Hunt Frax Leftovers, 30 Nov 2026).
/// EtherRouter 0x5acAf61d339dd123e60ba450Ea38fbC49445007C, fork mainnet block 26526320.
///
/// OBS-1 (known from Remainder hunt, now PoC-proven): after timelock removeAmo(primary),
/// primaryWithdrawFromAmoAddr goes stale and requestEther panics Panic(0x32) in the
/// _sortedAmos construction (writes n+1 entries into a length-n array).
///
/// CAND-01 (NEW, found while PoC-ing OBS-1): even after the timelock "fixes" OBS-1 by
/// re-adding the AMO + resetting preferred AMOs, requestEther NEVER works again.
/// removeAmo zeroes the amosArray slot (never compacted, no function removes it) and
/// the pull loop in requestEther increments `i` ONLY inside
/// `if (_sortedAmos[i] != address(0))` — so the first address(0) entry spins the loop
/// forever (out-of-gas). The sibling loop in _getConsolidatedEthFrxEthBalanceViewCore
/// increments OUTSIDE the if, i.e. the correct pattern — this one is an inadvertent bug.
/// The router is NOT upgradeable (plain contract, EIP-1967 slots empty), so there is no
/// config-level repair: any requestEther that must pull past the zero slot bricks
/// (RQ redemptions + lending-pool ETH withdrawals needing AMO liquidity).
/// Trigger is timelock-only (removeAmo); attacker cannot trigger it.
interface IEtherRouter {
    function requestEther(address payable _recipient, uint256 _ethRequested, bool _bypassFullRqShortage) external;
    function removeAmo(address _amoAddress) external;
    function addAmo(address _amoAddress) external;
    function setPreferredDepositAndWithdrawalAMOs(address _depositToAddress, address _withdrawFromAddress) external;
    function primaryWithdrawFromAmoAddr() external view returns (address);
    function amosArray(uint256) external view returns (address);
}

contract Obs1Test is Test {
    address constant ROUTER = 0x5acAf61d339dd123e60ba450Ea38fbC49445007C;
    address constant AMO = 0xEcb9bBb97BD3C23e8f176075EDB3c68B9a1869Ae; // CurveLsdAmo
    address constant TIMELOCK = 0x8306300ffd616049FD7e4b0354a64Da835c1A81C; // frxETH timelock/operator Safe
    address constant LENDING_POOL = 0x24A1d1671a3Bd1C3cABb9B10724a4127d84e1Da0;

    IEtherRouter router = IEtherRouter(ROUTER);

    receive() external payable {}

    /// @notice Baseline: AMO empty, router ETH 0. requestEther(1 wei) reverts
    /// NotEnoughEthPulled(1) — cheap (~300k gas), no panic, no loop.
    function test_baseline_revertsNotEnoughEthPulled() public {
        vm.prank(LENDING_POOL);
        vm.expectRevert(abi.encodeWithSignature("NotEnoughEthPulled(uint256)", 1));
        router.requestEther(payable(address(this)), 1, true);
    }

    /// @notice OBS-1: timelock removes the primary AMO; primary goes stale;
    /// requestEther panics Panic(0x32) in the _sortedAmos construction.
    function test_removePrimaryAmo_bricksRequestEtherWithPanic() public {
        vm.prank(TIMELOCK);
        router.removeAmo(AMO);

        assertEq(router.primaryWithdrawFromAmoAddr(), AMO, "primary must stay stale");
        assertEq(router.amosArray(0), address(0), "amosArray slot must be zeroed");

        vm.prank(LENDING_POOL);
        vm.expectRevert(abi.encodeWithSignature("Panic(uint256)", 0x32));
        router.requestEther(payable(address(this)), 1, true);
    }

    /// @notice CAND-01: timelock "repairs" OBS-1 (re-add AMO + reset preferred AMOs),
    /// but amosArray is now [0x0, AMO] — the zero slot can never be removed.
    /// requestEther now burns ALL gas (infinite loop on the 0x0 entry) at every budget.
    function test_timelockFix_stillBricksRequestEther_infiniteLoop() public {
        vm.prank(TIMELOCK);
        router.removeAmo(AMO);
        vm.prank(TIMELOCK);
        router.addAmo(AMO);
        vm.prank(TIMELOCK);
        router.setPreferredDepositAndWithdrawalAMOs(AMO, AMO);

        // amosArray is now [0x0, AMO]: zero slot is permanent.
        assertEq(router.amosArray(0), address(0), "zero slot must persist");
        assertEq(router.amosArray(1), AMO, "AMO must be re-added at index 1");
        assertEq(router.primaryWithdrawFromAmoAddr(), AMO, "primary must be valid again");

        // An infinite loop consumes ~all gas at ANY budget; finite work would
        // complete once the budget is large enough. Try 2M and 8M: both must OOG.
        _assertRequestEtherBurnsAllGas(2_000_000);
        _assertRequestEtherBurnsAllGas(8_000_000);
    }

    /// @notice Baseline control for the gas test: before any removal, the same
    /// low-level call reverts cleanly with NotEnoughEthPulled and uses ~350k gas.
    function test_baseline_lowLevelCall_revertsCheaply() public {
        (bool ok, bytes memory ret, uint256 gasUsed) = _requestEtherLowLevel(2_000_000);
        assertFalse(ok, "must revert");
        assertEq(bytes4(ret), bytes4(keccak256("NotEnoughEthPulled(uint256)")), "must be NotEnoughEthPulled");
        assertLt(gasUsed, 1_000_000, "baseline must revert cheaply, not burn gas");
    }

    /// @notice Sanity: a non-timelock cannot remove an AMO (attacker cannot trigger OBS-1/CAND-01).
    function test_attackerCannotRemoveAmo() public {
        address attacker = address(0xBEEF);
        vm.prank(attacker);
        vm.expectRevert();
        router.removeAmo(AMO);
    }

    // ---- helpers ----

    function _requestEtherLowLevel(uint256 gasBudget) internal returns (bool ok, bytes memory ret, uint256 gasUsed) {
        bytes memory data = abi.encodeWithSignature(
            "requestEther(address,uint256,bool)",
            address(this),
            1,
            true
        );
        uint256 gasBefore = gasleft();
        vm.prank(LENDING_POOL);
        (ok, ret) = ROUTER.call{ gas: gasBudget }(data);
        gasUsed = gasBefore - gasleft();
    }

    function _assertRequestEtherBurnsAllGas(uint256 gasBudget) internal {
        (bool ok, bytes memory ret, uint256 gasUsed) = _requestEtherLowLevel(gasBudget);
        assertFalse(ok, "requestEther must not succeed");
        assertEq(ret.length, 0, "OOG has no returndata (a clean revert would)");
        // Infinite loop: consumes (nearly) the entire stipend, at any budget.
        assertGt(gasUsed, (gasBudget * 95) / 100, "must burn ~all gas: infinite loop, not finite work");
    }
}
