// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; // Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./FundingRecipient.sol";

contract CrowdFund {
    /////////////////
    /// Errors //////
    /////////////////

    error NotOpenToWithdraw();
    error WithdrawTransferFailed(address to, uint256 amount);
    error TooEarly(uint256 deadline, uint256 currentTimestamp);
    error AlreadyCompleted();

    //////////////////////
    /// State Variables //
    //////////////////////

    FundingRecipient public fundingRecipient;

    mapping(address => uint256) public balances;
    bool public openToWithdraw;

    // Khi chạy trên máy có thể đổi lại 30 seconds để thử nhanh
    uint256 public deadline = block.timestamp + 2 hours;
    uint256 public constant threshold = 1 ether;

    ////////////////
    /// Events /////
    ////////////////

    event Contribution(address, uint256);

    ///////////////////
    /// Modifiers /////
    ///////////////////

    modifier notCompleted() {
        if (fundingRecipient.completed()) revert AlreadyCompleted();
        _;
    }

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address fundingRecipientAddress) {
        fundingRecipient = FundingRecipient(fundingRecipientAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    /// Góp tiền. Mỗi địa chỉ được ghi sổ riêng để có thể hoàn lại.
    /// Chặn khi quỹ đã hoàn thành, nếu không tiền góp thêm sẽ bị kẹt.
    function contribute() public payable notCompleted {
        balances[msg.sender] += msg.value;
        emit Contribution(msg.sender, msg.value);
    }

    /// Rút lại phần đã góp khi không đạt mục tiêu.
    function withdraw() public notCompleted {
        if (!openToWithdraw) revert NotOpenToWithdraw();

        // Xóa số dư trước khi gửi ETH để không bị gọi lại rút nhiều lần
        uint256 amount = balances[msg.sender];
        balances[msg.sender] = 0;

        (bool sent, ) = msg.sender.call{ value: amount }("");
        if (!sent) revert WithdrawTransferFailed(msg.sender, amount);
    }

    /// Sau hạn chót: đủ ngưỡng thì chuyển hết cho bên nhận, thiếu thì mở cho rút.
    function execute() public notCompleted {
        if (block.timestamp < deadline) revert TooEarly(deadline, block.timestamp);

        if (address(this).balance >= threshold) {
            fundingRecipient.complete{ value: address(this).balance }();
        } else {
            openToWithdraw = true;
        }
    }

    /// Gửi ETH thẳng vào contract cũng được tính là góp tiền.
    receive() external payable {
        contribute();
    }

    ////////////////////////
    /// View Functions /////
    ////////////////////////

    function timeLeft() public view returns (uint256) {
        return block.timestamp >= deadline ? 0 : deadline - block.timestamp;
    }
}
