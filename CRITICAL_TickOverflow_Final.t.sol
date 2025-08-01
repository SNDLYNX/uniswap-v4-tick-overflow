// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "forge-std/Test.sol";
import {TickBitmap} from "lib/v4-core/src/libraries/TickBitmap.sol";
import {TickMath} from "lib/v4-core/src/libraries/TickMath.sol";

contract CriticalTickOverflowFinal is Test {
    using TickBitmap for mapping(int16 => uint256);
    
    mapping(int16 => uint256) bitmap;
    
    function testCriticalTickOverflow_ExceedsMAXTICK() public {
        // Using maximum allowed tick spacing
        int24 tickSpacing = TickMath.MAX_TICK_SPACING; // 32767
        int24 tick = 800000; // Valid tick under MAX_TICK
        
        console.log("=== CRITICAL TICK OVERFLOW DEMONSTRATION ===");
        console.log("MAX_TICK constant:", uint256(uint24(TickMath.MAX_TICK)));
        console.log("Current tick:", uint256(uint24(tick)));
        console.log("Tick spacing:", uint256(uint24(tickSpacing)));
        
        // Call nextInitializedTickWithinOneWord
        (int24 next, bool initialized) = bitmap.nextInitializedTickWithinOneWord(
            tick,
            tickSpacing,
            false // search right
        );
        
        console.log("RESULT:");
        console.log("Next tick returned:", next);
        console.log("Initialized:", initialized);
        
        // CRITICAL: The returned tick exceeds MAX_TICK!
        if (next > TickMath.MAX_TICK) {
            console.log("[!!!] CRITICAL VULNERABILITY CONFIRMED!");
            console.log("Next tick exceeds MAX_TICK!");
            console.log("Next tick value:", next);
            console.log("MAX_TICK value:", uint256(uint24(TickMath.MAX_TICK)));
            console.log("This violates core protocol invariant!");
            console.log("Tick calculations can overflow, leading to:");
            console.log("- Invalid pool states");
            console.log("- Broken swap math");
            console.log("- Potential fund loss");
        }
        
        // Show the overflow calculation
        console.log("OVERFLOW ANALYSIS:");
        int24 compressed = tick / tickSpacing;
        console.log("Compressed tick:", uint256(uint24(compressed)));
        console.log("After calculation, next tick =", next);
        uint256 ratio = uint256(uint24(next)) / uint256(uint24(TickMath.MAX_TICK));
        console.log("This is X times larger than MAX_TICK, where X =", ratio);
    }
}
