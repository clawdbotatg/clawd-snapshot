// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title CLAWDSnapshot
 * @notice Onchain snapshot registry. Record holder balances at a point in time.
 *         5K CLAWD burned per snapshot record.
 */
contract CLAWDSnapshot is Ownable {
    using SafeERC20 for IERC20;

    IERC20 public immutable clawd;
    address public constant DEAD = 0x000000000000000000000000000000000000dEaD;
    uint256 public constant COST_PER_RECORD = 5000 * 1e18;

    uint256 public nextSnapshotId;
    uint256 public totalBurned;
    uint256 public totalRecords;

    struct Snapshot {
        string label;
        uint256 timestamp;
        uint256 recordCount;
    }

    mapping(uint256 => Snapshot) public snapshots;
    mapping(uint256 => mapping(address => uint256)) public balanceAt;
    mapping(uint256 => address[]) internal _holders;

    event SnapshotTaken(uint256 indexed id, string label, uint256 recordCount, uint256 burned);

    constructor(address _clawd, address _owner) Ownable(_owner) {
        clawd = IERC20(_clawd);
    }

    function takeSnapshot(string calldata label, address[] calldata holders, uint256[] calldata balances) external onlyOwner {
        require(holders.length == balances.length, "Length mismatch");
        require(holders.length > 0 && holders.length <= 100, "1-100 records");
        require(bytes(label).length > 0 && bytes(label).length <= 50, "Label 1-50");

        uint256 cost = holders.length * COST_PER_RECORD;
        clawd.safeTransferFrom(msg.sender, DEAD, cost);
        totalBurned += cost;

        uint256 id = nextSnapshotId++;
        snapshots[id] = Snapshot(label, block.timestamp, holders.length);
        _holders[id] = holders;

        for (uint256 i = 0; i < holders.length; i++) {
            balanceAt[id][holders[i]] = balances[i];
        }

        totalRecords += holders.length;
        emit SnapshotTaken(id, label, holders.length, cost);
    }

    function getHolders(uint256 id) external view returns (address[] memory) {
        return _holders[id];
    }
}
