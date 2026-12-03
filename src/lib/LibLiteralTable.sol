// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity ^0.8.25;

import {Vm} from "forge-std-1.17.0/src/Vm.sol";

/// @title LibLiteralTable
/// @notice Generates Solidity source for a free function that builds a byte table in memory from 32-byte literals.
///
/// A `bytes` constant is copied from data appended to the contract's code, and the EVM treats any `0x5b` byte outside
/// a `PUSH` immediate as a valid jump destination, so a table holding `0x5b` makes the bytes after it executable code.
/// The generated function instead `mstore`s each 32-byte chunk of the table as a literal, which compiles to a `PUSH`
/// instruction in the code stream: every table byte is `PUSH` immediate data.
library LibLiteralTable {
    /// @param vm The forge cheatcodes, for formatting.
    /// @param natspec The doc comment written above the function.
    /// @param name The function's name.
    /// @param table The bytes the function returns.
    /// @return The function's source.
    function functionString(Vm vm, string memory natspec, string memory name, bytes memory table)
        internal
        pure
        returns (string memory)
    {
        bytes memory padded = bytes.concat(table, new bytes((32 - table.length % 32) % 32));
        uint256 chunks = padded.length / 32;
        string memory body = string.concat(
            "        table := mload(0x40)\n        mstore(0x40, add(table, ",
            vm.toString(32 + padded.length),
            "))\n        mstore(table, ",
            vm.toString(table.length),
            ")\n"
        );
        for (uint256 i = 0; i < chunks; i++) {
            bytes32 chunk;
            assembly ("memory-safe") {
                chunk := mload(add(add(padded, 0x20), mul(i, 0x20)))
            }
            body = string.concat(
                body, "        mstore(add(table, ", vm.toString(32 + i * 32), "), ", vm.toString(chunk), ")\n"
            );
        }
        return string.concat(
            natspec,
            "\nfunction ",
            name,
            "() pure returns (bytes memory table) {\n    assembly (\"memory-safe\") {\n",
            body,
            "    }\n}"
        );
    }
}
