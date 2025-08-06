import Foundation

///  ColorDatabase is a singleton class designed to store a large palette of named colors and to efficiently find the closest named color for any supplied RGB (red, green, blue) values. Its primary purpose is to match arbitrary colors to a well-known color name, along with confidence estimates and alternatives

///  Represents the result of a color match: the primary color name, a confidence score, alternative close matches, and a high-confidence flag
struct ColorMatch {
    let primaryColor: String
    let confidence: Double
    let alternativeColors: [String]
    let isHighConfidence: Bool
    
    var confidenceDescription: String {
        if confidence > 0.9 {
            return "Excellent match"
        } else if confidence > 0.75 {
            return "Good match"
        } else if confidence > 0.6 {
            return "Fair match"
        } else {
            return "Best available match"
        }
    }
}

/// Represents a single color in the database by name, RGB values, and its hex string
struct ColorData {
    let name: String
    let r: Int
    let g: Int
    let b: Int
    let hex: String
}

class ColorDatabase {
    /// There is only one instance of ColorDatabase. Use ColorDatabase.shared to access it
    static let shared = ColorDatabase()

    ///  The database consists of a long array of ColorData values, each representing a named color and its RGB values
    private let colors: [ColorData] = [
        /// Reds
        ColorData(name: "Crimson", r: 220, g: 20, b: 60, hex: "#DC143C"),
        ColorData(name: "Dark Red", r: 139, g: 0, b: 0, hex: "#8B0000"),
        ColorData(name: "Fire Brick", r: 178, g: 34, b: 34, hex: "#B22222"),
        ColorData(name: "Indian Red", r: 205, g: 92, b: 92, hex: "#CD5C5C"),
        ColorData(name: "Light Coral", r: 240, g: 128, b: 128, hex: "#F08080"),
        ColorData(name: "Salmon", r: 250, g: 128, b: 114, hex: "#FA8072"),
        ColorData(name: "Dark Salmon", r: 233, g: 150, b: 122, hex: "#E9967A"),
        ColorData(name: "Light Salmon", r: 255, g: 160, b: 122, hex: "#FFA07A"),
        ColorData(name: "Red", r: 255, g: 0, b: 0, hex: "#FF0000"),
        ColorData(name: "Tomato", r: 255, g: 99, b: 71, hex: "#FF6347"),
        ColorData(name: "Orange Red", r: 255, g: 69, b: 0, hex: "#FF4500"),
        ColorData(name: "Coral", r: 255, g: 127, b: 80, hex: "#FF7F50"),
        ColorData(name: "Rosy Brown", r: 188, g: 143, b: 143, hex: "#BC8F8F"),
        
        /// Pinks
        ColorData(name: "Pink", r: 255, g: 192, b: 203, hex: "#FFC0CB"),
        ColorData(name: "Light Pink", r: 255, g: 182, b: 193, hex: "#FFB6C1"),
        ColorData(name: "Hot Pink", r: 255, g: 105, b: 180, hex: "#FF69B4"),
        ColorData(name: "Deep Pink", r: 255, g: 20, b: 147, hex: "#FF1493"),
        ColorData(name: "Medium Violet Red", r: 199, g: 21, b: 133, hex: "#C71585"),
        ColorData(name: "Pale Violet Red", r: 219, g: 112, b: 147, hex: "#DB7093"),
        ColorData(name: "Magenta", r: 255, g: 0, b: 255, hex: "#FF00FF"),
        ColorData(name: "Fuchsia", r: 255, g: 0, b: 255, hex: "#FF00FF"),
        ColorData(name: "Dark Magenta", r: 139, g: 0, b: 139, hex: "#8B008B"),
        
        /// Oranges
        ColorData(name: "Orange", r: 255, g: 165, b: 0, hex: "#FFA500"),
        ColorData(name: "Dark Orange", r: 255, g: 140, b: 0, hex: "#FF8C00"),
        ColorData(name: "Peach Puff", r: 255, g: 218, b: 185, hex: "#FFDAB9"),
        ColorData(name: "Papaya Whip", r: 255, g: 239, b: 213, hex: "#FFEFD5"),
        ColorData(name: "Moccasin", r: 255, g: 228, b: 181, hex: "#FFE4B5"),
        ColorData(name: "Bisque", r: 255, g: 228, b: 196, hex: "#FFE4C4"),
        ColorData(name: "Antique White", r: 250, g: 235, b: 215, hex: "#FAEBD7"),
        ColorData(name: "Blanched Almond", r: 255, g: 235, b: 205, hex: "#FFEBCD"),
        ColorData(name: "Sandy Brown", r: 244, g: 164, b: 96, hex: "#F4A460"),
        
        /// Yellows
        ColorData(name: "Yellow", r: 255, g: 255, b: 0, hex: "#FFFF00"),
        ColorData(name: "Light Yellow", r: 255, g: 255, b: 224, hex: "#FFFFE0"),
        ColorData(name: "Lemon Chiffon", r: 255, g: 250, b: 205, hex: "#FFFACD"),
        ColorData(name: "Light Goldenrod Yellow", r: 250, g: 250, b: 210, hex: "#FAFAD2"),
        ColorData(name: "Khaki", r: 240, g: 230, b: 140, hex: "#F0E68C"),
        ColorData(name: "Dark Khaki", r: 189, g: 183, b: 107, hex: "#BDB76B"),
        ColorData(name: "Gold", r: 255, g: 215, b: 0, hex: "#FFD700"),
        ColorData(name: "Cornsilk", r: 255, g: 248, b: 220, hex: "#FFF8DC"),
        ColorData(name: "Goldenrod", r: 218, g: 165, b: 32, hex: "#DAA520"),
        ColorData(name: "Dark Goldenrod", r: 184, g: 134, b: 11, hex: "#B8860B"),
        
        /// Greens
        ColorData(name: "Green", r: 0, g: 128, b: 0, hex: "#008000"),
        ColorData(name: "Dark Green", r: 0, g: 100, b: 0, hex: "#006400"),
        ColorData(name: "Forest Green", r: 34, g: 139, b: 34, hex: "#228B22"),
        ColorData(name: "Lime", r: 0, g: 255, b: 0, hex: "#00FF00"),
        ColorData(name: "Lime Green", r: 50, g: 205, b: 50, hex: "#32CD32"),
        ColorData(name: "Light Green", r: 144, g: 238, b: 144, hex: "#90EE90"),
        ColorData(name: "Pale Green", r: 152, g: 251, b: 152, hex: "#98FB98"),
        ColorData(name: "Dark Sea Green", r: 143, g: 188, b: 143, hex: "#8FBC8F"),
        ColorData(name: "Medium Spring Green", r: 0, g: 250, b: 154, hex: "#00FA9A"),
        ColorData(name: "Spring Green", r: 0, g: 255, b: 127, hex: "#00FF7F"),
        ColorData(name: "Sea Green", r: 46, g: 139, b: 87, hex: "#2E8B57"),
        ColorData(name: "Medium Sea Green", r: 60, g: 179, b: 113, hex: "#3CB371"),
        ColorData(name: "Light Sea Green", r: 32, g: 178, b: 170, hex: "#20B2AA"),
        ColorData(name: "Dark Slate Gray", r: 47, g: 79, b: 79, hex: "#2F4F4F"),
        ColorData(name: "Teal", r: 0, g: 128, b: 128, hex: "#008080"),
        ColorData(name: "Dark Cyan", r: 0, g: 139, b: 139, hex: "#008B8B"),
        ColorData(name: "Aqua", r: 0, g: 255, b: 255, hex: "#00FFFF"),
        ColorData(name: "Cyan", r: 0, g: 255, b: 255, hex: "#00FFFF"),
        ColorData(name: "Light Cyan", r: 224, g: 255, b: 255, hex: "#E0FFFF"),
        ColorData(name: "Dark Turquoise", r: 0, g: 206, b: 209, hex: "#00CED1"),
        ColorData(name: "Turquoise", r: 64, g: 224, b: 208, hex: "#40E0D0"),
        ColorData(name: "Medium Turquoise", r: 72, g: 209, b: 204, hex: "#48D1CC"),
        ColorData(name: "Pale Turquoise", r: 175, g: 238, b: 238, hex: "#AFEEEE"),
        ColorData(name: "Aqua Marine", r: 127, g: 255, b: 212, hex: "#7FFFD4"),
        ColorData(name: "Powder Blue", r: 176, g: 224, b: 230, hex: "#B0E0E6"),
        ColorData(name: "Cadet Blue", r: 95, g: 158, b: 160, hex: "#5F9EA0"),
        ColorData(name: "Steel Blue", r: 70, g: 130, b: 180, hex: "#4682B4"),
        ColorData(name: "Cornflower Blue", r: 100, g: 149, b: 237, hex: "#6495ED"),
        ColorData(name: "Deep Sky Blue", r: 0, g: 191, b: 255, hex: "#00BFFF"),
        ColorData(name: "Dodger Blue", r: 30, g: 144, b: 255, hex: "#1E90FF"),
        ColorData(name: "Light Blue", r: 173, g: 216, b: 230, hex: "#ADD8E6"),
        ColorData(name: "Sky Blue", r: 135, g: 206, b: 235, hex: "#87CEEB"),
        ColorData(name: "Light Sky Blue", r: 135, g: 206, b: 250, hex: "#87CEFA"),
        ColorData(name: "Midnight Blue", r: 25, g: 25, b: 112, hex: "#191970"),
        ColorData(name: "Navy", r: 0, g: 0, b: 128, hex: "#000080"),
        ColorData(name: "Dark Blue", r: 0, g: 0, b: 139, hex: "#00008B"),
        ColorData(name: "Medium Blue", r: 0, g: 0, b: 205, hex: "#0000CD"),
        ColorData(name: "Blue", r: 0, g: 0, b: 255, hex: "#0000FF"),
        ColorData(name: "Royal Blue", r: 65, g: 105, b: 225, hex: "#4169E1"),
        
        /// Blues
        ColorData(name: "Blue Violet", r: 138, g: 43, b: 226, hex: "#8A2BE2"),
        ColorData(name: "Indigo", r: 75, g: 0, b: 130, hex: "#4B0082"),
        ColorData(name: "Dark Slate Blue", r: 72, g: 61, b: 139, hex: "#483D8B"),
        ColorData(name: "Slate Blue", r: 106, g: 90, b: 205, hex: "#6A5ACD"),
        ColorData(name: "Medium Slate Blue", r: 123, g: 104, b: 238, hex: "#7B68EE"),
        ColorData(name: "Medium Purple", r: 147, g: 112, b: 219, hex: "#9370DB"),
        ColorData(name: "Dark Magenta", r: 139, g: 0, b: 139, hex: "#8B008B"),
        ColorData(name: "Dark Violet", r: 148, g: 0, b: 211, hex: "#9400D3"),
        ColorData(name: "Dark Orchid", r: 153, g: 50, b: 204, hex: "#9932CC"),
        ColorData(name: "Medium Orchid", r: 186, g: 85, b: 211, hex: "#BA55D3"),
        ColorData(name: "Purple", r: 128, g: 0, b: 128, hex: "#800080"),
        ColorData(name: "Thistle", r: 216, g: 191, b: 216, hex: "#D8BFD8"),
        ColorData(name: "Plum", r: 221, g: 160, b: 221, hex: "#DDA0DD"),
        ColorData(name: "Violet", r: 238, g: 130, b: 238, hex: "#EE82EE"),
        ColorData(name: "Orchid", r: 218, g: 112, b: 214, hex: "#DA70D6"),
        ColorData(name: "Medium Violet Red", r: 199, g: 21, b: 133, hex: "#C71585"),
        
        /// Browns
        ColorData(name: "Brown", r: 165, g: 42, b: 42, hex: "#A52A2A"),
        ColorData(name: "Saddle Brown", r: 139, g: 69, b: 19, hex: "#8B4513"),
        ColorData(name: "Sienna", r: 160, g: 82, b: 45, hex: "#A0522D"),
        ColorData(name: "Chocolate", r: 210, g: 105, b: 30, hex: "#D2691E"),
        ColorData(name: "Dark Goldenrod", r: 184, g: 134, b: 11, hex: "#B8860B"),
        ColorData(name: "Peru", r: 205, g: 133, b: 63, hex: "#CD853F"),
        ColorData(name: "Rosy Brown", r: 188, g: 143, b: 143, hex: "#BC8F8F"),
        ColorData(name: "Goldenrod", r: 218, g: 165, b: 32, hex: "#DAA520"),
        ColorData(name: "Sandy Brown", r: 244, g: 164, b: 96, hex: "#F4A460"),
        ColorData(name: "Tan", r: 210, g: 180, b: 140, hex: "#D2B48C"),
        ColorData(name: "Burlywood", r: 222, g: 184, b: 135, hex: "#DEB887"),
        ColorData(name: "Wheat", r: 245, g: 222, b: 179, hex: "#F5DEB3"),
        ColorData(name: "Navajo White", r: 255, g: 222, b: 173, hex: "#FFDEAD"),
        ColorData(name: "Bisque", r: 255, g: 228, b: 196, hex: "#FFE4C4"),
        
        /// Grays
        ColorData(name: "Black", r: 0, g: 0, b: 0, hex: "#000000"),
        ColorData(name: "Dim Gray", r: 105, g: 105, b: 105, hex: "#696969"),
        ColorData(name: "Gray", r: 128, g: 128, b: 128, hex: "#808080"),
        ColorData(name: "Dark Gray", r: 169, g: 169, b: 169, hex: "#A9A9A9"),
        ColorData(name: "Silver", r: 192, g: 192, b: 192, hex: "#C0C0C0"),
        ColorData(name: "Light Gray", r: 211, g: 211, b: 211, hex: "#D3D3D3"),
        ColorData(name: "Gainsboro", r: 220, g: 220, b: 220, hex: "#DCDCDC"),
        ColorData(name: "White Smoke", r: 245, g: 245, b: 245, hex: "#F5F5F5"),
        ColorData(name: "White", r: 255, g: 255, b: 255, hex: "#FFFFFF"),
        
        /// Additional named colors
        ColorData(name: "Alice Blue", r: 240, g: 248, b: 255, hex: "#F0F8FF"),
        ColorData(name: "Ghost White", r: 248, g: 248, b: 255, hex: "#F8F8FF"),
        ColorData(name: "Lavender", r: 230, g: 230, b: 250, hex: "#E6E6FA"),
        ColorData(name: "Lavender Blush", r: 255, g: 240, b: 245, hex: "#FFF0F5"),
        ColorData(name: "Misty Rose", r: 255, g: 228, b: 225, hex: "#FFE4E1"),
        ColorData(name: "Old Lace", r: 253, g: 245, b: 230, hex: "#FDF5E6"),
        ColorData(name: "Ivory", r: 255, g: 255, b: 240, hex: "#FFFFF0"),
        ColorData(name: "Honeydew", r: 240, g: 255, b: 240, hex: "#F0FFF0"),
        ColorData(name: "Mint Cream", r: 245, g: 255, b: 250, hex: "#F5FFFA"),
        ColorData(name: "Azure", r: 240, g: 255, b: 255, hex: "#F0FFFF"),
        ColorData(name: "Snow", r: 255, g: 250, b: 250, hex: "#FFFAFA"),
        ColorData(name: "Linen", r: 250, g: 240, b: 230, hex: "#FAF0E6"),
        ColorData(name: "Seashell", r: 255, g: 245, b: 238, hex: "#FFF5EE"),
        ColorData(name: "Beige", r: 245, g: 245, b: 220, hex: "#F5F5DC"),
        ColorData(name: "Floral White", r: 255, g: 250, b: 240, hex: "#FFFAF0"),
        ColorData(name: "Medium Aquamarine", r: 102, g: 205, b: 170, hex: "#66CDAA"),
        ColorData(name: "Dark Sea Green", r: 143, g: 188, b: 143, hex: "#8FBC8F"),
        ColorData(name: "Yellow Green", r: 154, g: 205, b: 50, hex: "#9ACD32"),
        ColorData(name: "Olive Drab", r: 107, g: 142, b: 35, hex: "#6B8E23"),
        ColorData(name: "Olive", r: 128, g: 128, b: 0, hex: "#808000"),
        ColorData(name: "Dark Olive Green", r: 85, g: 107, b: 47, hex: "#556B2F"),
        ColorData(name: "Maroon", r: 128, g: 0, b: 0, hex: "#800000"),
        
        /// Extended color palette
        ColorData(name: "Crimson Red", r: 153, g: 0, b: 0, hex: "#990000"),
        ColorData(name: "Burgundy", r: 128, g: 0, b: 32, hex: "#800020"),
        ColorData(name: "Wine", r: 114, g: 47, b: 55, hex: "#722F37"),
        ColorData(name: "Mahogany", r: 192, g: 64, b: 0, hex: "#C04000"),
        ColorData(name: "Rust", r: 183, g: 65, b: 14, hex: "#B7410E"),
        ColorData(name: "Copper", r: 184, g: 115, b: 51, hex: "#B87333"),
        ColorData(name: "Bronze", r: 205, g: 127, b: 50, hex: "#CD7F32"),
        ColorData(name: "Amber", r: 255, g: 191, b: 0, hex: "#FFBF00"),
        ColorData(name: "Mustard", r: 255, g: 219, b: 88, hex: "#FFDB58"),
        ColorData(name: "Lemon", r: 255, g: 247, b: 0, hex: "#FFF700"),
        ColorData(name: "Canary", r: 255, g: 255, b: 153, hex: "#FFFF99"),
        ColorData(name: "Chartreuse", r: 127, g: 255, b: 0, hex: "#7FFF00"),
        ColorData(name: "Mint", r: 62, g: 180, b: 137, hex: "#3EB489"),
        ColorData(name: "Jade", r: 0, g: 168, b: 107, hex: "#00A86B"),
        ColorData(name: "Emerald", r: 80, g: 200, b: 120, hex: "#50C878"),
        ColorData(name: "Sage", r: 158, g: 169, b: 129, hex: "#9EA981"),
        ColorData(name: "Moss", r: 173, g: 223, b: 173, hex: "#ADDFAD"),
        ColorData(name: "Pine", r: 1, g: 121, b: 111, hex: "#01796F"),
        ColorData(name: "Turquoise Blue", r: 0, g: 199, b: 140, hex: "#00C78C"),
        ColorData(name: "Peacock", r: 51, g: 161, b: 201, hex: "#33A1C9"),
        ColorData(name: "Cerulean", r: 0, g: 123, b: 167, hex: "#007BA7"),
        ColorData(name: "Sapphire", r: 15, g: 82, b: 186, hex: "#0F52BA"),
        ColorData(name: "Cobalt", r: 0, g: 71, b: 171, hex: "#0047AB"),
        ColorData(name: "Periwinkle", r: 204, g: 204, b: 255, hex: "#CCCCFF"),
        ColorData(name: "Lilac", r: 200, g: 162, b: 200, hex: "#C8A2C8"),
        ColorData(name: "Mauve", r: 224, g: 176, b: 255, hex: "#E0B0FF"),
        ColorData(name: "Amethyst", r: 153, g: 102, b: 204, hex: "#9966CC"),
        ColorData(name: "Rose", r: 255, g: 0, b: 127, hex: "#FF007F"),
        ColorData(name: "Blush", r: 255, g: 240, b: 245, hex: "#FFF0F5"),
        ColorData(name: "Peach", r: 255, g: 218, b: 185, hex: "#FFDAB9"),
        ColorData(name: "Apricot", r: 251, g: 206, b: 177, hex: "#FBCEB1"),
        ColorData(name: "Cream", r: 255, g: 253, b: 208, hex: "#FFFDD0"),
        ColorData(name: "Vanilla", r: 243, g: 229, b: 171, hex: "#F3E5AB"),
        ColorData(name: "Bone", r: 227, g: 218, b: 201, hex: "#E3DAC9"),
        ColorData(name: "Pearl", r: 234, g: 224, b: 200, hex: "#EAE0C8"),
        ColorData(name: "Platinum", r: 229, g: 228, b: 226, hex: "#E5E4E2"),
        ColorData(name: "Charcoal", r: 54, g: 69, b: 79, hex: "#36454F"),
        ColorData(name: "Slate", r: 112, g: 128, b: 144, hex: "#708090"),
        ColorData(name: "Ash", r: 178, g: 190, b: 181, hex: "#B2BEB5"),
        ColorData(name: "Stone", r: 145, g: 129, b: 81, hex: "#918151")
    ]
    
    private init() {}

    /// Purpose: Given an input color’s RGB components, finds the most similar named color and some good alternatives.
    /// How it works:
       /// Calculates a “distance” between the input color and each color in the database using a weighted Euclidean distance (accounting for human color perception).
       /// Sorts all colors by this distance.
       /// Selects the closest as "primary".
       /// Calculates a confidence score (closer = higher confidence).
       /// Picks several “alternative” colors that are reasonably close.
       /// Returns all this info packaged into a ColorMatch.
    func findClosestColors(red: Int, green: Int, blue: Int) -> ColorMatch {
        /// Calculate distances for all colors
        var colorDistances: [(color: ColorData, distance: Double)] = []
        
        for colorData in colors {
            /// Use weighted Euclidean distance for better color perception
            let redDiff = Double(red - colorData.r) * 0.3
            let greenDiff = Double(green - colorData.g) * 0.59
            let blueDiff = Double(blue - colorData.b) * 0.11
            
            let distance = sqrt(redDiff * redDiff + greenDiff * greenDiff + blueDiff * blueDiff)
            colorDistances.append((colorData, distance))
        }
        
        /// Sort by distance (closest first)
        colorDistances.sort { $0.distance < $1.distance }
        
        /// Get the closest color and alternatives
        let closestColor = colorDistances[0].color
        let minDistance = colorDistances[0].distance
        
        /// Calculate confidence (closer = higher confidence)
        let maxDistance = 255.0 * sqrt(0.3*0.3 + 0.59*0.59 + 0.11*0.11)
        let confidence = max(0, 1 - (minDistance / maxDistance))
        
        /// Get alternative colors (top 3-5 closest, excluding the primary)
        let alternatives = Array(colorDistances[1...min(4, colorDistances.count-1)])
            .filter { $0.distance < minDistance * 1.5 } // Only include reasonably close alternatives
            .map { $0.color.name }
        
        return ColorMatch(
            primaryColor: closestColor.name,
            confidence: confidence,
            alternativeColors: alternatives,
            isHighConfidence: confidence > 0.75
        )
    }

    /// Purpose: Generates a descriptive string (e.g., “Dark Red”, “Light Pink”) for a color based on its brightness and saturation.
    /// How it works:
       /// Calculates brightness and saturation.
       /// Prepends descriptors like "Dark", "Light", "Muted", etc., based on thresholds.
       /// For very low saturation, will use a grayscale description.
       /// Appends the base color name.
    private func describeColor(red: Int, green: Int, blue: Int, baseColor: String) -> String {
        let brightness = (red + green + blue) / 3
        let saturation = calculateSaturation(red: red, green: green, blue: blue)
        
        var description = ""
        
        /// Add brightness descriptor
        if brightness < 50 {
            description += "Dark "
        } else if brightness > 200 {
            description += "Light "
        } else if brightness > 150 {
            description += "Pale "
        }
        
        /// Add saturation descriptor
        if saturation < 0.2 {
            if brightness < 100 {
                return "Dark Gray"
            } else if brightness > 200 {
                return "Light Gray"
            } else {
                return "Gray"
            }
        } else if saturation < 0.4 {
            description += "Muted "
        } else if saturation > 0.8 {
            description += "Vibrant "
        }
        
        return description + baseColor
    }

    /// Purpose: Calculate the saturation (colorfulness) of an RGB triplet.
    /// How it works: Divides the difference between max and min RGB by max RGB, giving a value from 0 (gray) to 1 (fully saturated)
    private func calculateSaturation(red: Int, green: Int, blue: Int) -> Double {
        let r = Double(red) / 255.0
        let g = Double(green) / 255.0
        let b = Double(blue) / 255.0
        
        let max = Swift.max(r, g, b)
        let min = Swift.min(r, g, b)
        let diff = max - min
        
        if max == 0 {
            return 0
        }
        
        return diff / max
    }
}
