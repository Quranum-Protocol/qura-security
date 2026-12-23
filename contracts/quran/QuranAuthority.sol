// SPDX-License-Identifier: UNLICENSED
// All rights reserved. Public inspection only. See LICENSE.
pragma solidity ^0.8.24;

import {Initializable} from "@openzeppelin/contracts/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts/proxy/utils/UUPSUpgradeable.sol";

/// @notice Personnel permissions for the unlaunched main protocol, never IDO.
/// @dev UUPS upgrades require the current admin, not delegated UPGRADER_ROLE.
contract QuranAuthority is Initializable, UUPSUpgradeable {
    bytes32 public constant DEFAULT_ADMIN_ROLE = bytes32(0);
    bytes32 public constant PARAMETER_ROLE = keccak256("PARAMETER_ROLE");
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant UPGRADER_ROLE = keccak256("UPGRADER_ROLE");

    address public admin;
    address public pendingAdmin;
    // Permissions assigned to the current admin belong to the administrator seat.
    // Delegates have their own generation; retirement invalidates all old grants.
    mapping(address => uint256) public generation;
    mapping(address => mapping(bytes32 => mapping(address => uint256)))
        private _grants;

    event AdminProposed(address indexed admin, address indexed pendingAdmin);
    event AdminTransferred(
        address indexed previousAdmin,
        address indexed newAdmin
    );
    event PermissionSet(
        address indexed scope,
        bytes32 indexed role,
        address indexed account,
        bool enabled
    );

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address initialAdmin) external initializer {
        require(
            initialAdmin != address(0) && initialAdmin != address(this),
            "Authority: admin"
        );
        admin = initialAdmin;
        _set(address(0), PARAMETER_ROLE, initialAdmin, true);
        _set(address(0), PAUSER_ROLE, initialAdmin, true);
        _set(address(0), UPGRADER_ROLE, initialAdmin, true);
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Authority: admin only");
        _;
    }

    function _authorizeUpgrade(address) internal override onlyAdmin {}

    function isGlobalRole(bytes32 role) public pure returns (bool) {
        return
            role == DEFAULT_ADMIN_ROLE ||
            role == PARAMETER_ROLE ||
            role == PAUSER_ROLE ||
            role == UPGRADER_ROLE;
    }

    function hasRole(
        address scope,
        bytes32 role,
        address account
    ) public view returns (bool) {
        if (account == address(0) || account == address(this)) return false;
        if (role == DEFAULT_ADMIN_ROLE) return account == admin;
        if (isGlobalRole(role)) scope = address(0);
        address key = account == admin ? address(this) : account;
        return _grants[scope][role][key] == generation[key] + 1;
    }

    /// @notice Zero scope for global roles; a specific module/token for other roles.
    function setPermission(
        address scope,
        bytes32 role,
        address account,
        bool enabled
    ) external onlyAdmin {
        require(role != DEFAULT_ADMIN_ROLE, "Authority: two step admin");
        require(
            isGlobalRole(role) ? scope == address(0) : scope.code.length != 0,
            "Authority: scope"
        );
        require(
            account != address(0) && account != address(this),
            "Authority: account"
        );
        _set(scope, role, account, enabled);
    }

    function proposeAdmin(address next) external onlyAdmin {
        require(
            next != address(0) && next != admin && next != address(this),
            "Authority: admin"
        );
        pendingAdmin = next;
        emit AdminProposed(admin, next);
    }

    function renouncePermission(address scope, bytes32 role) external {
        require(role != DEFAULT_ADMIN_ROLE, "Authority: two step admin");
        require(
            isGlobalRole(role) ? scope == address(0) : scope.code.length != 0,
            "Authority: scope"
        );
        _set(scope, role, msg.sender, false);
    }

    function cancelAdminTransfer() external onlyAdmin {
        pendingAdmin = address(0);
        emit AdminProposed(admin, address(0));
    }

    function acceptAdmin() external {
        require(
            msg.sender == pendingAdmin && pendingAdmin != address(0),
            "Authority: pending admin"
        );
        address previous = admin;
        // Neither retired nor incoming admin keeps a hidden delegate grant that
        // could reappear after a later handover. Seat permissions follow the seat.
        generation[previous] += 1;
        generation[msg.sender] += 1;
        admin = msg.sender;
        pendingAdmin = address(0);
        emit AdminTransferred(previous, msg.sender);
    }

    function _set(
        address scope,
        bytes32 role,
        address account,
        bool enabled
    ) private {
        address key = account == admin ? address(this) : account;
        _grants[scope][role][key] = enabled ? generation[key] + 1 : 0;
        emit PermissionSet(scope, role, account, enabled);
    }
}
