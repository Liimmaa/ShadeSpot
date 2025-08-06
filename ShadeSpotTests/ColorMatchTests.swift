import Testing
import Foundation
@testable import ShadeSpot

struct ColorMatchTests {
    
    // MARK: - ColorMatch Initialization Tests
    
    @Test func testColorMatchInitialization() async throws {
        let colorMatch = ColorMatch(
            primaryColor: "Red",
            confidence: 0.95,
            alternativeColors: ["Crimson", "Dark Red"],
            isHighConfidence: true
        )
        
        #expect(colorMatch.primaryColor == "Red")
        #expect(colorMatch.confidence == 0.95)
        #expect(colorMatch.alternativeColors == ["Crimson", "Dark Red"])
        #expect(colorMatch.isHighConfidence == true)
    }
    
    // MARK: - Confidence Description Tests
    
    @Test func testExcellentMatchDescription() async throws {
        let colorMatch = ColorMatch(
            primaryColor: "Blue",
            confidence: 0.95,
            alternativeColors: [],
            isHighConfidence: true
        )
        
        #expect(colorMatch.confidenceDescription == "Excellent match")
    }
    
    @Test func testGoodMatchDescription() async throws {
        let colorMatch = ColorMatch(
            primaryColor: "Green",
            confidence: 0.85,
            alternativeColors: ["Lime", "Forest Green"],
            isHighConfidence: true
        )
        
        #expect(colorMatch.confidenceDescription == "Good match")
    }
    
    @Test func testFairMatchDescription() async throws {
        let colorMatch = ColorMatch(
            primaryColor: "Purple",
            confidence: 0.65,
            alternativeColors: ["Violet", "Magenta", "Indigo"],
            isHighConfidence: false
        )
        
        #expect(colorMatch.confidenceDescription == "Fair match")
    }
    
    @Test func testBestAvailableMatchDescription() async throws {
        let colorMatch = ColorMatch(
            primaryColor: "Gray",
            confidence: 0.45,
            alternativeColors: ["Silver", "Light Gray", "Dark Gray"],
            isHighConfidence: false
        )
        
        #expect(colorMatch.confidenceDescription == "Best available match")
    }
    
    // MARK: - Confidence Boundary Tests
    
    @Test func testConfidenceBoundaries() async throws {
        // Test boundary at 0.9 (between Good and Excellent)
        let justBelowExcellent = ColorMatch(
            primaryColor: "Red",
            confidence: 0.89999,
            alternativeColors: [],
            isHighConfidence: true
        )
        #expect(justBelowExcellent.confidenceDescription == "Good match")
        
        let justAtExcellent = ColorMatch(
            primaryColor: "Red",
            confidence: 0.9,
            alternativeColors: [],
            isHighConfidence: true
        )
        #expect(justAtExcellent.confidenceDescription == "Excellent match")
        
        // Test boundary at 0.75 (between Fair and Good)
        let justBelowGood = ColorMatch(
            primaryColor: "Blue",
            confidence: 0.74999,
            alternativeColors: [],
            isHighConfidence: false
        )
        #expect(justBelowGood.confidenceDescription == "Fair match")
        
        let justAtGood = ColorMatch(
            primaryColor: "Blue",
            confidence: 0.75,
            alternativeColors: [],
            isHighConfidence: true
        )
        #expect(justAtGood.confidenceDescription == "Good match")
        
        // Test boundary at 0.6 (between Best Available and Fair)
        let justBelowFair = ColorMatch(
            primaryColor: "Green",
            confidence: 0.59999,
            alternativeColors: [],
            isHighConfidence: false
        )
        #expect(justBelowFair.confidenceDescription == "Best available match")
        
        let justAtFair = ColorMatch(
            primaryColor: "Green",
            confidence: 0.6,
            alternativeColors: [],
            isHighConfidence: false
        )
        #expect(justAtFair.confidenceDescription == "Fair match")
    }
    
    // MARK: - High Confidence Flag Tests
    
    @Test func testHighConfidenceFlag() async throws {
        // High confidence should be true for confidence > 0.75
        let highConfidenceMatch = ColorMatch(
            primaryColor: "Yellow",
            confidence: 0.85,
            alternativeColors: [],
            isHighConfidence: true
        )
        #expect(highConfidenceMatch.isHighConfidence == true)
        
        // Low confidence should be false for confidence <= 0.75
        let lowConfidenceMatch = ColorMatch(
            primaryColor: "Orange",
            confidence: 0.65,
            alternativeColors: ["Dark Orange", "Red-Orange"],
            isHighConfidence: false
        )
        #expect(lowConfidenceMatch.isHighConfidence == false)
    }
    
    // MARK: - Alternative Colors Tests
    
    @Test func testAlternativeColorsHandling() async throws {
        // Test with multiple alternatives
        let multipleAlternatives = ColorMatch(
            primaryColor: "Red",
            confidence: 0.70,
            alternativeColors: ["Crimson", "Dark Red", "Fire Brick", "Indian Red"],
            isHighConfidence: false
        )
        
        #expect(multipleAlternatives.alternativeColors.count == 4)
        #expect(multipleAlternatives.alternativeColors.contains("Crimson"))
        #expect(multipleAlternatives.alternativeColors.contains("Dark Red"))
        #expect(multipleAlternatives.alternativeColors.contains("Fire Brick"))
        #expect(multipleAlternatives.alternativeColors.contains("Indian Red"))
        
        // Test with no alternatives
        let noAlternatives = ColorMatch(
            primaryColor: "White",
            confidence: 0.98,
            alternativeColors: [],
            isHighConfidence: true
        )
        
        #expect(noAlternatives.alternativeColors.isEmpty)
        
        // Test with single alternative
        let singleAlternative = ColorMatch(
            primaryColor: "Navy",
            confidence: 0.72,
            alternativeColors: ["Dark Blue"],
            isHighConfidence: false
        )
        
        #expect(singleAlternative.alternativeColors.count == 1)
        #expect(singleAlternative.alternativeColors.first == "Dark Blue")
    }
    
    // MARK: - Edge Cases Tests
    
    @Test func testMinimumConfidence() async throws {
        let minimumConfidence = ColorMatch(
            primaryColor: "Unknown",
            confidence: 0.0,
            alternativeColors: ["Gray", "Silver", "Light Gray"],
            isHighConfidence: false
        )
        
        #expect(minimumConfidence.confidence == 0.0)
        #expect(minimumConfidence.confidenceDescription == "Best available match")
        #expect(minimumConfidence.isHighConfidence == false)
    }
    
    @Test func testMaximumConfidence() async throws {
        let maximumConfidence = ColorMatch(
            primaryColor: "Perfect Match",
            confidence: 1.0,
            alternativeColors: [],
            isHighConfidence: true
        )
        
        #expect(maximumConfidence.confidence == 1.0)
        #expect(maximumConfidence.confidenceDescription == "Excellent match")
        #expect(maximumConfidence.isHighConfidence == true)
    }
    
    @Test func testEmptyPrimaryColor() async throws {
        let emptyPrimary = ColorMatch(
            primaryColor: "",
            confidence: 0.5,
            alternativeColors: ["Red", "Blue"],
            isHighConfidence: false
        )
        
        #expect(emptyPrimary.primaryColor.isEmpty)
        #expect(emptyPrimary.confidenceDescription == "Best available match")
    }
    
    @Test func testLongAlternativesList() async throws {
        let manyAlternatives = ColorMatch(
            primaryColor: "Complex Color",
            confidence: 0.3,
            alternativeColors: [
                "Alt1", "Alt2", "Alt3", "Alt4", "Alt5", 
                "Alt6", "Alt7", "Alt8", "Alt9", "Alt10"
            ],
            isHighConfidence: false
        )
        
        #expect(manyAlternatives.alternativeColors.count == 10)
        #expect(manyAlternatives.confidenceDescription == "Best available match")
    }
    
    // MARK: - Consistency Tests
    
    @Test func testHighConfidenceFlagConsistency() async throws {
        // When confidence > 0.75, isHighConfidence should typically be true
        let shouldBeHighConfidence = ColorMatch(
            primaryColor: "Consistent Color",
            confidence: 0.85,
            alternativeColors: [],
            isHighConfidence: true
        )
        
        #expect(shouldBeHighConfidence.isHighConfidence == true)
        #expect(shouldBeHighConfidence.confidenceDescription == "Good match")
        
        // When confidence <= 0.75, isHighConfidence should typically be false
        let shouldBeLowConfidence = ColorMatch(
            primaryColor: "Inconsistent Color",
            confidence: 0.65,
            alternativeColors: ["Alt1", "Alt2"],
            isHighConfidence: false
        )
        
        #expect(shouldBeLowConfidence.isHighConfidence == false)
        #expect(shouldBeLowConfidence.confidenceDescription == "Fair match")
    }
    
    @Test func testConfidenceDescriptionConsistency() async throws {
        let testCases: [(confidence: Double, expectedDescription: String)] = [
            (0.99, "Excellent match"),
            (0.90, "Excellent match"),
            (0.89, "Good match"),
            (0.80, "Good match"),
            (0.75, "Good match"),
            (0.74, "Fair match"),
            (0.65, "Fair match"),
            (0.60, "Fair match"),
            (0.59, "Best available match"),
            (0.30, "Best available match"),
            (0.10, "Best available match"),
            (0.00, "Best available match")
        ]
        
        for testCase in testCases {
            let colorMatch = ColorMatch(
                primaryColor: "Test Color",
                confidence: testCase.confidence,
                alternativeColors: [],
                isHighConfidence: testCase.confidence > 0.75
            )
            
            #expect(colorMatch.confidenceDescription == testCase.expectedDescription, 
                   "Expected '\(testCase.expectedDescription)' for confidence \(testCase.confidence), but got '\(colorMatch.confidenceDescription)'")
        }
    }
    
    // MARK: - Real-World Integration Tests
    
    @Test func testRealWorldColorMatches() async throws {
        // Test with actual color database results
        let database = ColorDatabase.shared
        
        // Test perfect red match
        let redMatch = database.findClosestColors(red: 255, green: 0, blue: 0)
        #expect(redMatch.confidence > 0.9)
        #expect(redMatch.confidenceDescription == "Excellent match")
        #expect(redMatch.isHighConfidence == true)
        
        // Test imperfect but close match
        let nearRedMatch = database.findClosestColors(red: 240, green: 20, blue: 20)
        #expect(nearRedMatch.confidence > 0.7)
        #expect(nearRedMatch.confidenceDescription == "Good match" || nearRedMatch.confidenceDescription == "Excellent match")
        
        // Test distant match
        let distantMatch = database.findClosestColors(red: 123, green: 87, blue: 201)
        #expect(distantMatch.confidence < 0.8)
        #expect(distantMatch.alternativeColors.count > 0)
    }
}