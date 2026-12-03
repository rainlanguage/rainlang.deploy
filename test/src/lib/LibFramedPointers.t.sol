// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {Test} from "forge-std-1.17.0/src/Test.sol";
import {LibFramedPointers} from "../../../src/lib/LibFramedPointers.sol";
import {RainlangInterpreter} from "../../../src/concrete/RainlangInterpreter.sol";
import {
    OPCODE_FUNCTION_POINTERS,
    OPCODE_FUNCTION_POINTERS_FRAMED,
    OPCODE_FUNCTION_POINTERS_LENGTH
} from "../../../src/generated/RainlangInterpreterPointers.sol";

contract LibFramedPointersTest is Test {
    function externalUnframe(bytes memory framed, uint256 length) external pure returns (bytes memory) {
        return LibFramedPointers.unframe(framed, length);
    }

    /// Unframing a framed table gives the table back, at every length.
    function testFrameRoundTrips(bytes memory packed) external pure {
        assertEq(LibFramedPointers.unframe(LibFramedPointers.frame(packed), packed.length), packed);
    }

    /// The framed layout is 32 zero bytes, then a `PUSH32` before each 32-byte chunk, the last zero-padded.
    function testFrameLayout(bytes memory packed) external pure {
        bytes memory framed = LibFramedPointers.frame(packed);
        uint256 chunks = (packed.length + 31) / 32;
        assertEq(framed.length, 32 + chunks * 33);
        for (uint256 i = 0; i < 32; i++) {
            assertEq(uint8(framed[i]), 0);
        }
        for (uint256 i = 0; i < chunks; i++) {
            assertEq(uint8(framed[32 + i * 33]), 0x7f);
            for (uint256 j = 0; j < 32; j++) {
                uint256 k = i * 32 + j;
                assertEq(uint8(framed[32 + i * 33 + 1 + j]), k < packed.length ? uint8(packed[k]) : 0);
            }
        }
    }

    /// A fixed example: two pointers, one holding `0x5b`, framed by hand.
    function testFrameFixedExample() external pure {
        bytes memory expected = bytes.concat(new bytes(32), hex"7f", hex"0c5b0ca3", new bytes(28));
        assertEq(LibFramedPointers.frame(hex"0c5b0ca3"), expected);
    }

    /// The interpreter's generated framed table unframes to its generated packed table and to what it builds.
    function testInterpreterFramedTableIsItsTable() external {
        assertEq(OPCODE_FUNCTION_POINTERS.length, OPCODE_FUNCTION_POINTERS_LENGTH);
        assertEq(
            this.externalUnframe(OPCODE_FUNCTION_POINTERS_FRAMED, OPCODE_FUNCTION_POINTERS_LENGTH),
            OPCODE_FUNCTION_POINTERS
        );
        assertEq(
            OPCODE_FUNCTION_POINTERS_FRAMED,
            LibFramedPointers.frame(new RainlangInterpreter().buildOpcodeFunctionPointers())
        );
    }
}
