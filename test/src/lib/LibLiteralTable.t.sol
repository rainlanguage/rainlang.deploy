// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {Test} from "forge-std-1.17.0/src/Test.sol";
import {LibLiteralTable} from "../../../src/lib/LibLiteralTable.sol";
import {RainlangInterpreter} from "../../../src/concrete/RainlangInterpreter.sol";
import {
    OPCODE_FUNCTION_POINTERS,
    opcodeFunctionPointersLiteral
} from "../../../src/generated/RainlangInterpreterPointers.sol";

contract LibLiteralTableTest is Test {
    /// A fixed example: a 34-byte table is one full chunk plus a 2-byte chunk zero-padded on the right, the
    /// allocation is the length word plus both chunks, and the length word holds 34.
    function testFunctionStringFixedExample() external pure {
        bytes memory table = hex"000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f5b20";
        string memory expected = string.concat(
            "/// @dev doc\n",
            "function f() pure returns (bytes memory table) {\n",
            "    assembly (\"memory-safe\") {\n",
            "        table := mload(0x40)\n",
            "        mstore(0x40, add(table, 96))\n",
            "        mstore(table, 34)\n",
            "        mstore(add(table, 32), 0x000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f)\n",
            "        mstore(add(table, 64), 0x5b20000000000000000000000000000000000000000000000000000000000000)\n",
            "    }\n",
            "}"
        );
        assertEq(LibLiteralTable.functionString(vm, "/// @dev doc", "f", table), expected);
    }

    /// An empty table allocates only the length word and writes no chunks.
    function testFunctionStringEmpty() external pure {
        string memory expected = string.concat(
            "/// @dev doc\n",
            "function f() pure returns (bytes memory table) {\n",
            "    assembly (\"memory-safe\") {\n",
            "        table := mload(0x40)\n",
            "        mstore(0x40, add(table, 32))\n",
            "        mstore(table, 0)\n",
            "    }\n",
            "}"
        );
        assertEq(LibLiteralTable.functionString(vm, "/// @dev doc", "f", ""), expected);
    }

    /// The generated function returns the interpreter's packed table and what it builds, and leaves the free memory
    /// pointer past the table so a later allocation cannot overwrite it.
    function testInterpreterLiteralTableIsItsTable() external {
        bytes memory table = opcodeFunctionPointersLiteral();
        uint256 tablePointer;
        uint256 freePointer;
        assembly ("memory-safe") {
            tablePointer := table
            freePointer := mload(0x40)
        }
        assertEq(freePointer, tablePointer + 32 + (table.length + 31) / 32 * 32);
        assertEq(table, OPCODE_FUNCTION_POINTERS);
        assertEq(table, new RainlangInterpreter().buildOpcodeFunctionPointers());
    }
}
