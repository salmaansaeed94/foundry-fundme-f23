// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;
    address USER = makeAddr("user");
    
    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, STARTING_BALANCE);

        console.log("Test contract address (address(this)):", address(this));
    console.log("FundMe owner (i_owner):", fundMe.getowner());
       // vm.prank(USER);
       //fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
    }

    function testMinimumDollarIsFive() public {
       // MINIMUM_USD = 5 * 10 ** 18;
       // console.log(number);
        assertEq(fundMe.MINIMUM_USD(),5e18);
    }
    function testOwnerIsMsgSender() public {
        // console.log(msg.sender);
        // console.log(fundMe.getowner);
        // console.log(address(this));
        assertEq(fundMe.getowner(),msg.sender);
        
    }

    function testPriceFeedVersionIsAccurate() public {
        uint256 version = fundMe.getVersion();
        console.log(version);
        assertEq(version,4);
    }
    // function testWithdraw() public {
    //     vm.deal(address(this),10 ether);
    //     fundMe.fund{value:1 ether}();
    //     console.log(address(fundMe).balance);
    //     fundMe.withdraw();
    //     console.log(address(fundMe).balance);
    // }


function testFundFailsWithoutEnoughETH() public {
    vm.expectRevert();
    fundMe.fund(); // 0.1 ETH
  }


function testFundUpdatesFundedDataStructure() public {
   vm.prank(USER); //Next Tx will be sent by this address/User
    fundMe.fund{value: SEND_VALUE}();
    uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
    assertEq(amountFunded, SEND_VALUE);
  }

  function testAddsFunderToArrayOfFunders() public {
    vm.prank(USER);
    fundMe.fund{value: SEND_VALUE}();
    address funder = fundMe.getFunder(0);
    assertEq(funder, USER);
  }

  function testOnlyOwnerCanWithdraw() public  {
   vm.prank(USER);
  //  console.log(USER); //Next Tx will be sent by this address/User
    fundMe.fund{value: SEND_VALUE}();
    // console.log(SEND_VALUE);
   
    //vm.prank(address(this));//Next Tx will be sent by this address/User
    vm.prank(USER);
     vm.expectRevert();
    // console.log(address(this)); 
    // console.log(USER);
    // console.log(fundMe.i_owner());
    // console.log(msg.sender);
    fundMe.withdraw();
  }

  function testWithdrawWithASingleFunder() public  {
    // Arrange
    vm.prank(USER);
    fundMe.fund{value: SEND_VALUE}();
    uint256 startingFundMeBalance = address(fundMe).balance;
    uint256 startingOwnerBalance = fundMe.getowner().balance;

    // Act
    vm.prank(fundMe.getowner());
    fundMe.withdraw();

    // Assert
    uint256 endingFundMeBalance = address(fundMe).balance;
    uint256 endingOwnerBalance = fundMe.getowner().balance;
    assertEq(endingFundMeBalance, 0);
    assertEq(
      startingFundMeBalance + startingOwnerBalance,
      endingOwnerBalance
    );
  }

  function testWithdrawFromMultipleFunders() public {
    // Arrange
    uint160 numberOfFunders = 10;
    uint160 startingFunderIndex = 1; // We will start from index 1 because index 0 is the owner

    for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
      // vm.prank changes the msg.sender of the next tx to the address we want
      // We need to cast i to an address first before we can use it in vm.prank
      address funder = address(i);
      // Give them some ETH to fund
      hoax(address(i), SEND_VALUE); //hoax is a combination of vm.prank + vm.deal
      // hoax does the same thing as the two lines below
      // vm.deal(address(i), SEND_VALUE);
      // vm.prank(address(i));
      // Fund the FundMe contract
      fundMe.fund{value: SEND_VALUE}();
    }
    uint256 startingFundMeBalance = address(fundMe).balance;
    uint256 startingOwnerBalance = fundMe.getowner().balance;

    // Act
    uint256 gasStart = gasleft();
    vm.txGasPrice(GAS_PRICE);

    vm.prank(fundMe.getowner());
    fundMe.withdraw();

    uint256 gasEnd = gasleft();
    uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
    console.log("Gas used:", gasUsed);
    // Assert
    uint256 endingFundMeBalance = address(fundMe).balance;
    uint256 endingOwnerBalance = fundMe.getowner().balance;
    assert(address(fundMe).balance == 0);
    assert(
      startingFundMeBalance + startingOwnerBalance == fundMe.getowner().balance
    );

    // Make sure the s_funders array is reset properly
    vm.expectRevert();
    fundMe.getFunder(0);

    for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
      assertEq(fundMe.getAddressToAmountFunded(address(i)), 0);
    }
  }

  function testCheaperWithdrawFromMultipleFunders() public {
    // Arrange
    uint160 numberOfFunders = 10;
    uint160 startingFunderIndex = 1; // We will start from index 1 because index 0 is the owner

    for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
      // vm.prank changes the msg.sender of the next tx to the address we want
      // We need to cast i to an address first before we can use it in vm.prank
      address funder = address(i);
      // Give them some ETH to fund
      hoax(address(i), SEND_VALUE); //hoax is a combination of vm.prank + vm.deal
      // hoax does the same thing as the two lines below
      // vm.deal(address(i), SEND_VALUE);
      // vm.prank(address(i));
      // Fund the FundMe contract
      fundMe.fund{value: SEND_VALUE}();
    }
    uint256 startingFundMeBalance = address(fundMe).balance;
    uint256 startingOwnerBalance = fundMe.getowner().balance;

    // Act
    uint256 gasStart = gasleft();
    vm.txGasPrice(GAS_PRICE);

    vm.prank(fundMe.getowner());
    fundMe.cheaperWithdraw();

    uint256 gasEnd = gasleft();
    uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
    console.log("Gas used:", gasUsed);
    // Assert
    uint256 endingFundMeBalance = address(fundMe).balance;
    uint256 endingOwnerBalance = fundMe.getowner().balance;
    assert(address(fundMe).balance == 0);
    assert(
      startingFundMeBalance + startingOwnerBalance == fundMe.getowner().balance
    );

    // Make sure the s_funders array is reset properly
    vm.expectRevert();
    fundMe.getFunder(0);

    for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
      assertEq(fundMe.getAddressToAmountFunded(address(i)), 0);
    }
  }
}