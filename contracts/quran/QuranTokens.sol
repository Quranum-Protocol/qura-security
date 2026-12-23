// SPDX-License-Identifier: UNLICENSED
// All rights reserved. Public inspection only. See LICENSE.
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {QuranTokenAccess} from "./QuranTokenAccess.sol";

contract RONToken is ERC20, QuranTokenAccess {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    constructor(address authority_) ERC20("RON", "RON") QuranTokenAccess(authority_) {
    }

    function mint(address to, uint256 amount) external onlyRole(MINTER_ROLE) {
        _mint(to, amount);
    }

    /// @notice Quran follows DIA's six-decimal token unit convention.
    function decimals() public pure override returns (uint8) {
        return 6;
    }
}

/// @dev Mirrors the DIA AMD style: issuance is bounded by cumulative minted amount,
/// while burn accounting is separately observable.
contract TIAToken is ERC20, QuranTokenAccess {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    uint256 public immutable maxMinted;
    uint256 public immutable minimumLiveSupply;
    uint256 public cumulativeMinted;
    uint256 public burnSupply;
    /// @notice Emitted only by accounted burns (burn / burnFrom); a plain transfer to BURN_ADDRESS does not emit it.
    event Burned(address indexed from, address indexed operator, uint256 amount);
    address public constant BURN_ADDRESS =
        0x000000000000000000000000000000000000dEaD;

    constructor(
        address authority_,
        uint256 maxMinted_,
        uint256 minimumLiveSupply_
    ) ERC20("TIA", "TIA") QuranTokenAccess(authority_) {
        require(maxMinted_ >= minimumLiveSupply_, "TIA: bad cap");
        maxMinted = maxMinted_;
        minimumLiveSupply = minimumLiveSupply_;
    }

    function mint(address to, uint256 amount) external onlyRole(MINTER_ROLE) {
        require(cumulativeMinted + amount <= maxMinted, "TIA: issuance cap");
        cumulativeMinted += amount;
        _mint(to, amount);
    }

    /// @notice Quran follows AMD's six-decimal token unit convention.
    function decimals() public pure override returns (uint8) {
        return 6;
    }

    function burnFrom(
        address account,
        uint256 amount
    ) external onlyRole(BURNER_ROLE) {
        _spendAllowance(account, msg.sender, amount);
        _burnAccounting(account, amount);
    }

    function burn(uint256 amount) external {
        _burnAccounting(msg.sender, amount);
    }

    /// @dev AMD semantics: burned supply is accounted cumulatively but does not reopen the cumulative mint cap.
    function _burnAccounting(address from, uint256 amount) internal {
        if (
            totalSupply() == maxMinted &&
            totalSupply() - burnSupply - amount <= minimumLiveSupply
        ) revert("TIA: minimum supply");
        if (totalSupply() - burnSupply - amount == 0)
            revert("TIA: zero supply");
        _transfer(from, BURN_ADDRESS, amount);
        burnSupply += amount;
        emit Burned(from, msg.sender, amount);
    }
}
