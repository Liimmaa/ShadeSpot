import Testing
import SwiftUI
@testable import ShadeSpot

struct ColorInfoTests {
    
    // MARK: - ColorInfo Initialization Tests
    
    @Test func testColorInfoFromRedUIColor() async throws {
        let redUIColor = UIColor.red
        let colorInfo = ColorInfo(uiColor: redUIColor)
        
        #expect(colorInfo.name == "Red")
        #expect(colorInfo.hex == "#FF0000")
        #expect(colorInfo.rgb.red == 255)
        #expect(colorInfo.rgb.green == 0)
        #expect(colorInfo.rgb.blue == 0)
        #expect(colorInfo.colorMatch.isHighConfidence == true)
    }
    
    @Test func testColorInfoFromBlueUIColor() async throws {
        let blueUIColor = UIColor.blue
        let colorInfo = ColorInfo(uiColor: blueUIColor)
        
        #expect(colorInfo.name == "Blue")
        #expect(colorInfo.hex == "#0000FF")
        #expect(colorInfo.rgb.red == 0)
        #expect(colorInfo.rgb.green == 0)
        #expect(colorInfo.rgb.blue == 255)
        #expect(colorInfo.colorMatch.isHighConfidence == true)
    }
    
    @Test func testColorInfoFromGreenUIColor() async throws {
        let greenUIColor = UIColor.green
        let colorInfo = ColorInfo(uiColor: greenUIColor)
        
        // Note: UIColor.green is actually (0, 255, 0) which maps to "Green" or "Lime"
        #expect(colorInfo.hex == "#00FF00")
        #expect(colorInfo.rgb.red == 0)
        #expect(colorInfo.rgb.green == 255)
        #expect(colorInfo.rgb.blue == 0)
        #expect(colorInfo.name == "Green" || colorInfo.name == "Lime")
    }
    
    @Test func testColorInfoFromWhiteUIColor() async throws {
        let whiteUIColor = UIColor.white
        let colorInfo = ColorInfo(uiColor: whiteUIColor)
        
        #expect(colorInfo.name == "White")
        #expect(colorInfo.hex == "#FFFFFF")
        #expect(colorInfo.rgb.red == 255)
        #expect(colorInfo.rgb.green == 255)
        #expect(colorInfo.rgb.blue == 255)
    }
    
    @Test func testColorInfoFromBlackUIColor() async throws {
        let blackUIColor = UIColor.black
        let colorInfo = ColorInfo(uiColor: blackUIColor)
        
        #expect(colorInfo.name == "Black")
        #expect(colorInfo.hex == "#000000")
        #expect(colorInfo.rgb.red == 0)
        #expect(colorInfo.rgb.green == 0)
        #expect(colorInfo.rgb.blue == 0)
    }
    
    // MARK: - Custom Color Tests
    
    @Test func testColorInfoFromCustomUIColor() async throws {
        // Create a custom purple color
        let purpleUIColor = UIColor(red: 128/255.0, green: 0/255.0, blue: 128/255.0, alpha: 1.0)
        let colorInfo = ColorInfo(uiColor: purpleUIColor)
        
        #expect(colorInfo.hex == "#800080")
        #expect(colorInfo.rgb.red == 128)
        #expect(colorInfo.rgb.green == 0)
        #expect(colorInfo.rgb.blue == 128)
        #expect(colorInfo.name == "Purple")
    }
    
    @Test func testColorInfoFromOrangeUIColor() async throws {
        // Create an orange color
        let orangeUIColor = UIColor(red: 255/255.0, green: 165/255.0, blue: 0/255.0, alpha: 1.0)
        let colorInfo = ColorInfo(uiColor: orangeUIColor)
        
        #expect(colorInfo.hex == "#FFA500")
        #expect(colorInfo.rgb.red == 255)
        #expect(colorInfo.rgb.green == 165)
        #expect(colorInfo.rgb.blue == 0)
        #expect(colorInfo.name == "Orange")
    }
    
    // MARK: - RGB to Hex Conversion Tests
    
    @Test func testRGBToHexConversion() async throws {
        let testCases: [(r: Int, g: Int, b: Int, expectedHex: String)] = [
            (255, 0, 0, "#FF0000"),
            (0, 255, 0, "#00FF00"),
            (0, 0, 255, "#0000FF"),
            (255, 255, 255, "#FFFFFF"),
            (0, 0, 0, "#000000"),
            (128, 128, 128, "#808080"),
            (255, 165, 0, "#FFA500"),
            (220, 20, 60, "#DC143C"),
            (75, 0, 130, "#4B0082"),
            (255, 192, 203, "#FFC0CB")
        ]
        
        for testCase in testCases {
            let uiColor = UIColor(
                red: CGFloat(testCase.r) / 255.0,
                green: CGFloat(testCase.g) / 255.0,
                blue: CGFloat(testCase.b) / 255.0,
                alpha: 1.0
            )
            let colorInfo = ColorInfo(uiColor: uiColor)
            
            #expect(colorInfo.hex == testCase.expectedHex, "Expected \(testCase.expectedHex) but got \(colorInfo.hex) for RGB(\(testCase.r), \(testCase.g), \(testCase.b))")
            #expect(colorInfo.rgb.red == testCase.r)
            #expect(colorInfo.rgb.green == testCase.g)
            #expect(colorInfo.rgb.blue == testCase.b)
        }
    }
    
    // MARK: - HSL Conversion Tests
    
    @Test func testRGBToHSLConversion() async throws {
        // Test red conversion
        let redUIColor = UIColor.red
        let redColorInfo = ColorInfo(uiColor: redUIColor)
        
        #expect(abs(redColorInfo.hsl.hue - 0.0) <= 1.0)
        #expect(redColorInfo.hsl.saturation > 0.9)
        #expect(redColorInfo.hsl.lightness > 0.4 && redColorInfo.hsl.lightness < 0.6)
        
        // Test white conversion (should have no saturation)
        let whiteUIColor = UIColor.white
        let whiteColorInfo = ColorInfo(uiColor: whiteUIColor)
        
        #expect(abs(whiteColorInfo.hsl.saturation - 0.0) <= 0.1)
        #expect(whiteColorInfo.hsl.lightness > 0.9)
        
        // Test black conversion
        let blackUIColor = UIColor.black
        let blackColorInfo = ColorInfo(uiColor: blackUIColor)
        
        #expect(abs(blackColorInfo.hsl.saturation - 0.0) <= 0.1)
        #expect(blackColorInfo.hsl.lightness < 0.1)
    }
    
    @Test func testHSLBoundaries() async throws {
        // Test that HSL values are within expected ranges
        let testColors = [
            UIColor.red, UIColor.green, UIColor.blue,
            UIColor.yellow, UIColor.cyan, UIColor.magenta,
            UIColor.white, UIColor.black, UIColor.gray
        ]
        
        for uiColor in testColors {
            let colorInfo = ColorInfo(uiColor: uiColor)
            
            // Hue should be 0-360
            #expect(colorInfo.hsl.hue >= 0.0 && colorInfo.hsl.hue <= 360.0)
            
            // Saturation should be 0-1
            #expect(colorInfo.hsl.saturation >= 0.0 && colorInfo.hsl.saturation <= 1.0)
            
            // Lightness should be 0-1
            #expect(colorInfo.hsl.lightness >= 0.0 && colorInfo.hsl.lightness <= 1.0)
        }
    }
    
    // MARK: - SwiftUI Color Conversion Tests
    
    @Test func testSwiftUIColorConversion() async throws {
        let redUIColor = UIColor.red
        let colorInfo = ColorInfo(uiColor: redUIColor)
        
        // The color property should be a valid SwiftUI Color
        #expect(colorInfo.color == Color(redUIColor))
    }
    
    // MARK: - ColorMatch Integration Tests
    
    @Test func testColorMatchIntegration() async throws {
        let purpleUIColor = UIColor(red: 128/255.0, green: 0/255.0, blue: 128/255.0, alpha: 1.0)
        let colorInfo = ColorInfo(uiColor: purpleUIColor)
        
        // Verify ColorMatch properties are accessible
        #expect(!colorInfo.colorMatch.primaryColor.isEmpty)
        #expect(colorInfo.colorMatch.confidence >= 0.0 && colorInfo.colorMatch.confidence <= 1.0)
        #expect(colorInfo.colorMatch.alternativeColors.count >= 0)
        #expect(!colorInfo.colorMatch.confidenceDescription.isEmpty)
        
        // Primary color from ColorMatch should match the name property
        #expect(colorInfo.name == colorInfo.colorMatch.primaryColor)
    }
    
    // MARK: - Edge Cases Tests
    
    @Test func testNearBlackColors() async throws {
        // Very dark but not pure black
        let nearBlackUIColor = UIColor(red: 0.01, green: 0.01, blue: 0.01, alpha: 1.0)
        let colorInfo = ColorInfo(uiColor: nearBlackUIColor)
        
        // Should map to black or a very dark color
        let nameContainsBlackOrDark = colorInfo.name.lowercased().contains("black") || 
                                     colorInfo.name.lowercased().contains("dark")
        #expect(nameContainsBlackOrDark)
        
        // RGB values should be very low
        #expect(colorInfo.rgb.red <= 5)
        #expect(colorInfo.rgb.green <= 5)
        #expect(colorInfo.rgb.blue <= 5)
    }
    
    @Test func testNearWhiteColors() async throws {
        // Very light but not pure white
        let nearWhiteUIColor = UIColor(red: 0.99, green: 0.99, blue: 0.99, alpha: 1.0)
        let colorInfo = ColorInfo(uiColor: nearWhiteUIColor)
        
        // Should map to white or a very light color
        let nameContainsWhiteOrLight = colorInfo.name.lowercased().contains("white") || 
                                      colorInfo.name.lowercased().contains("light") ||
                                      colorInfo.name.lowercased().contains("snow") ||
                                      colorInfo.name.lowercased().contains("ivory")
        #expect(nameContainsWhiteOrLight)
        
        // RGB values should be very high
        #expect(colorInfo.rgb.red >= 250)
        #expect(colorInfo.rgb.green >= 250)
        #expect(colorInfo.rgb.blue >= 250)
    }
    
    @Test func testTransparentColor() async throws {
        // Test with a transparent color
        let transparentRedUIColor = UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 0.5)
        let colorInfo = ColorInfo(uiColor: transparentRedUIColor)
        
        // Should still detect as red regardless of alpha
        #expect(colorInfo.name == "Red")
        #expect(colorInfo.hex == "#FF0000")
        #expect(colorInfo.rgb.red == 255)
        #expect(colorInfo.rgb.green == 0)
        #expect(colorInfo.rgb.blue == 0)
    }
    
    // MARK: - Performance Tests
    
    @Test func testColorInfoPerformance() async throws {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Create 100 ColorInfo objects
        for _ in 0..<100 {
            let red = CGFloat.random(in: 0...1)
            let green = CGFloat.random(in: 0...1)
            let blue = CGFloat.random(in: 0...1)
            
            let uiColor = UIColor(red: red, green: green, blue: blue, alpha: 1.0)
            let colorInfo = ColorInfo(uiColor: uiColor)
            
            // Verify all properties are computed
            #expect(!colorInfo.name.isEmpty)
            #expect(!colorInfo.hex.isEmpty)
            #expect(colorInfo.rgb.red >= 0 && colorInfo.rgb.red <= 255)
            #expect(colorInfo.rgb.green >= 0 && colorInfo.rgb.green <= 255)
            #expect(colorInfo.rgb.blue >= 0 && colorInfo.rgb.blue <= 255)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Should complete 100 ColorInfo creations in under 0.5 seconds
        #expect(executionTime < 0.5)
    }
}
