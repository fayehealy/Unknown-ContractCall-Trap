// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TrapResponse {
    
    struct TrapAlert {
        string alertType;
        bytes4 unknownSelector;
        bytes suspiciousCalldata;
        uint256 timestamp;
    }
    
    TrapAlert[] public alerts;
    
    event TrapTriggered(
        string alertType,
        bytes4 indexed unknownSelector,
        bytes suspiciousCalldata,
        uint256 timestamp
    );
    
    constructor() {}
    
    function receiveResponse(bytes memory response) external {
        if (response.length > 0) {
            (string memory alertType, bytes4 selector, bytes memory callData, uint256 timestamp) = 
                abi.decode(response, (string, bytes4, bytes, uint256));
            
            uint256 actualTimestamp = timestamp == 0 ? block.timestamp : timestamp;
            
            alerts.push(TrapAlert({
                alertType: alertType,
                unknownSelector: selector,
                suspiciousCalldata: callData,
                timestamp: actualTimestamp
            }));
            
            emit TrapTriggered(alertType, selector, callData, actualTimestamp);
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
