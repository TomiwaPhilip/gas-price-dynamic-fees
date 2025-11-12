// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Script, console} from "forge-std/Script.sol";
import {Hooks} from "v4-core/libraries/Hooks.sol";
import {IPoolManager} from "v4-core/interfaces/IPoolManager.sol";
import {HookMiner} from "v4-periphery/src/utils/HookMiner.sol";
import {DynamicFeesHook} from "../src/DynamicFeesHook.sol";

/// @notice Mines the address and deploys the DynamicFeesHook contract
contract DeployDynamicFeesHookScript is Script {
    address constant CREATE2_DEPLOYER = address(0x4e59b44847b379578588920cA78FbF26c0B4956C);

    function setUp() public {}

    function run() public {
        // Retrieve the PoolManager address from environment variable
        address poolManagerAddress = vm.envAddress("POOL_MANAGER_ADDRESS");
        IPoolManager poolManager = IPoolManager(poolManagerAddress);

        // hook contracts must have specific flags encoded in the address
        uint160 flags = uint160(
            Hooks.BEFORE_INITIALIZE_FLAG | Hooks.BEFORE_SWAP_FLAG | Hooks.AFTER_SWAP_FLAG
        );

        bytes memory constructorArgs = abi.encode(poolManager);

        // Mine a salt that will produce a hook address with the correct flags
        console.log("Mining for hook address with correct flags...");
        (address hookAddress, bytes32 salt) =
            HookMiner.find(CREATE2_DEPLOYER, flags, type(DynamicFeesHook).creationCode, constructorArgs);

        console.log("Hook address found:", hookAddress);
        console.log("Salt:", uint256(salt));

        // Deploy the hook using CREATE2
        vm.broadcast();
        DynamicFeesHook hook = new DynamicFeesHook{salt: salt}(poolManager);
        require(address(hook) == hookAddress, "DeployDynamicFeesHookScript: hook address mismatch");

        console.log("DynamicFeesHook deployed at:", address(hook));
        console.log("Moving average gas price:", hook.movingAverageGasPrice());
    }
}
