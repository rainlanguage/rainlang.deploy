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
    OPCODE_FUNCTION_POINTERS_FRAMED,
    OPCODE_FUNCTION_POINTERS_LENGTH
} from "../generated/RainlangInterpreterPointers.sol";
import {LibFramedPointers} from "../lib/LibFramedPointers.sol";

/// @title RainlangInterpreter
/// @notice `BaseRainlangInterpreter` bound to its generated opcode function
/// pointer table.
contract RainlangInterpreter is BaseRainlangInterpreter {
    /// @inheritdoc BaseRainlangInterpreter
    /// @dev Unframes `OPCODE_FUNCTION_POINTERS_FRAMED`, so the packed table, which can hold a `0x5b` byte, is never
    /// in this contract's code.
    function opcodeFunctionPointers() internal view virtual override returns (bytes memory) {
        return LibFramedPointers.unframe(OPCODE_FUNCTION_POINTERS_FRAMED, OPCODE_FUNCTION_POINTERS_LENGTH);
    }
}
