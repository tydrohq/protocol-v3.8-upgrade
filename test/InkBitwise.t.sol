// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import {IPool} from "aave-helpers/src/ProtocolV3TestBase.sol";
import {GovV3Helpers} from "aave-helpers/src/GovV3Helpers.sol";
import {IPermissionedPayloadsController} from "aave-helpers/src/dependencies/IPermissionedPayloadsController.sol";
import {IPayloadsControllerCore} from "aave-address-book/GovernanceV3.sol";
import {AaveV3InkWhitelabel} from "aave-address-book/AaveV3InkWhitelabel.sol";
import {DeploymentLibrary} from "../script/Deploy.s.sol";
import {AaveV3InkWhitelabelBitwise} from "../src/address-book/AaveV3InkWhitelabelBitwise.sol";
import {GovernanceV3InkWhitelabelBitwise} from "../src/address-book/GovernanceV3InkWhitelabelBitwise.sol";

import {UpgradeTest, UpgradePayload} from "./UpgradeTest.t.sol";
import {IPoolRevision} from "../src/interfaces/IPoolRevision.sol";
import {Deployments} from "../src/Deployments.sol";

contract InkBitwiseTest is UpgradeTest("ink", 64611000) {
  constructor() {
    NETWORK_SUB_NAME = "Bitwise";
  }

  function executePayload(Vm vm, address payload) internal virtual override {
    GovV3Helpers.executePayload(vm, payload, address(GovernanceV3InkWhitelabelBitwise.PERMISSIONED_PAYLOADS_CONTROLLER));
  }

  /// @dev `defaultTest` derives the controller from the pool, which resolves to the Aave DAO one on Ink
  /// forge-config: default.isolate = true
  function test_diff() external override {
    UpgradePayload payload = UpgradePayload(_getTestPayload());
    IPool pool = payload.POOL();

    defaultTest(
      string(abi.encodePacked(vm.toString(block.chainid), "_", vm.toString(address(pool)))),
      pool,
      address(payload),
      GovernanceV3InkWhitelabelBitwise.PERMISSIONED_PAYLOADS_CONTROLLER
    );
  }

  function _getPayloadsController(IPool) internal pure override returns (IPayloadsControllerCore) {
    return GovernanceV3InkWhitelabelBitwise.PERMISSIONED_PAYLOADS_CONTROLLER;
  }

  function _getPayload() internal virtual override returns (address) {
    return DeploymentLibrary._deployInkBitwise();
  }

  function _getDeployedPayload() internal virtual override returns (address) {
    return Deployments.INK_BITWISE;
  }

  function test_payloadTargetsBitwise() external {
    UpgradePayload payload = UpgradePayload(_getTestPayload());
    assertEq(address(payload.POOL_ADDRESSES_PROVIDER()), address(AaveV3InkWhitelabelBitwise.POOL_ADDRESSES_PROVIDER));
    assertEq(address(payload.POOL()), address(AaveV3InkWhitelabelBitwise.POOL));
  }

  /// @dev The Bitwise implementation is the code Aave Labs deployed for the Ink whitelabel market:
  /// same runtime bytecode once its two immutables (addresses provider, rate strategy) are swapped.
  function test_poolImplMatchesInkWhitelabelImpl() external {
    UpgradePayload bitwise = UpgradePayload(_getTestPayload());
    UpgradePayload ink = UpgradePayload(Deployments.INK);
    IPool bitwisePool = bitwise.POOL();

    bytes memory code = bitwise.POOL_IMPL().code;
    assertGt(
      _replaceAddress(code, address(bitwise.POOL_ADDRESSES_PROVIDER()), address(ink.POOL_ADDRESSES_PROVIDER())), 0
    );
    assertGt(
      _replaceAddress(
        code, bitwisePool.RESERVE_INTEREST_RATE_STRATEGY(), AaveV3InkWhitelabel.POOL.RESERVE_INTEREST_RATE_STRATEGY()
      ),
      0
    );
    assertEq(keccak256(code), keccak256(ink.POOL_IMPL().code));
  }

  /// @dev The transaction the Bitwise Safe signs: `createPayload` on the Bitwise controller, then anyone executes.
  function test_permissionedCalldataUpgradesPool() external {
    address payloadAddress = _getTestPayload();
    IPayloadsControllerCore controller = GovernanceV3InkWhitelabelBitwise.PERMISSIONED_PAYLOADS_CONTROLLER;
    assertEq(
      IPermissionedPayloadsController(address(controller)).payloadsManager(),
      GovernanceV3InkWhitelabelBitwise.PAYLOADS_MANAGER
    );

    IPayloadsControllerCore.ExecutionAction[] memory actions = new IPayloadsControllerCore.ExecutionAction[](1);
    actions[0] = GovV3Helpers.buildAction(payloadAddress);
    bytes memory createPayloadCalldata = abi.encodeCall(IPayloadsControllerCore.createPayload, (actions));
    console.log("safe:", GovernanceV3InkWhitelabelBitwise.PAYLOADS_MANAGER);
    console.log("to:  ", address(controller));
    console.logBytes(createPayloadCalldata);

    vm.prank(GovernanceV3InkWhitelabelBitwise.PAYLOADS_MANAGER);
    (bool success, bytes memory returnData) = address(controller).call(createPayloadCalldata);
    assertTrue(success);
    uint40 payloadId = abi.decode(returnData, (uint40));

    IPayloadsControllerCore.Payload memory payload = controller.getPayloadById(payloadId);
    vm.warp(payload.queuedAt + payload.delay + 1);
    controller.executePayload(payloadId);

    UpgradePayload upgradePayload = UpgradePayload(payloadAddress);
    assertEq(IPoolRevision(address(upgradePayload.POOL())).POOL_REVISION(), upgradePayload.NEW_POOL_REVISION());
    assertEq(_getImplementation(address(upgradePayload.POOL())), upgradePayload.POOL_IMPL());
  }

  /// @dev Replaces every occurrence of `from` with `to` in `code`, returns the number of replacements.
  function _replaceAddress(bytes memory code, address from, address to) internal pure returns (uint256 count) {
    bytes20 needle = bytes20(from);
    bytes20 replacement = bytes20(to);
    for (uint256 i = 0; i + 20 <= code.length; i++) {
      bytes20 candidate;
      assembly {
        candidate := mload(add(add(code, 32), i))
      }
      if (candidate != needle) continue;
      for (uint256 j = 0; j < 20; j++) {
        code[i + j] = replacement[j];
      }
      ++count;
      i += 19;
    }
  }
}
