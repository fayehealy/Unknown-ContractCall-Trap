// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "drosera-contracts/interfaces/ITrap.sol";

contract UnknownContractCallTrap is ITrap {
    address public immutable monitoredWallet;
    
    function _getKnownSelectors() internal pure returns (bytes4[] memory) {
        bytes4[] memory selectors = new bytes4[](8);
        selectors[0] = 0xa9059cbb;
        selectors[1] = 0x095ea7b3;
        selectors[2] = 0x23b872dd;
        selectors[3] = 0x70a08231;
        selectors[4] = 0xdd62ed3e;
        selectors[5] = 0x18160ddd;
        selectors[6] = 0x06fdde03;
        selectors[7] = 0x313ce567;
        return selectors;
    }
    
    constructor() {
        monitoredWallet = 0x1234567890AbcdEF1234567890aBcdef12345678;
    }
    
    function collect() external view override returns (bytes memory) {
        return abi.encode(_getKnownSelectors());
    }
    
    function shouldRespond(bytes[] calldata data) external pure override returns (bool, bytes memory) {
        if (data.length == 0) {
            return (false, "");
        }
        
        bytes4[] memory knownSelectors = _getKnownSelectors();
        
        for (uint256 i = 0; i < data.length; i++) {
            bytes calldata callData = data[i];
            
            if (callData.length < 4) {
                continue;
            }
            
            bytes4 selector = bytes4(callData[:4]);
            
            bool isKnown = false;
            for (uint256 j = 0; j < knownSelectors.length; j++) {
                if (selector == knownSelectors[j]) {
                    isKnown = true;
                    break;
                }
            }
            
            if (!isKnown) {
                bytes memory response = abi.encode(
                    "UNKNOWN_FUNCTION_CALL_DETECTED",
                    selector,
                    callData,
                    uint256(0)
                );
                return (true, response);
            }
        }
        
        return (false, "");
    }
}
