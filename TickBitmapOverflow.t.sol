// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "forge-std/Test.sol";
import {TickBitmap} from "lib/v4-core/src/libraries/TickBitmap.sol";
import {TickMath} from "lib/v4-core/src/libraries/TickMath.sol";

contract TickBitmapOverflowTest is Test {
    using TickBitmap for mapping(int16 => uint256);
    
    mapping(int16 => uint256) bitmap;
    
    function testTickBitmapOverflow() public {
        int24 tickSpacing = TickMath.MAX_TICK_SPACING; // 32767
        
        // This should cause overflow in the calculation
        int24 tick = 800000;
        
        console.log("MAX_TICK:", uint256(uint24(TickMath.MAX_TICK)));
        console.log("Testing tick:", uint256(uint24(tick)));
        console.log("TickSpacing:", uint256(uint24(tickSpacing)));
        
        // Get next tick
        (int24 next, bool initialized) = bitmap.nextInitializedTickWithinOneWord(
            tick,
            tickSpacing,
            false
        );
        
        console.log("Next tick returned:", next);
        
        // Check if next > MAX_TICK (overflow wrapped around)
        if (next > TickMath.MAX_TICK || next < 0) {
            console.log("CRITICAL: Next tick exceeds MAX_TICK!");
            console.log("This breaks tick invariants!");
        }
        
        // Calculate what the multiplication was
        int24 compressed = tick / tickSpacing;
        console.log("Compressed:", uint256(uint24(compressed)));
        console.log("Compressed * tickSpacing:", uint256(uint24(compressed * tickSpacing)));
    }
}
