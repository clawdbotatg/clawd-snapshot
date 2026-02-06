// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "forge-std/Test.sol";
import "../contracts/CLAWDSnapshot.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockCLAWD is ERC20 {
    constructor() ERC20("CLAWD","CLAWD") { _mint(msg.sender, 100e27); }
}

contract CLAWDSnapshotTest is Test {
    CLAWDSnapshot public snap;
    MockCLAWD public clawd;
    address owner = address(0xBEEF);
    address alice = address(0xA11CE);
    address bob = address(0xB0B);
    address constant DEAD = 0x000000000000000000000000000000000000dEaD;

    function setUp() public {
        clawd = new MockCLAWD();
        snap = new CLAWDSnapshot(address(clawd), owner);
        clawd.transfer(owner, 10e24);
        vm.prank(owner); clawd.approve(address(snap), type(uint256).max);
    }

    function _holders() internal view returns (address[] memory) {
        address[] memory h = new address[](2);
        h[0] = alice; h[1] = bob;
        return h;
    }

    function _bals() internal pure returns (uint256[] memory) {
        uint256[] memory b = new uint256[](2);
        b[0] = 1000e18; b[1] = 2000e18;
        return b;
    }

    function test_TakeSnapshot() public {
        vm.prank(owner); snap.takeSnapshot("Genesis", _holders(), _bals());
        (string memory label, uint256 ts, uint256 rc) = snap.snapshots(0);
        assertEq(label, "Genesis"); assertEq(rc, 2);
    }

    function test_BalanceAt() public {
        vm.prank(owner); snap.takeSnapshot("Genesis", _holders(), _bals());
        assertEq(snap.balanceAt(0, alice), 1000e18);
        assertEq(snap.balanceAt(0, bob), 2000e18);
    }

    function test_BurnCost() public {
        uint256 deadBefore = clawd.balanceOf(DEAD);
        vm.prank(owner); snap.takeSnapshot("S1", _holders(), _bals());
        assertEq(clawd.balanceOf(DEAD), deadBefore + 2 * 5000 * 1e18);
    }

    function test_GetHolders() public {
        vm.prank(owner); snap.takeSnapshot("S1", _holders(), _bals());
        address[] memory h = snap.getHolders(0);
        assertEq(h.length, 2);
    }

    function test_RevertMismatch() public {
        uint256[] memory b = new uint256[](1);
        b[0] = 100e18;
        vm.prank(owner);
        vm.expectRevert(bytes("Length mismatch"));
        snap.takeSnapshot("Bad", _holders(), b);
    }

    function test_Stats() public {
        vm.prank(owner); snap.takeSnapshot("S1", _holders(), _bals());
        assertEq(snap.totalRecords(), 2);
        assertEq(snap.nextSnapshotId(), 1);
    }
}
