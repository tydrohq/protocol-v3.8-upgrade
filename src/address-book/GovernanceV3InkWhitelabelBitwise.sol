// SPDX-License-Identifier: MIT
pragma solidity >=0.6.0;

import {IPayloadsControllerCore} from "aave-address-book/GovernanceV3.sol";

// Bitwise market on Ink, not in the upstream address book yet
library GovernanceV3InkWhitelabelBitwise {
  // https://explorer.inkonchain.com/address/0x7cCC8a3DF66a2cDEa6c0629412378752Db5014EA
  IPayloadsControllerCore internal constant PERMISSIONED_PAYLOADS_CONTROLLER =
    IPayloadsControllerCore(0x7cCC8a3DF66a2cDEa6c0629412378752Db5014EA);

  // https://explorer.inkonchain.com/address/0x4a8c5c312DDB1f2407E358742c3Ff04404A09DB8
  address internal constant PERMISSIONED_PAYLOADS_CONTROLLER_EXECUTOR = 0x4a8c5c312DDB1f2407E358742c3Ff04404A09DB8;

  // Bitwise Safe, the controller's payloadsManager: the only account that can create payloads
  // https://explorer.inkonchain.com/address/0x663406FFAC48b15e5A46Edf154Dd7e471cB0C2B9
  address internal constant PAYLOADS_MANAGER = 0x663406FFAC48b15e5A46Edf154Dd7e471cB0C2B9;
}
