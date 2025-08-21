// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "drosera-contracts/interfaces/ITrap.sol";

contract UnknownContractCallTrap is ITrap {
    
    address public constant MONITORED_WALLET = 0x1234567890AbcdEF1234567890aBcdef12345678;
    
    constructor() {}
    
    function collect() external view override returns (bytes memory) {
        bytes4[] memory knownSelectors = new bytes4[](8);
        knownSelectors[0] = 0xa9059cbb;
        knownSelectors[1] = 0x095ea7b3;
        knownSelectors[2] = 0x23b872dd;
        knownSelectors[3] = 0x70a08231;
        knownSelectors[4] = 0xdd62ed3e;
        knownSelectors[5] = 0x18160ddd;
        knownSelectors[6] = 0x06fdde03;
        knownSelectors[7] = 0x313ce567;
        
        return abi.encode(knownSelectors);
    }
    
    function shouldRespond(bytes[] calldata data) external pure override returns (bool, bytes memory) {
        if (data.length == 0) {
            return (false, "");
        }
        
        bytes4[] memory knownSelectors = new bytes4[](8);
        knownSelectors[0] = 0xa9059cbb;
        knownSelectors[1] = 0x095ea7b3;
        knownSelectors[2] = 0x23b872dd;
        knownSelectors[3] = 0x70a08231;
        knownSelectors[4] = 0xdd62ed3e;
        knownSelectors[5] = 0x18160ddd;
        knownSelectors[6] = 0x06fdde03;
        knownSelectors[7] = 0x313ce567;
        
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
                    MONITORED_WALLET,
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