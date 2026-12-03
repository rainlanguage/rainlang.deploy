// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {Test, console2} from "forge-std-1.17.0/src/Test.sol";
import {
    OPCODE_FUNCTION_POINTERS,
    opcodeFunctionPointersLiteral
} from "../../../src/generated/RainlangInterpreterPointers.sol";

/// Measures building the pointer table from literals, which `eval4` does once per call, against copying the packed
/// constant from code data as the interpreter did before.
contract RainlangInterpreterTableGasTest is Test {
    function literalLoadGas() internal view returns (uint256 gas, bytes memory table) {
        uint256 before = gasleft();
        table = opcodeFunctionPointersLiteral();
        gas = before - gasleft();
    }

    function packedLoadGas() internal view returns (uint256 gas, bytes memory table) {
        uint256 before = gasleft();
        table = OPCODE_FUNCTION_POINTERS;
        gas = before - gasleft();
    }

    function testLiteralTableLoadGas() external view {
        (uint256 literal, bytes memory literalTable) = literalLoadGas();
        (uint256 packed, bytes memory packedTable) = packedLoadGas();
        assertEq(literalTable, packedTable);
        console2.log("literal load", literal);
        console2.log("packed load", packed);
    }
}
