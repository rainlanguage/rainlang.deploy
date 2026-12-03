// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity ^0.8.25;

/// @title LibFramedPointers
/// @notice A function pointer table stored inside `PUSH32` immediates, so no byte of it is a valid `JUMPDEST`.
///
/// A constant's bytes are appended to the contract's code, and the EVM treats any `0x5b` byte outside a `PUSH`
/// immediate as a valid jump destination. A packed pointer table holding a `0x5b` byte therefore makes the bytes after
/// it executable code. The framed layout is 32 zero bytes, then each 32-byte chunk of the table, the last zero-padded,
/// behind a `PUSH32` (`0x7f`) opcode. A `PUSH` immediate is at most 32 bytes, so however the preceding code ends,
/// decoding is on an instruction boundary by the end of the zero bytes: each chunk is then `PUSH32` immediate data.
library LibFramedPointers {
    /// The `PUSH32` opcode.
    uint8 constant PUSH32 = 0x7f;

    /// @param packed The table.
    /// @return framed `packed` in the framed layout.
    function frame(bytes memory packed) internal pure returns (bytes memory framed) {
        //slither-disable-next-line divide-before-multiply
        uint256 chunks = (packed.length + 31) / 32;
        framed = new bytes(32 + chunks * 33);
        for (uint256 i = 0; i < chunks; i++) {
            framed[32 + i * 33] = bytes1(PUSH32);
            for (uint256 j = 0; j < 32 && i * 32 + j < packed.length; j++) {
                framed[32 + i * 33 + 1 + j] = packed[i * 32 + j];
            }
        }
    }

    /// @param framed A table in the framed layout.
    /// @param length The table's length in bytes.
    /// @return packed The table.
    function unframe(bytes memory framed, uint256 length) internal pure returns (bytes memory packed) {
        //slither-disable-next-line divide-before-multiply
        uint256 chunks = (length + 31) / 32;
        packed = new bytes(chunks * 32);
        assembly ("memory-safe") {
            // Chunk `i` is the 32 bytes after its `PUSH32`, at `framed`'s data + 32 + 33i + 1.
            let source := add(framed, 0x41)
            let target := add(packed, 0x20)
            for { let i := 0 } lt(i, chunks) { i := add(i, 1) } {
                mstore(add(target, mul(i, 0x20)), mload(add(source, mul(i, 33))))
            }
            mstore(packed, length)
        }
    }
}
