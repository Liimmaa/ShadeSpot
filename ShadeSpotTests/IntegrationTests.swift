import Testing
import SwiftUI
import AVFoundation
@testable import ShadeSpot

struct IntegrationTests {
    
    // MARK: - End-to-End Color Detection Tests
    
    @Test func testCompleteColorDetectionWorkflow() async throws {
        // Test the complete workflow from UIColor input to final ColorInfo output
        
        // 1. Start with a known color
        let inputColor = UIColor(red: 220/255.0, green: 20/255.0, blue: 60/255.0, alpha: 1.0) // Crimson
        
        // 2. Create ColorInfo (this internally uses ColorDatabase)
        let colorInfo = ColorInfo(uiColor: inputColor)
        
        // 3. Verify all components work together correctly
        #expect(colorInfo.name == "Crimson")
        #expect(colorInfo.hex == "#DC143C")
        #expect(colorInfo.rgb.red == 220)
        #expect(colorInfo.rgb.green == 20)
        #expect(colorInfo.rgb.blue == 60)
        
        // 4. Verify ColorMatch integration
        #expect(colorInfo.colorMatch.primaryColor == "Crimson")
        #expect(colorInfo.colorMatch.confidence > 0.85)
        #expect(colorInfo.colorMatch.isHighConfidence == true)
        #expect(colorInfo.colorMatch.confidenceDescription == "Excellent match" || colorInfo.colorMatch.confidenceDescription == "Good match")
        
        // 5. Verify name consistency
        #expect(colorInfo.name == colorInfo.colorMatch.primaryColor)
    }
    
    @Test func testLowConfidenceColorWorkflow() async throws {
        // Test workflow with a color that should result in low confidence
        
        // Create an unusual purple-brown color
        let unusualColor = UIColor(red: 87/255.0, green: 63/255.0, blue: 89/255.0, alpha: 1.0)
        let colorInfo = ColorInfo(uiColor: unusualColor)
        
        // Should still produce valid results but with lower confidence
        #expect(!colorInfo.name.isEmpty)
        #expect(colorInfo.hex == "#573F59")
        #expect(colorInfo.rgb.red == 87)
        #expect(colorInfo.rgb.green == 63)
        #expect(colorInfo.rgb.blue == 89)
        
        // Should have lower confidence and provide alternatives
        #expect(colorInfo.colorMatch.confidence < 0.8)
        #expect(colorInfo.colorMatch.isHighConfidence == false)
        #expect(colorInfo.colorMatch.alternativeColors.count > 0)
        
        // Confidence description should reflect uncertainty
        #expect(colorInfo.colorMatch.confidenceDescription == "Fair match" || 
               colorInfo.colorMatch.confidenceDescription == "Best available match")
    }
    
    // MARK: - Database-ColorInfo Integration Tests
    
    @Test func testDatabaseColorInfoConsistency() async throws {
        // Test that ColorInfo correctly uses ColorDatabase results
        
        let testColors: [(r: Int, g: Int, b: Int, expectedName: String)] = [
            (255, 0, 0, "Red"),
            (0, 255, 0, "Green"), // Note: might be "Lime" depending on database
            (0, 0, 255, "Blue"),
            (255, 255, 0, "Yellow"),
            (255, 0, 255, "Magenta"),
            (0, 255, 255, "Cyan"),
            (128, 0, 128, "Purple"),
            (255, 165, 0, "Orange")
        ]
        
        for testColor in testColors {
            let uiColor = UIColor(
                red: CGFloat(testColor.r) / 255.0,
                green: CGFloat(testColor.g) / 255.0,
                blue: CGFloat(testColor.b) / 255.0,
                alpha: 1.0
            )
            
            // Test direct database call
            let databaseResult = ColorDatabase.shared.findClosestColors(
                red: testColor.r, 
                green: testColor.g, 
                blue: testColor.b
            )
            
            // Test ColorInfo integration
            let colorInfo = ColorInfo(uiColor: uiColor)
            
            // Results should be consistent
            #expect(colorInfo.name == databaseResult.primaryColor)
            #expect(colorInfo.colorMatch.confidence == databaseResult.confidence)
            #expect(colorInfo.colorMatch.alternativeColors == databaseResult.alternativeColors)
            #expect(colorInfo.colorMatch.isHighConfidence == databaseResult.isHighConfidence)
            
            // For primary colors, expect high confidence and correct name
            if testColor.expectedName == "Green" {
                // Green might map to "Lime" in our database
                #expect(colorInfo.name == "Green" || colorInfo.name == "Lime")
            } else {
                #expect(colorInfo.name == testColor.expectedName)
            }
            #expect(colorInfo.colorMatch.confidence > 0.85)
        }
    }
    
    // MARK: - UI Integration Tests
    
    @Test func testColorDisplayCardIntegration() async throws {
        // Test that EnhancedColorDisplayCard can properly display ColorInfo
        
        let testColor = UIColor(red: 0.8, green: 0.2, blue: 0.6, alpha: 1.0)
        let colorInfo = ColorInfo(uiColor: testColor)
        
        // Verify ColorInfo has all required properties for UI display
        #expect(!colorInfo.name.isEmpty)
        #expect(!colorInfo.hex.isEmpty)
        #expect(colorInfo.hex.hasPrefix("#"))
        #expect(colorInfo.hex.count == 7)
        #expect(colorInfo.rgb.red >= 0 && colorInfo.rgb.red <= 255)
        #expect(colorInfo.rgb.green >= 0 && colorInfo.rgb.green <= 255)
        #expect(colorInfo.rgb.blue >= 0 && colorInfo.rgb.blue <= 255)
        
        // Verify ColorMatch has all required properties for UI display
        #expect(!colorInfo.colorMatch.primaryColor.isEmpty)
        #expect(colorInfo.colorMatch.confidence >= 0.0 && colorInfo.colorMatch.confidence <= 1.0)
        #expect(!colorInfo.colorMatch.confidenceDescription.isEmpty)
        
        // Test SwiftUI Color is properly initialized
        let swiftUIColor = colorInfo.color
        #expect(swiftUIColor == Color(testColor))
    }
    
    // MARK: - Boundary Integration Tests
    
    @Test func testColorBoundaryIntegration() async throws {
        // Test integration at RGB boundaries
        
        let boundaryColors = [
            (0, 0, 0),       // Pure black
            (255, 255, 255), // Pure white
            (255, 0, 0),     // Pure red
            (0, 255, 0),     // Pure green
            (0, 0, 255),     // Pure blue
            (128, 128, 128)  // Middle gray
        ]
        
        for (r, g, b) in boundaryColors {
            let uiColor = UIColor(
                red: CGFloat(r) / 255.0,
                green: CGFloat(g) / 255.0,
                blue: CGFloat(b) / 255.0,
                alpha: 1.0
            )
            
            let colorInfo = ColorInfo(uiColor: uiColor)
            
            // All boundary colors should have high confidence
            #expect(colorInfo.colorMatch.confidence > 0.85)
            #expect(colorInfo.colorMatch.isHighConfidence == true)
            
            // Verify RGB round-trip accuracy
            #expect(colorInfo.rgb.red == r)
            #expect(colorInfo.rgb.green == g)
            #expect(colorInfo.rgb.blue == b)
            
            // Verify hex conversion accuracy
            let expectedHex = String(format: "#%02X%02X%02X", r, g, b)
            #expect(colorInfo.hex == expectedHex)
        }
    }
    
    // MARK: - Performance Integration Tests
    
    @Test func testEndToEndPerformance() async throws {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Test performance of complete workflow for many colors
        for _ in 0..<50 {
            let red = CGFloat.random(in: 0...1)
            let green = CGFloat.random(in: 0...1)
            let blue = CGFloat.random(in: 0...1)
            
            let uiColor = UIColor(red: red, green: green, blue: blue, alpha: 1.0)
            let colorInfo = ColorInfo(uiColor: uiColor)
            
            // Verify complete object is created correctly
            #expect(!colorInfo.name.isEmpty)
            #expect(!colorInfo.hex.isEmpty)
            #expect(colorInfo.rgb.red >= 0 && colorInfo.rgb.red <= 255)
            #expect(colorInfo.colorMatch.confidence >= 0.0 && colorInfo.colorMatch.confidence <= 1.0)
            #expect(!colorInfo.colorMatch.confidenceDescription.isEmpty)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Complete workflow should be fast enough for real-time use
        #expect(executionTime < 1.0) // 50 complete color detections in under 1 second
    }
    
    // MARK: - Error Handling Integration Tests
    
    @Test func testRobustErrorHandling() async throws {
        // Test that the system handles edge cases gracefully
        
        // Test with extreme colors
        let extremeColors = [
            UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.0), // Transparent black
            UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.1), // Nearly transparent white
            UIColor(red: 0.001, green: 0.999, blue: 0.5, alpha: 1.0), // Extreme green
        ]
        
        for extremeColor in extremeColors {
            let colorInfo = ColorInfo(uiColor: extremeColor)
            
            // Should still produce valid results
            #expect(!colorInfo.name.isEmpty)
            #expect(!colorInfo.hex.isEmpty)
            #expect(colorInfo.hex.hasPrefix("#"))
            #expect(colorInfo.rgb.red >= 0 && colorInfo.rgb.red <= 255)
            #expect(colorInfo.rgb.green >= 0 && colorInfo.rgb.green <= 255)
            #expect(colorInfo.rgb.blue >= 0 && colorInfo.rgb.blue <= 255)
            #expect(colorInfo.colorMatch.confidence >= 0.0 && colorInfo.colorMatch.confidence <= 1.0)
        }
    }
    
    // MARK: - Real-World Scenario Tests
    
    @Test func testRealWorldColorScenarios() async throws {
        // Test colors that users might actually encounter
        
        let realWorldColors: [(name: String, r: Int, g: Int, b: Int)] = [
            ("Skin tone", 241, 194, 125),
            ("Grass green", 34, 139, 34),
            ("Sky blue", 135, 206, 235),
            ("Sunset orange", 255, 94, 77),
            ("Coffee brown", 111, 78, 55),
            ("Lavender", 230, 230, 250),
            ("Coral pink", 255, 127, 80),
            ("Forest green", 34, 139, 34),
            ("Denim blue", 21, 96, 189),
            ("Brick red", 178, 34, 34)
        ]
        
        for colorData in realWorldColors {
            let uiColor = UIColor(
                red: CGFloat(colorData.r) / 255.0,
                green: CGFloat(colorData.g) / 255.0,
                blue: CGFloat(colorData.b) / 255.0,
                alpha: 1.0
            )
            
            let colorInfo = ColorInfo(uiColor: uiColor)
            
            // Should produce reasonable results
            #expect(!colorInfo.name.isEmpty)
            #expect(colorInfo.colorMatch.confidence > 0.3) // At least some confidence
            #expect(colorInfo.hex == String(format: "#%02X%02X%02X", colorData.r, colorData.g, colorData.b))
            
            // Color name should be related to the expected color family
            let colorName = colorInfo.name.lowercased()
            let expectedFamily = colorData.name.lowercased()
            
            // For some colors, check if the detected name is in the right family
            if expectedFamily.contains("green") {
                let isGreenFamily = colorName.contains("green") || colorName.contains("lime") || 
                                   colorName.contains("forest") || colorName.contains("olive")
                #expect(isGreenFamily || colorInfo.colorMatch.confidence < 0.6) // Either correct family or low confidence
            }
            
            if expectedFamily.contains("blue") {
                let isBlueFamily = colorName.contains("blue") || colorName.contains("navy") || 
                                  colorName.contains("cyan") || colorName.contains("sky")
                #expect(isBlueFamily || colorInfo.colorMatch.confidence < 0.6)
            }
        }
    }
    
    // MARK: - Consistency Tests
    
    @Test func testConsistentResultsAcrossMultipleCalls() async throws {
        // Test that the same input always produces the same output
        
        let testColor = UIColor(red: 0.7, green: 0.3, blue: 0.9, alpha: 1.0)
        
        // Create multiple ColorInfo objects from the same input
        let results = (0..<10).map { _ in ColorInfo(uiColor: testColor) }
        
        // All results should be identical
        let firstResult = results[0]
        for result in results {
            #expect(result.name == firstResult.name)
            #expect(result.hex == firstResult.hex)
            #expect(result.rgb.red == firstResult.rgb.red)
            #expect(result.rgb.green == firstResult.rgb.green)
            #expect(result.rgb.blue == firstResult.rgb.blue)
            #expect(result.colorMatch.confidence == firstResult.colorMatch.confidence)
            #expect(result.colorMatch.primaryColor == firstResult.colorMatch.primaryColor)
            #expect(result.colorMatch.alternativeColors == firstResult.colorMatch.alternativeColors)
            #expect(result.colorMatch.isHighConfidence == firstResult.colorMatch.isHighConfidence)
        }
    }
}