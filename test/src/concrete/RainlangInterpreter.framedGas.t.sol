// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {Test, console2} from "forge-std-1.17.0/src/Test.sol";
import {
    IInterpreterV4,
    SourceIndexV2,
    EvalV4,
    StackItem,
    FullyQualifiedNamespace
} from "rainlang-0.2.42/src/interface/IInterpreterV4.sol";
import {IInterpreterStoreV3} from "rainlang-0.2.42/src/interface/IInterpreterStoreV3.sol";
import {IParserV2} from "rainlang-0.2.42/src/interface/IParserV2.sol";
import {
    OPCODE_FUNCTION_POINTERS,
    OPCODE_FUNCTION_POINTERS_FRAMED,
    OPCODE_FUNCTION_POINTERS_LENGTH
} from "../../../src/generated/RainlangInterpreterPointers.sol";
import {LibFramedPointers} from "../../../src/lib/LibFramedPointers.sol";
import {LibInterpreterDeploy} from "../../../src/lib/deploy/LibInterpreterDeploy.sol";

/// Measures what unframing the pointer table adds to each `eval4`, against an eval on the deployed interpreter.
/// `eval4` loads the table once per call, so the difference between the two loads is the whole per-eval overhead.
contract RainlangInterpreterFramedGasTest is Test {
    function framedLoadGas() internal view returns (uint256 gas, bytes memory table) {
        uint256 before = gasleft();
        table = LibFramedPointers.unframe(OPCODE_FUNCTION_POINTERS_FRAMED, OPCODE_FUNCTION_POINTERS_LENGTH);
        gas = before - gasleft();
    }

    function packedLoadGas() internal view returns (uint256 gas, bytes memory table) {
        uint256 before = gasleft();
        table = OPCODE_FUNCTION_POINTERS;
        gas = before - gasleft();
    }

    function evalGas(bytes memory rainlang) internal returns (uint256) {
        LibInterpreterDeploy.etchRainlang(vm);
        bytes memory bytecode = IParserV2(LibInterpreterDeploy.COMPILER_DEPLOYED_ADDRESS).parse2(rainlang);
        EvalV4 memory eval = EvalV4({
            store: IInterpreterStoreV3(LibInterpreterDeploy.STORE_DEPLOYED_ADDRESS),
            namespace: FullyQualifiedNamespace.wrap(0),
            bytecode: bytecode,
            sourceIndex: SourceIndexV2.wrap(0),
            context: new bytes32[][](0),
            inputs: new StackItem[](0),
            stateOverlay: new bytes32[](0)
        });
        IInterpreterV4 interpreter = IInterpreterV4(LibInterpreterDeploy.INTERPRETER_DEPLOYED_ADDRESS);
        // Warm the account so the measurement is the eval alone.
        interpreter.eval4(eval);
        uint256 before = gasleft();
        interpreter.eval4(eval);
        return before - gasleft();
    }

    function testFramedTableLoadOverhead() external {
        (uint256 framed, bytes memory framedTable) = framedLoadGas();
        (uint256 packed, bytes memory packedTable) = packedLoadGas();
        assertEq(framedTable, packedTable);
        console2.log("framed load", framed);
        console2.log("packed load", packed);
        console2.log("overhead per eval", framed - packed);
        console2.log("eval trivial", evalGas("_: 1;"));
        console2.log("eval arithmetic", evalGas("a: add(1 2), b: mul(a 3), _: sub(b a);"));
    }
}
