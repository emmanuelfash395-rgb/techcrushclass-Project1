// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract EventTicketNFT ERC721, ownable {

    import {ERC721} from "openzeppelin-contracts/contracts/token/ERC721.sol";
    import {Ownable} from "openzeppelin-contracs/contracts/access/Ownable.sol";
    import {Counters} from "openzeppelin-contracts/contracts/utils/Counters.sol";
    import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";


    Counters.Counter private _tokenIDs;

    uint256 public mintPriceEth;
    uint256 public mintPriceToken;

    uint2456 public maxSupply;
    uint256 public miaxPerWallet;

    IERC20  public paymetToken;

    mapping(addres => uint256) public walletMints;

    constructor{
        string memory _name,
        string memory _symbol,
        uint256 _mintPriceEth,
        uint256 _mintPriceToken,
        uint256 _maxSupply,
        uint256 _maxPerWallet,
        uint256 _paymentToken,

    }

    ERC721(name, _symbol) Ownable(msg.sender) {
        mintPriceEth = _mintPriceEth;
        mintPriceToekn = _mintPriceToken;

        maxSupply = maxSupply;
        maxPerWallet = _maxPerWallet;

        paymentToken = IERC20(_paymentToken);
    }

    function mintWithETH() external payable {
        require(msg.value == mintPriceEth, "Wrong ETH sent");
        _mintTicket(msg.sender);
    }

    function mintWithToken() external {
        require(paymentToken.transferFrom(
            msg.sender, address(this), mintPriceToken,

        ), "Token payment failed"

        );
        _mintTicket(msg.sender);

    }

    function _mintTicket(address to) internal {
        require(_tokenIDs.current() < maxSupply, "Sold out");

        require(walletMints[to] < maxPerWallet,
        "Wallet mint limit reached");

        walletMints[to]++;

        _tokenIDs.increment();

        uint256 newTokenID = _tokenIDs.current();

        _safeMint(to, newTokenID);


    }

    function withdrawETH() external onlyOwner3 {
        payable(owner()).transfer(address(this).balance);

    }

    function withdrawTokens() external OnlyOwner {
        uint256 balance = paymentToken.balanceOf(address(this));

        paymentToken.transfer(owner(), balance);
    }

    funtion  totalMinted() externa; view returns (uint256) {
        return _tokenIDs.current();
    }

}

// SPDX-License-Identifier: MIT;
pragma solidity ^0.8.30;

//Mock ERC20 Token

import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";

contract MockERC20 is ERC20 {
    constructor() ERC20("MockToken", "MIK") {
        _mint(msg.sender, 1000000 ether);
    }
}





// SPDX-License-Identifier: MIT;
pragma solidity ^0.8.30;

// Deployment Script

import "forge-std/Script.sol";
import {EventTocketNFT} from "..//src/EventTicketNFT.sol";
import {MockERC20} from "../src/MockERC20.sol";

contract DeployEventTicketNFT Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast (deployerPrivateKey);

        MockERC20 token = new MockERC20();

        EventTocketNFT nft = new EventTicketNFT (
            "Event Ticket"
            "ETIX",
            0.01 ether,
            100 ether,
            1000,
            3,
            address(token)
        );

        vm.stopBrodcast();
    }
}






// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

// Test File
import "forge-std/Test.sol";

import {EventTicketNFT} from "../src/EventTicketNFT.sol";
import {MockERC20} from "../src/MockERC20.sol";

contract EventTicketNFTTest is Test {
    EventTicketNFT nft;
    MockERC20 token;

    address user = address(1);

    function setUp() public {
        token = new MockERC20();

        nft = new EventTicketNFT(
            "Event Ticket",
            "ETIX",
            0.01 ether,
            100 ether,
            100,
            2,
            address(token)
        );

        vm.deal(user, 10 ether);

        token.transfer(user, 1000 ether);
    }

    function testMintWithETH() public {
        vm.prank(user);

        nft.mintWithETH{value: 0.01 ether}();

        assertEq(nft.balanceOf(user), 1);
    }

    function testMintWithToken() public {
        vm.startPrank(user);

        token.approve(address(nft), 100 ether);

        nft.mintWithToken();

        vm.stopPrank();

        assertEq(nft.balanceOf(user), 1);
    }

    function testWalletLimit() public {
        vm.startPrank(user);

        nft.mintWithETH{value: 0.01 ether}();

        nft.mintWithETH{value: 0.01 ether}();

        vm.expectRevert("Wallet mint limit reached");

        nft.mintWithETH{value: 0.01 ether}();

        vm.stopPrank();
    }

    function testIncorrectETHFails() public {
        vm.prank(user);

        vm.expectRevert("Incorrect ETH sent");

        nft.mintWithETH{value: 0.001 ether}();
    }
}


