// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";

interface IMulticall3 {
    struct Call { address target; bytes callData; }
    struct Result { bool success; bytes returnData; }
    function aggregate(Call[] calldata calls) external returns (uint256 blockNumber, bytes[] memory returnData);
}

contract DepositSweep is Test {
    address constant MULTICALL3 = 0xcA11bde05977b3631167028862bE2a173976CA11;
    address constant USDC = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;
    address constant FRXUSD = 0xCAcd6fd266aF91b8AeD52aCCc382b4e165586E29;

    function test_sweep_all_deposits() public {
        vm.createSelectFork("https://ethereum.publicnode.com", 26_525_989);
        string memory raw = vm.readFile("fraxnet-src/deposit-addrs.json");
        // deposit-addrs.json is [[addr, eid, block], ...] -- parse manually via abi decode is awkward;
        // instead use parseJson with a path per index is too slow. Use string parsing: count entries by '"0x' occurrences.
        // Simpler: we re-derive the list from the logs file? No -- use vm.parseJson on the whole array as address[] won't work (tuples).
        // Fallback: iterate indices and parseJsonAddress on "$[i][0]".
        uint256 total = 910;
        uint256 nonzeroUSDC;
        uint256 nonzeroFRX;
        uint256 nonzeroETH;
        uint256 batch = 100;
        for (uint256 start; start < total; start += batch) {
            uint256 end = start + batch > total ? total : start + batch;
            uint256 n = end - start;
            IMulticall3.Call[] memory calls = new IMulticall3.Call[](n * 2);
            address[] memory addrs = new address[](n);
            for (uint256 i; i < n; i++) {
                address a = vm.parseJsonAddress(raw, string.concat("$[", vm.toString(start + i), "][0]"));
                addrs[i] = a;
                calls[i * 2] = IMulticall3.Call(USDC, abi.encodeWithSignature("balanceOf(address)", a));
                calls[i * 2 + 1] = IMulticall3.Call(FRXUSD, abi.encodeWithSignature("balanceOf(address)", a));
            }
            (, bytes[] memory rets) = IMulticall3(MULTICALL3).aggregate(calls);
            for (uint256 i; i < n; i++) {
                uint256 u = abi.decode(rets[i * 2], (uint256));
                uint256 f = abi.decode(rets[i * 2 + 1], (uint256));
                uint256 e = addrs[i].balance;
                if (u > 0) { nonzeroUSDC++; emit log_named_address("NONZERO USDC deposit", addrs[i]); emit log_named_uint("  usdc", u); }
                if (f > 0) { nonzeroFRX++; emit log_named_address("NONZERO frxUSD deposit", addrs[i]); emit log_named_uint("  frxUSD", f); }
                if (e > 0) { nonzeroETH++; emit log_named_address("NONZERO ETH deposit", addrs[i]); emit log_named_uint("  eth wei", e); }
            }
        }
        emit log_named_uint("total deposits scanned", total);
        emit log_named_uint("nonzero USDC", nonzeroUSDC);
        emit log_named_uint("nonzero frxUSD", nonzeroFRX);
        emit log_named_uint("nonzero ETH", nonzeroETH);
        assertEq(nonzeroUSDC, 0);
        assertEq(nonzeroFRX, 0);
        assertEq(nonzeroETH, 0);
    }
}
