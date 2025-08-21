// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TrapResponse {
    
    struct TrapAlert {
        string alertType;
        address monitoredWallet;
        bytes4 unknownSelector;
        bytes suspiciousCalldata;
        uint256 timestamp;
    }
    
    TrapAlert[] public alerts;
    
    event TrapTriggered(
        string alertType,
        address indexed monitoredWallet,
        bytes4 indexed unknownSelector,
        bytes suspiciousCalldata,
        uint256 timestamp
    );
    
    constructor() {}
    
    function receiveResponse(bytes memory response) external {
        if (response.length > 0) {
            (string memory alertType, address wallet, bytes4 selector, bytes memory callData, uint256 timestamp) = 
                abi.decode(response, (string, address, bytes4, bytes, uint256));
            
            uint256 actualTimestamp = timestamp == 0 ? block.timestamp : timestamp;
            
            alerts.push(TrapAlert({
                alertType: alertType,
                monitoredWallet: wallet,
                unknownSelector: selector,
                suspiciousCalldata: callData,
                timestamp: actualTimestamp
            }));
            
            emit TrapTriggered(alertType, wallet, selector, callData, actualTimestamp);
        }
    }
    
    function getAlertsCount() external view returns (uint256) {
        return alerts.length;
    }
    
    function getLatestAlert() external view returns (TrapAlert memory) {
        require(alerts.length > 0, "No alerts available");
        return alerts[alerts.length - 1];
    }
}