// SPDX-License-Identifier: LicenseRef-DCL-1.0
// SPDX-FileCopyrightText: Copyright (c) 2020 Rain Open Source Software Ltd
pragma solidity =0.8.25;

import {RainDeployVerifyDeclaration} from "rain-deploy-0.1.47/src/abstract/RainDeployVerifyDeclaration.sol";
import {DeployDeclaration} from "rain-deploy-0.1.47/src/abstract/RainDeploySuitesBase.sol";
import {RainlangDeploySuites} from "../../../src/abstract/RainlangDeploySuites.sol";

contract RainlangDeployDeclarationTest is RainlangDeploySuites, RainDeployVerifyDeclaration {
    /// Every release and candidate is declared on every declared network, `zerog` included, so any can be dispatched
    /// to any of them: no release's networks are narrowed to the roster it was cut for.
    function testEverySuiteIsDeployableOnEveryDeclaredNetwork() external view {
        DeployDeclaration memory d = declaration();
        assertGt(d.released.length, 1);
        bytes32 networks = keccak256(abi.encode(d.networks));
        for (uint256 i = 0; i < d.released.length; i++) {
            assertEq(keccak256(abi.encode(d.released[i].networks)), networks, d.released[i].suite);
        }
        for (uint256 i = 0; i < d.candidates.length; i++) {
            assertEq(keccak256(abi.encode(d.candidates[i].snapshot.networks)), networks, d.candidates[i].snapshot.suite);
        }
    }
}
