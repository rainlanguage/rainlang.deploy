// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {BaseRainlangInterpreter} from "rainlang-0.2.42/src/abstract/BaseRainlangInterpreter.sol";
import {

    // Exported for convenience.
    //forge-lint: disable-next-line(unused-import)
    BYTECODE_HASH as INTERPRETER_BYTECODE_HASH,

    // Exported for convenience.
    //forge-lint: disable-next-line(unused-import)
    OPCODE_FUNCTION_POINTERS,
    opcodeFunctionPointersLiteral
} from "../generated/RainlangInterpreterPointers.sol";

/// @title RainlangInterpreter
/// @notice `BaseRainlangInterpreter` bound to its generated opcode function
/// pointer table.
contract RainlangInterpreter is BaseRainlangInterpreter {
    /// @inheritdoc BaseRainlangInterpreter
    /// @dev Builds the table from `PUSH` literals rather than copying `OPCODE_FUNCTION_POINTERS` from code data, so a
    /// `0x5b` byte in the table is never a valid `JUMPDEST`.
    function opcodeFunctionPointers() internal view virtual override returns (bytes memory) {
        return opcodeFunctionPointersLiteral();
    }
}
