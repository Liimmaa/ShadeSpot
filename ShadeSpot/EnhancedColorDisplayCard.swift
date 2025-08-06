import SwiftUI

// View displaying detailed color information with interactivity
struct EnhancedColorDisplayCard: View {
    // Holds the color and related metadata to display
    let colorInfo: ColorInfo
    
    // Tracks which item (hex or rgb) was recently copied, for UI feedback
    @State private var copiedItem: String?
    
    // Controls visibility of alternative similar colors section
    @State private var showingAlternatives = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Top section with color swatch and main info
            HStack {
                // Color preview rectangle
                Rectangle()
                    .fill(colorInfo.color)
                    .frame(width: 60, height: 60)
                    .cornerRadius(8)
                
                // Color name and confidence info
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        // Display the color name
                        Text(colorInfo.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        // Show help button if confidence is low
                        if !colorInfo.colorMatch.isHighConfidence {
                            Button(action: {
                                // Toggle display of alternative colors on tap
                                showingAlternatives.toggle()
                            }) {
                                Image(systemName: "questionmark.circle")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    
                    // Display confidence description with color coding
                    Text(colorInfo.colorMatch.confidenceDescription)
                        .font(.caption2)
                        .foregroundColor(colorInfo.colorMatch.isHighConfidence ? .green : .orange)
                    
                    // Advice text when confidence is low
                    if !colorInfo.colorMatch.isHighConfidence {
                        Text("Focus on RGB/HEX values")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
                
                Spacer()
                
                // Copy HEX button with feedback
                Button(action: {
                    // Copy HEX value to clipboard
                    UIPasteboard.general.string = colorInfo.hex
                    copiedItem = "hex"
                    // Reset copied state after delay to update UI
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        copiedItem = nil
                    }
                }) {
                    // Show checkmark if recently copied, else copy icon
                    Image(systemName: copiedItem == "hex" ? "checkmark" : "doc.on.doc")
                        .foregroundColor(.blue)
                }
            }
            
            // Section displaying alternative similar colors if toggled
            if showingAlternatives && !colorInfo.colorMatch.alternativeColors.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    // Label for alternatives
                    Text("Similar colors:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    // Horizontal scroll view listing alternative color names
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(colorInfo.colorMatch.alternativeColors, id: \.self) { altColor in
                                Text(altColor)
                                    .font(.caption2)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
                .transition(.opacity) // Animate appearance/disappearance
            }
            
            Divider()
            
            // Bottom row showing HEX and RGB values with copy buttons
            HStack {
                EnhancedColorValueRow(title: "HEX", value: colorInfo.hex, copyAction: {
                    // Copy HEX value and update state
                    UIPasteboard.general.string = colorInfo.hex
                    copiedItem = "hex"
                }, copied: copiedItem == "hex", emphasized: !colorInfo.colorMatch.isHighConfidence)
                
                Spacer()
                
                EnhancedColorValueRow(title: "RGB", value: "(\(colorInfo.rgb.red), \(colorInfo.rgb.green), \(colorInfo.rgb.blue))", copyAction: {
                    // Copy RGB values as string and update state
                    UIPasteboard.general.string = "\(colorInfo.rgb.red), \(colorInfo.rgb.green), \(colorInfo.rgb.blue)"
                    copiedItem = "rgb"
                }, copied: copiedItem == "rgb", emphasized: !colorInfo.colorMatch.isHighConfidence)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 10)
        // Animate showing/hiding of alternative colors section
        .animation(.easeInOut(duration: 0.3), value: showingAlternatives)
        // Reset copiedItem state automatically after delay
        .onChange(of: copiedItem) { _ in
            if copiedItem != nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    copiedItem = nil
                }
            }
        }
    }
}

// View representing a labeled color value with copy functionality
struct EnhancedColorValueRow: View {
    // Title label (e.g. "HEX" or "RGB")
    let title: String
    
    // String value to display and copy
    let value: String
    
    // Action to perform when copy button is tapped
    let copyAction: () -> Void
    
    // Indicates if this value was recently copied (to show feedback)
    let copied: Bool
    
    // If true, apply visual emphasis (e.g. when confidence is low)
    let emphasized: Bool
    
    // Explicit initializer with default for emphasized
    init(title: String, value: String, copyAction: @escaping () -> Void, copied: Bool, emphasized: Bool = false) {
        self.title = title
        self.value = value
        self.copyAction = copyAction
        self.copied = copied
        self.emphasized = emphasized
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Title label with conditional styling
            Text(title)
                .font(.caption)
                .foregroundColor(emphasized ? .blue : .secondary)
                .fontWeight(emphasized ? .semibold : .regular)
            
            // Button to copy value to clipboard
            Button(action: copyAction) {
                HStack {
                    // Display the value string
                    Text(value)
                        .font(.caption)
                        .foregroundColor(.primary)
                        .fontWeight(emphasized ? .semibold : .regular)
                    
                    // Icon changes based on copy status
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                        .font(.caption2)
                        .foregroundColor(.blue)
                }
            }
        }
        // Add padding and background when emphasized
        .padding(.vertical, emphasized ? 4 : 0)
        .padding(.horizontal, emphasized ? 8 : 0)
        .background(emphasized ? Color.blue.opacity(0.1) : Color.clear)
        .cornerRadius(6)
    }
}
