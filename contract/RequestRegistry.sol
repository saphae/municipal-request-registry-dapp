// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MunicipalAccessControl {
    enum Role { NONE, CITIZEN, OFFICER, AUDITOR, ADMIN }

    mapping(address => Role) public roles;
    address public owner;

    mapping(address => bytes32) public officerLocation;

    event RoleAssigned(address indexed account, Role role);
    event OfficerLocationSet(address indexed officer, bytes32 indexed locationId);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier onlyRole(Role r) {
        require(roles[msg.sender] == r, "Unauthorized role");
        _;
    }

    constructor() {
        owner = msg.sender;
        roles[msg.sender] = Role.ADMIN;
        emit RoleAssigned(msg.sender, Role.ADMIN);
    }

    function setRole(address account, Role role) external onlyOwner {
        roles[account] = role;
        emit RoleAssigned(account, role);
    }

    function getRole(address account) external view returns (Role) {
        return roles[account];
    }

    function setOfficerLocation(address officer, bytes32 locationId) external onlyOwner {
        require(roles[officer] == Role.OFFICER, "Not an officer");
        officerLocation[officer] = locationId;
        emit OfficerLocationSet(officer, locationId);
    }
}

contract RequestRegistry is MunicipalAccessControl {
    enum Status { NONE, PENDING, APPROVED, REJECTED, ISSUED }

    struct Request {
        address citizen;
        bytes32 locationId;
        string docType;
        bytes32 metaHash;
        bytes32 certificateHash;
        Status status;
        address approvedBy;
        address rejectedBy;
        uint64 createdAt;
        uint64 approvedAt;
        uint64 issuedAt;
        string rejectionReason;
    }

    uint256 public nextRequestId;
    mapping(uint256 => Request) public requests;

    event RequestCreated(uint256 indexed requestId, address indexed citizen, bytes32 indexed locationId, string docType);
    event RequestApproved(uint256 indexed requestId, address indexed officer, bytes32 indexed locationId);
    event RequestRejected(uint256 indexed requestId, address indexed officer, bytes32 indexed locationId, string reason);
    event CertificateIssued(uint256 indexed requestId, bytes32 indexed locationId, bytes32 certificateHash);

    modifier onlyOfficerInRequestLocation(uint256 requestId) {
        require(roles[msg.sender] == Role.OFFICER, "Only officers");
        require(
            officerLocation[msg.sender] == requests[requestId].locationId,
            "Wrong location"
        );
        _;
    }

    // Citizens submit requests (through the app)
    function createRequest(bytes32 locationId, string calldata docType, bytes32 metaHash) external {
        require(roles[msg.sender] == Role.CITIZEN, "Only citizens");
        uint256 requestId = nextRequestId;

        requests[requestId] = Request({
            citizen: msg.sender,
            locationId: locationId,
            docType: docType,
            metaHash: metaHash,
            certificateHash: 0,
            status: Status.PENDING,
            approvedBy: address(0),
            rejectedBy: address(0),
            createdAt: uint64(block.timestamp),
            approvedAt: 0,
            issuedAt: 0,
            rejectionReason: ""
        });

        nextRequestId += 1;
        emit RequestCreated(requestId, msg.sender, locationId, docType);
    }

    // Officers approve requests
    function approveRequest(uint256 requestId) external onlyOfficerInRequestLocation(requestId) {
        Request storage r = requests[requestId];
        require(r.status == Status.PENDING, "Not pending");

        r.status = Status.APPROVED;
        r.approvedBy = msg.sender;
        r.approvedAt = uint64(block.timestamp);

        emit RequestApproved(requestId, msg.sender, r.locationId);
    }

    // Officers reject requests
    function rejectRequest(uint256 requestId, string calldata reason) external onlyOfficerInRequestLocation(requestId) {
        Request storage r = requests[requestId];
        require(r.status == Status.PENDING, "Not pending");

        r.status = Status.REJECTED;
        r.rejectedBy = msg.sender;
        r.rejectionReason = reason;

        emit RequestRejected(requestId, msg.sender, r.locationId, reason);
    }

    // Officers issue certificate after approval
    function issueCertificate(uint256 requestId, bytes32 certificateHash) external onlyOfficerInRequestLocation(requestId) {
        Request storage r = requests[requestId];
        require(r.status == Status.APPROVED, "Not approved");

        r.status = Status.ISSUED;
        r.certificateHash = certificateHash;
        r.issuedAt = uint64(block.timestamp);

        emit CertificateIssued(requestId, r.locationId, certificateHash);
    }

    // Public verification
    function verifyCertificate(uint256 requestId, bytes32 certificateHash) external view returns (bool) {
        return requests[requestId].certificateHash == certificateHash &&
               requests[requestId].status == Status.ISSUED;
    }
}
