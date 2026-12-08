// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {IERC20} from "forge-std/interfaces/IERC20.sol";

/// @notice Negative-verification suite for RedStone Settle SNAP (HackenProof).
///         Fork of Ethereum mainnet at block 26528000 (local only, nothing broadcast).
///         Purpose: prove the sell path pays EXACTLY feed-minus-discount, that every
///         safeguard (maxExposure, minOut, pause, filler gate, owner-only unpause,
///         NOT_ACCEPTED) holds live, and that no unprivileged caller can extract
///         funds except through a fair sale. A PASS here supports a 0-candidate
///         verdict; it is NOT a finding.
interface ISnap {
    struct Asset {
        address priceFeed;
        uint16 discountBps;
        uint32 maxAge;
        uint256 maxExposure;
        uint256 exposure;
        uint256 maxPrice;
    }
    function sell(address rwa, uint256 amountIn, uint256 minOut) external returns (uint256);
    function sellReceived(address rwa, uint256 amountIn, uint256 minOut) external returns (uint256);
    function quote(address rwa, uint256 amountIn) external view returns (uint256);
    function maxAmountIn(address rwa) external view returns (uint256);
    function paused() external view returns (bool);
    function unpause() external;
    function vault() external view returns (address);
    function stable() external view returns (address);
    function owner() external view returns (address);
    function assets(address rwa) external view returns (Asset memory);
    function accounted(address rwa) external view returns (uint256);
    function vaultLiquidity() external view returns (uint256);
}

contract SnapVerifyTest is Test {
    address constant MIDAS = 0xdEEF55CD91aDb852fC6F7eb50a2411696Fd292Fe;
    address constant OE = 0x4e8e43608e0a07BC8335f768a02571314F76a734;
    address constant MTBILL = 0xDD629E5241CbC5919847783e6C96B2De4754e438;
    address constant TBILL = 0xdd50C053C096CB04A3e3362E2b622529EC5f2e8a;
    address constant USDC = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;

    ISnap midas = ISnap(MIDAS);
    ISnap oe = ISnap(OE);
    IERC20 usdc = IERC20(USDC);
    IERC20 mtbill = IERC20(MTBILL);

    function setUp() public {
        vm.createSelectFork("eth", 26528000);
    }

    /// @notice Sanity: live state matches the off-chain reads.
    function test_liveState() public view {
        assertEq(midas.paused(), false, "midas open");
        assertEq(oe.paused(), true, "openeden paused");
        assertEq(midas.stable(), USDC, "stable is USDC");
        uint256 liq = midas.vaultLiquidity();
        assertGt(liq, 20000000000, "vault liquidity > $20M");
        assertLt(liq, 20200000000, "vault liquidity < $20.2M");
        ISnap.Asset memory a = midas.assets(MTBILL);
        assertEq(a.discountBps, 1, "discount 1 bps");
        assertEq(a.maxAge, 864000, "maxAge 10d");
        assertEq(a.maxExposure, 18500000000000000000000, "maxExposure 18500 mTBILL");
        // Invariants at the pinned block (exact values drift as sales/redeems happen):
        // exposure == accounted == RWA balance, exposure > 0 (live sales exist).
        assertGt(a.exposure, 0, "exposure positive");
        assertEq(midas.accounted(MTBILL), a.exposure, "accounted == exposure");
        assertEq(mtbill.balanceOf(MIDAS), a.exposure, "balance == accounted");
        assertEq(usdc.balanceOf(MIDAS), 0, "no loose USDC");
        uint256 q = midas.quote(MTBILL, 1e18);
        assertGt(q, 1070000, "quote ~$1.07+");
        assertLt(q, 1090000, "quote ~$1.09-");
        console.log("live state verified: midas open, ~$20.1M vault shares, exposure==accounted==balance");
    }

    /// @notice CORE CHECK: a sale pays EXACTLY the quoted feed-minus-discount amount,
    ///         no more, and accounting moves by exactly the sold amount.
    function test_sellPaysExactlyQuote() public {
        address seller = makeAddr("seller");
        deal(MTBILL, seller, 1e18);
        uint256 expected = midas.quote(MTBILL, 1e18);
        assertGt(expected, 0, "quote positive");

        uint256 expBefore = midas.assets(MTBILL).exposure;
        uint256 accBefore = midas.accounted(MTBILL);

        vm.startPrank(seller);
        mtbill.approve(MIDAS, 1e18);
        uint256 paid = midas.sell(MTBILL, 1e18, 0);
        vm.stopPrank();

        assertEq(paid, expected, "paid == quote exactly, no overpayment");
        assertEq(usdc.balanceOf(seller), expected, "seller received exactly the quote");
        assertEq(midas.assets(MTBILL).exposure, expBefore + 1e18, "exposure +1 mTBILL");
        assertEq(midas.accounted(MTBILL), accBefore + 1e18, "accounted +1 mTBILL");
        assertEq(mtbill.balanceOf(MIDAS), accBefore + 1e18, "balance == accounted after sale");
        console.log("SELL VERIFIED: 1 mTBILL ->", paid, "USDC base units, exact quote, exact accounting");
    }

    /// @notice A sale above the exposure cap reverts.
    function test_sellAboveMaxExposureReverts() public {
        address seller = makeAddr("seller2");
        uint256 over = midas.maxAmountIn(MTBILL) + 1;
        deal(MTBILL, seller, over);
        vm.startPrank(seller);
        mtbill.approve(MIDAS, over);
        vm.expectRevert(bytes("MAX_EXPOSURE"));
        midas.sell(MTBILL, over, 0);
        vm.stopPrank();
    }

    /// @notice A sale of an unlisted token reverts.
    function test_sellUnlistedReverts() public {
        address seller = makeAddr("seller3");
        deal(USDC, seller, 100e6);
        vm.startPrank(seller);
        usdc.approve(MIDAS, 100e6);
        vm.expectRevert(bytes("NOT_ACCEPTED"));
        midas.sell(USDC, 100e6, 0);
        vm.stopPrank();
    }

    /// @notice A sale with minOut above the quote reverts (seller cannot force overpayment).
    function test_sellMinOutAboveQuoteReverts() public {
        address seller = makeAddr("seller4");
        deal(MTBILL, seller, 1e18);
        uint256 q = midas.quote(MTBILL, 1e18);
        vm.startPrank(seller);
        mtbill.approve(MIDAS, 1e18);
        vm.expectRevert(bytes("MIN_OUT"));
        midas.sell(MTBILL, 1e18, q + 1);
        vm.stopPrank();
    }

    /// @notice sellReceived is gated to fillers; no filler is set on mainnet.
    function test_sellReceivedNonFillerReverts() public {
        address anyone = makeAddr("anyone");
        vm.prank(anyone);
        vm.expectRevert(bytes("NOT_FILLER"));
        midas.sellReceived(MTBILL, 1e18, 0);
    }

    /// @notice Unpause is owner-only.
    function test_unpauseNonOwnerReverts() public {
        address anyone = makeAddr("anyone2");
        vm.prank(anyone);
        vm.expectRevert();
        oe.unpause();
    }

    /// @notice The paused OpenEden SNAP rejects sales.
    function test_sellPausedReverts() public {
        address seller = makeAddr("seller5");
        deal(TBILL, seller, 1e6);
        vm.startPrank(seller);
        IERC20(TBILL).approve(OE, 1e6);
        vm.expectRevert(bytes("PAUSED"));
        oe.sell(TBILL, 1e6, 0);
        vm.stopPrank();
    }
}
