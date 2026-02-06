//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;
import "./DeployHelpers.s.sol";
import { DeployCLAWDSnapshot } from "./DeployCLAWDSnapshot.s.sol";
contract DeployScript is ScaffoldETHDeploy {
  function run() external { DeployCLAWDSnapshot d = new DeployCLAWDSnapshot(); d.run(); }
}
