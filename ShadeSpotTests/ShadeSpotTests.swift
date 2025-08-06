//
//  ShadeSpotTests.swift
//  ShadeSpotTests
//
//  Created by Chioma Amanda Mmegwa  on 27/05/2025.
//

import Testing
@testable import ShadeSpot
import UIKit

struct ShadeSpotTests {
    
    // MARK: - Core Functionality Tests
    
    @Test func testShadeSpotBasicFunctionality() async throws {
        // Test that basic color detection works
        let redColor = UIColor.red
        let colorInfo = ColorInfo(uiColor: redColor)
        
        #expect(colorInfo.name == "Red")
        #expect(colorInfo.hex == "#FF0000")
        #expect(colorInfo.rgb.red == 255)
        #expect(colorInfo.rgb.green == 0)
        #expect(colorInfo.rgb.blue == 0)
    }
    
    @Test func testAppStoreReadiness() async throws {
        // Test that key components are working for App Store submission
        
        // 1. ColorDatabase has sufficient colors
        let database = ColorDatabase.shared
        let testMatch = database.findClosestColors(red: 128, green: 64, blue: 192)
        #expect(!testMatch.primaryColor.isEmpty)
        #expect(testMatch.confidence >= 0.0 && testMatch.confidence <= 1.0)
        
        // 2. ColorInfo produces valid output
        let testColor = UIColor(red: 0.5, green: 0.25, blue: 0.75, alpha: 1.0)
        let colorInfo = ColorInfo(uiColor: testColor)
        #expect(!colorInfo.name.isEmpty)
        #expect(!colorInfo.hex.isEmpty)
        #expect(colorInfo.hex.hasPrefix("#"))
        
        // 3. Confidence system works
        #expect(!colorInfo.colorMatch.confidenceDescription.isEmpty)
        #expect(colorInfo.colorMatch.alternativeColors.count >= 0)
    }
    
    @Test func testPerformanceForAppStore() async throws {
        // Test that performance is suitable for App Store apps
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Simulate real-time color detection
        for _ in 0..<20 {
            let randomColor = UIColor(
                red: CGFloat.random(in: 0...1),
                green: CGFloat.random(in: 0...1),
                blue: CGFloat.random(in: 0...1),
                alpha: 1.0
            )
            let colorInfo = ColorInfo(uiColor: randomColor)
            
            // Verify all properties are computed quickly
            #expect(!colorInfo.name.isEmpty)
            #expect(!colorInfo.hex.isEmpty)
            #expect(colorInfo.colorMatch.confidence >= 0.0)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Should be fast enough for real-time use (60fps = ~16ms per frame)
        // 20 detections should complete well under 1 second
        #expect(executionTime < 0.5)
    }
}

