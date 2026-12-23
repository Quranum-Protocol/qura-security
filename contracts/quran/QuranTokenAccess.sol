// SPDX-License-Identifier: UNLICENSED
// All rights reserved. Public inspection only. See LICENSE.
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {QuranAuthority} from "./QuranAuthority.sol";

error InvalidAuthorityPermission();

abstract contract QuranTokenAccess is AccessControl {
    QuranAuthority public immutable authority;

    constructor(address authority_) {
        if (authority_.code.length == 0) revert InvalidAuthorityPermission();
        authority = QuranAuthority(authority_);
        if (authority.admin() == address(0))
            revert InvalidAuthorityPermission();
    }

    function hasRole(
        bytes32 role,
        address account
    ) public view override returns (bool) {
        return authority.hasRole(address(this), role, account);
    }

    // Authorization is stored exclusively in QuranAuthority.
    // Retain inherited ABI/storage, but reject every local permission mutation.
    function grantRole(bytes32, address) public pure override {
        revert InvalidAuthorityPermission();
    }

    function revokeRole(bytes32, address) public pure override {
        revert InvalidAuthorityPermission();
    }

    function renounceRole(bytes32, address) public pure override {
        revert InvalidAuthorityPermission();
    }

}
