// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Capped.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MarchToken is ERC20Capped, ERC20Burnable, ERC20Pausable, Ownable {
  constructor() 
  ERC20("March", "MARCH")
  ERC20Capped(10000 * 10 ** 18)
  Ownable(msg.sender) {
  }

  event Mint(address indexed to, uint256 indexed amount);
  event Burn(address indexed from, uint256 indexed value);
  
  function mint(address to, uint256 amount)public onlyOwner{
    _mint(to, amount);
    emit Mint(to, amount);
  }

  function burn(uint256 value) public override(ERC20Burnable){
    super.burn(value);
    emit Burn(msg.sender, value);
  }

  function pause() public onlyOwner{
    _pause();
  }
  function unpause() public onlyOwner{
    _unpause();
  }

  function _update(address from, address to, uint256 value)internal override(ERC20, ERC20Capped, ERC20Pausable){
    super._update(from, to, value);
  } 

  function withdrawToken(address _tokenContract, uint256 _amount)external onlyOwner{
    IERC20 tokenContract = IERC20(_tokenContract);
    require(tokenContract.balanceOf(address(this)) >= _amount, "MarchToken: Insufficient balance");
    // 校验转账结果，失败时回滚并提示
    bool transferSuccess = tokenContract.transfer(msg.sender, _amount);
    require(transferSuccess, "MarchToken: Token transfer failed");
  }

}
//上限：所有铸造（_mint）操作会被 ERC20Capped 的 _update 方法校验，若铸造后总供给超过上限，会直接回滚交易，杜绝超发。
//紧急暂停与恢复：仅合约所有者可调用 pause() 暂停所有转账 / 铸造 / 燃烧操作；仅所有者可调用 unpause() 恢复所有操作；暂停期间，任何涉及代币转移的操作（transfer、mint、burn 等）都会失败，适用于紧急风控场景（如发现漏洞时暂停交易）。
//所有者提取合约中其他 ERC20 代币：合约所有者可调用 withdrawToken 方法，将合约中持有的其他 ERC20 代币提取到自己的地址，防止误转代币被锁定在合约中。
//0x7c0F02Ed6574ceA37d26a5c37914928c7dE4E8BE