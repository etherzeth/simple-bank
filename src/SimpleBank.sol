// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

contract SimpleBank {
    mapping(address => uint256) internal balances;

    // State Variabels
    address private owner;
    uint256 public totals;

    // Custom Error
    error ZeroAmount();
    error Insufficient();

    // Set Owner Contract
    constructor() {
        owner = msg.sender;
    }

    // Modifier
    modifier onlyOwner() {
        require(msg.sender == owner, "Not Owner");
        _;
    }

    // Check Owner
    function checkOwner() public view returns (address) {
        return owner;
    }

    // Deposit
    function deposit() external payable {
        if (msg.value > 0) {
            if (msg.value > 0.05 ether) {
                balances[msg.sender] += msg.value;
                totals += msg.value;
            } else {
                revert Insufficient();
            }
        } else {
            revert ZeroAmount();
        }
    }

    // Withdraw
    function withdraw(uint256 _amount) external onlyOwner {
        if (_amount <= totals) {
            if (_amount <= balances[msg.sender]) {
                balances[msg.sender] -= _amount;
            }
            totals -= _amount;

            (bool sent,) = msg.sender.call{value: _amount}("");
            require(sent, "transfer failed");
        } else {
            revert Insufficient();
        }
    }

    // Check Total Balance
    function checkBalances(address _addr) public view returns (uint256) {
        return balances[_addr];
    }

    receive() external payable {
        balances[msg.sender] += msg.value;
        totals += msg.value;
    }

    fallback() external payable {
        revert("Function does not exist");
    }
}
