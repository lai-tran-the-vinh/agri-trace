// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract ProductTrace {
    error ProductAlreadyExists();
    error ProductNotFound();
    error NotProductOwner();
    error InvalidProductId();
    error InvalidOwnerAddress();

    struct Product {
        string uuid;
        address owner;
        string dataHash;
        uint256 createdAt;
        uint256 updatedAt;
        bool exists;
    }

    mapping(string => Product) private productsByUuid;

    event ProductAdded(string uuid, address owner, string hash);
    event ProductUpdated(string uuid, string newHash);
    event OwnershipTransferred(string uuid, address oldOwner, address newOwner);

    modifier validUuid(string memory _uuid) {
        if (bytes(_uuid).length == 0) {
            revert InvalidProductId();
        }
        _;
    }

    modifier productExists(string memory _uuid) {
        if (!productsByUuid[_uuid].exists) {
            revert ProductNotFound();
        }
        _;
    }

    modifier onlyOwner(string memory _uuid) {
        if (productsByUuid[_uuid].owner != msg.sender) {
            revert NotProductOwner();
        }
        _;
    }

    function addProduct(string memory _uuid, string memory _hash) public validUuid(_uuid) {
        if (productsByUuid[_uuid].exists) {
            revert ProductAlreadyExists();
        }

        productsByUuid[_uuid] = Product({
            uuid: _uuid,
            owner: msg.sender,
            dataHash: _hash,
            createdAt: block.timestamp,
            updatedAt: block.timestamp,
            exists: true
        });

        emit ProductAdded(_uuid, msg.sender, _hash);
    }

    function getProduct(string memory _uuid)
        public
        view
        validUuid(_uuid)
        productExists(_uuid)
        returns (
            string memory,
            address,
            string memory,
            uint256
        )
    {
        Product memory p = productsByUuid[_uuid];
        return (p.uuid, p.owner, p.dataHash, p.updatedAt);
    }

    function updateProduct(string memory _uuid, string memory _newHash)
        public
        validUuid(_uuid)
        productExists(_uuid)
        onlyOwner(_uuid)
    {
        Product storage p = productsByUuid[_uuid];
        p.dataHash = _newHash;
        p.updatedAt = block.timestamp;

        emit ProductUpdated(_uuid, _newHash);
    }

    function productExistsCheck(string memory _uuid) public view validUuid(_uuid) returns (bool) {
        return productsByUuid[_uuid].exists;
    }
}