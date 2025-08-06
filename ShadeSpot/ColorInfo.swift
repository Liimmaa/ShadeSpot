/// File: ColorInfo.swift
/// Represents comprehensive information about a color, including UI representation, RGB/Hex/HSL values, and best-matching named color info.

import Foundation
import SwiftUI

/// Holds detailed information about a color, including its SwiftUI representation,
/// various color formats, and metadata about the closest named color match.
struct ColorInfo {
    /// The color as a SwiftUI Color for rendering in UI
    let color: Color

    /// The best-matching color name (e.g., "Salmon", "Blue")
    let name: String

    /// Hexadecimal string representation (e.g., "#DC143C")
    let hex: String

    /// RGB components as integers (range 0–255)
    let rgb: (red: Int, green: Int, blue: Int)

    /// HSL components for perceptual color description
    let hsl: (hue: Double, saturation: Double, lightness: Double)

    /// Closest named color and metadata (confidence, alternatives)
    let colorMatch: ColorMatch

    /**
     Initializes a ColorInfo from a UIColor, extracting all representations and metadata.
     - Converts the UIColor to SwiftUI Color
     - Extracts RGB and hex values
     - Looks up the closest named color and related info
     - Computes HSL representation
    */
    init(uiColor: UIColor) {
        // Convert UIColor to SwiftUI Color
        self.color = Color(uiColor)
        
        // Extract RGBA components from UIColor
        var red: CGFloat = 0
        var green: CGFloat = 0 
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        // Convert CGFloat components (0-1) to Int RGB (0-255)
        let r = Int(red * 255)
        let g = Int(green * 255)
        let b = Int(blue * 255)
        
        // Store RGB as integers
        self.rgb = (red: r, green: g, blue: b)
        
        // Create hex string from RGB values
        self.hex = String(format: "#%02X%02X%02X", r, g, b)
        
        // Find closest named color match
        self.colorMatch = ColorDatabase.shared.findClosestColors(red: r, green: g, blue: b)
        
        // Use the primary matched color name
        self.name = colorMatch.primaryColor
        
        // Compute HSL values from RGB components (normalized 0-1)
        self.hsl = ColorInfo.rgbToHsl(r: red, g: green, b: blue)
    }
    
    /// Converts RGB (CGFloat, 0–1) to HSL (hue 0–360, saturation and lightness 0–1)
    private static func rgbToHsl(r: CGFloat, g: CGFloat, b: CGFloat) -> (hue: Double, saturation: Double, lightness: Double) {
        // Find max and min RGB component values
        let max = Swift.max(r, g, b)
        let min = Swift.min(r, g, b)
        let diff = max - min
        
        // Calculate lightness as the average of max and min
        let lightness = (max + min) / 2
        
        // If all RGB components are equal, it is a shade of gray (no saturation or hue)
        if diff == 0 {
            return (0, 0, Double(lightness))
        }
        
        // Calculate saturation based on lightness and color difference
        let saturation = lightness > 0.5 ? diff / (2 - max - min) : diff / (max + min)
        
        // Calculate hue based on which RGB component is max
        var hue: CGFloat = 0
        if max == r {
            hue = (g - b) / diff + (g < b ? 6 : 0)
        } else if max == g {
            hue = (b - r) / diff + 2
        } else {
            hue = (r - g) / diff + 4
        }
        hue /= 6
        
        // Return hue in degrees (0-360), saturation and lightness as doubles
        return (Double(hue * 360), Double(saturation), Double(lightness))
    }
}
