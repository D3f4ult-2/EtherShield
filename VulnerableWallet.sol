// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// ATTENTION : volontairement vulnérable (laboratoire local uniquement).
contract VulnerableWallet {
    address public owner;

    constructor() payable {
        owner = msg.sender; // celui qui déploie devient propriétaire
    }

    receive() external payable {} // permet de recevoir de l'ETH

    function transferTo(address payable to, uint256 amount) external {
        require(tx.origin == owner, "not owner"); // <-- LA FAILLE
        (bool ok, ) = to.call{value: amount}("");
        require(ok, "send failed");
    }
}
