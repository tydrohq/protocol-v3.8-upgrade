// SPDX-License-Identifier: MIT
pragma solidity >=0.6.0;

import {IPoolAddressesProvider, IPool} from "aave-address-book/AaveV3.sol";

// Bitwise market on Ink, not in the upstream address book yet
library AaveV3InkWhitelabelBitwise {
  // https://explorer.inkonchain.com/address/0x971E5b3cD02E6cCB5C0F4dA3D165aC1d979499b8
  IPoolAddressesProvider internal constant POOL_ADDRESSES_PROVIDER =
    IPoolAddressesProvider(0x971E5b3cD02E6cCB5C0F4dA3D165aC1d979499b8);

  // https://explorer.inkonchain.com/address/0xBfF9343Df8680Fa4B7a04a3F0265965a5fEb60c4
  IPool internal constant POOL = IPool(0xBfF9343Df8680Fa4B7a04a3F0265965a5fEb60c4);

  // https://explorer.inkonchain.com/address/0x4a8c5c312DDB1f2407E358742c3Ff04404A09DB8
  address internal constant ACL_ADMIN = 0x4a8c5c312DDB1f2407E358742c3Ff04404A09DB8;
}
