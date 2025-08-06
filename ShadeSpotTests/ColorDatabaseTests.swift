import Testing
import Foundation
@testable import ShadeSpot

struct ColorDatabaseTests {
    
    // MARK: - Basic Color Recognition Tests
    
    @Test func testExactColorMatches() async throws {
        let database = ColorDatabase.shared
        
        // Test exact red match
        let redMatch = database.findClosestColors(red: 255, green: 0, blue: 0)
        #expect(redMatch.primaryColor == "Red")
        #expect(redMatch.confidence > 0.95)
        #expect(redMatch.isHighConfidence == true)
        
        // Test exact blue match
        let blueMatch = database.findClosestColors(red: 0, green: 0, blue: 255)
        #expect(blueMatch.primaryColor == "Blue")
        #expect(blueMatch.confidence > 0.95)
        #expect(blueMatch.isHighConfidence == true)
        
        // Test exact white match
        let whiteMatch = database.findClosestColors(red: 255, green: 255, blue: 255)
        #expect(whiteMatch.primaryColor == "White")
        #expect(whiteMatch.confidence > 0.95)
        #expect(whiteMatch.isHighConfidence == true)
        
        // Test exact black match
        let blackMatch = database.findClosestColors(red: 0, green: 0, blue: 0)
        #expect(blackMatch.primaryColor == "Black")
        #expect(blackMatch.confidence > 0.95)
        #expect(blackMatch.isHighConfidence == true)
    }
    
    @Test func testCloseColorMatches() async throws {
        let database = ColorDatabase.shared
        
        // Test near-red (should still be high confidence)
        let nearRed = database.findClosestColors(red: 250, green: 5, blue: 5)
        #expect(nearRed.primaryColor == "Red")
        #expect(nearRed.confidence > 0.85)
        
        // Test near-blue
        let nearBlue = database.findClosestColors(red: 10, green: 10, blue: 245)
        #expect(nearBlue.primaryColor == "Blue")
        #expect(nearBlue.confidence > 0.85)
    }
    
    @Test func testSpecificNamedColors() async throws {
        let database = ColorDatabase.shared
        
        // Test Crimson (220, 20, 60)
        let crimsonMatch = database.findClosestColors(red: 220, green: 20, blue: 60)
        #expect(crimsonMatch.primaryColor == "Crimson")
        #expect(crimsonMatch.confidence > 0.90)
        
        // Test Navy (0, 0, 128)
        let navyMatch = database.findClosestColors(red: 0, green: 0, blue: 128)
        #expect(navyMatch.primaryColor == "Navy")
        #expect(navyMatch.confidence > 0.90)
        
        // Test Orange (255, 165, 0)
        let orangeMatch = database.findClosestColors(red: 255, green: 165, blue: 0)
        #expect(orangeMatch.primaryColor == "Orange")
        #expect(orangeMatch.confidence > 0.90)
    }
    
    // MARK: - Confidence Scoring Tests
    
    @Test func testConfidenceScoring() async throws {
        let database = ColorDatabase.shared
        
        // Exact match should have very high confidence
        let exactMatch = database.findClosestColors(red: 255, green: 0, blue: 0)
        #expect(exactMatch.confidence > 0.95)
        #expect(exactMatch.confidenceDescription == "Excellent match")
        
        // Close match should have good confidence
        let closeMatch = database.findClosestColors(red: 240, green: 10, blue: 10)
        #expect(closeMatch.confidence > 0.75)
        #expect(closeMatch.confidence < 0.95)
        
        // Distant colors should have lower confidence
        let distantMatch = database.findClosestColors(red: 128, green: 64, blue: 192)
        #expect(distantMatch.confidence < 0.75)
    }
    
    @Test func testConfidenceDescriptions() async throws {
        let database = ColorDatabase.shared
        
        // Test all confidence levels
        let highConfidence = database.findClosestColors(red: 255, green: 0, blue: 0)
        #expect(highConfidence.confidenceDescription == "Excellent match")
        
        // Create a color that should get "Good match"
        let goodMatch = database.findClosestColors(red: 230, green: 15, blue: 15)
        #expect(goodMatch.confidenceDescription == "Good match" || goodMatch.confidenceDescription == "Excellent match")
        
        // Create a color that should get lower confidence
        let fairMatch = database.findClosestColors(red: 100, green: 150, blue: 75)
        #expect(fairMatch.confidenceDescription == "Fair match" || fairMatch.confidenceDescription == "Best available match")
    }
    
    // MARK: - Alternative Colors Tests
    
    @Test func testAlternativeColors() async throws {
        let database = ColorDatabase.shared
        
        // Test that alternatives are provided
        let match = database.findClosestColors(red: 200, green: 50, blue: 50)
        
        // Should have alternatives
        #expect(match.alternativeColors.count > 0)
        #expect(match.alternativeColors.count <= 4)
        
        // Alternatives should be different from primary
        for alternative in match.alternativeColors {
            #expect(alternative != match.primaryColor)
        }
        
        // Should include related colors for reddish input
        let redishAlternatives = match.alternativeColors.joined(separator: " ").lowercased()
        let hasRedRelated = redishAlternatives.contains("red") || 
                           redishAlternatives.contains("crimson") || 
                           redishAlternatives.contains("coral")
        #expect(hasRedRelated)
    }
    
    // MARK: - Edge Cases Tests
    
    @Test func testGrayscaleColors() async throws {
        let database = ColorDatabase.shared
        
        // Test various grays
        let darkGray = database.findClosestColors(red: 64, green: 64, blue: 64)
        let grayName = darkGray.primaryColor.lowercased()
        #expect(grayName.contains("gray") || grayName.contains("grey") || grayName.contains("black"))
        
        let lightGray = database.findClosestColors(red: 192, green: 192, blue: 192)
        let lightGrayName = lightGray.primaryColor.lowercased()
        #expect(lightGrayName.contains("gray") || lightGrayName.contains("grey") || lightGrayName.contains("silver") || lightGrayName.contains("light"))
        
        // Test medium gray
        let mediumGray = database.findClosestColors(red: 128, green: 128, blue: 128)
        #expect(mediumGray.primaryColor == "Gray")
    }
    
    @Test func testBoundaryValues() async throws {
        let database = ColorDatabase.shared
        
        // Test RGB boundaries
        let minValues = database.findClosestColors(red: 0, green: 0, blue: 0)
        #expect(minValues.primaryColor == "Black")
        
        let maxValues = database.findClosestColors(red: 255, green: 255, blue: 255)
        #expect(maxValues.primaryColor == "White")
        
        // Test mixed boundaries
        let redMax = database.findClosestColors(red: 255, green: 0, blue: 0)
        #expect(redMax.primaryColor == "Red")
        
        let greenMax = database.findClosestColors(red: 0, green: 255, blue: 0)
        #expect(greenMax.primaryColor == "Green" || greenMax.primaryColor == "Lime")
        
        let blueMax = database.findClosestColors(red: 0, green: 0, blue: 255)
        #expect(blueMax.primaryColor == "Blue")
    }
    
    // MARK: - Performance Tests
    
    @Test func testColorMatchingPerformance() async throws {
        let database = ColorDatabase.shared
        
        // Measure time for multiple color matches
        let startTime = CFAbsoluteTimeGetCurrent()
        
        for _ in 0..<100 {
            let red = Int.random(in: 0...255)
            let green = Int.random(in: 0...255)
            let blue = Int.random(in: 0...255)
            
            let match = database.findClosestColors(red: red, green: green, blue: blue)
            
            // Verify results are valid
            #expect(!match.primaryColor.isEmpty)
            #expect(match.confidence >= 0.0 && match.confidence <= 1.0)
            #expect(match.alternativeColors.count <= 4)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Should complete 100 matches in under 1 second
        #expect(executionTime < 1.0)
    }
    
    // MARK: - Color Database Integrity Tests
    
    @Test func testColorDatabaseIntegrity() async throws {
        let database = ColorDatabase.shared
        
        // Use reflection to access the colors array
        let mirror = Mirror(reflecting: database)
        var colorsArray: [ColorData]?
        
        for child in mirror.children {
            if child.label == "colors" {
                colorsArray = child.value as? [ColorData]
                break
            }
        }
        
        guard let colors = colorsArray else {
            Issue.record("Could not access colors array")
            return
        }
        
        // Verify we have a reasonable number of colors
        #expect(colors.count >= 100)
        
        // Verify all colors have valid data
        for color in colors {
            #expect(!color.name.isEmpty)
            #expect(color.r >= 0 && color.r <= 255)
            #expect(color.g >= 0 && color.g <= 255)
            #expect(color.b >= 0 && color.b <= 255)
            #expect(color.hex.hasPrefix("#"))
            #expect(color.hex.count == 7)
        }
        
        // Verify hex values match RGB values
        for color in colors {
            let expectedHex = String(format: "#%02X%02X%02X", color.r, color.g, color.b)
            #expect(color.hex.uppercased() == expectedHex.uppercased())
        }
    }
    
    @Test func testNoDuplicateColors() async throws {
        let database = ColorDatabase.shared
        
        let mirror = Mirror(reflecting: database)
        var colorsArray: [ColorData]?
        
        for child in mirror.children {
            if child.label == "colors" {
                colorsArray = child.value as? [ColorData]
                break
            }
        }
        
        guard let colors = colorsArray else {
            Issue.record("Could not access colors array")
            return
        }
        
        // Check for duplicate names
        let colorNames = colors.map { $0.name }
        let uniqueNames = Set(colorNames)
        #expect(colorNames.count == uniqueNames.count, "Found duplicate color names")
        
        // Check for duplicate RGB values
        let rgbValues = colors.map { "\($0.r),\($0.g),\($0.b)" }
        let uniqueRGB = Set(rgbValues)
        #expect(rgbValues.count == uniqueRGB.count, "Found duplicate RGB values")
    }
}