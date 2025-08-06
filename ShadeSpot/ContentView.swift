//
//  ContentView.swift
//  ShadeSpot
//
//  Created by Chioma Amanda Mmegwa  on 27/05/2025.
//

import SwiftUI

// ContentView is the main entry point for the ShadeSpot app's UI.
// It displays the camera feed, crosshair, detect button, and color info overlay.
struct ContentView: View {
    // Holds the currently detected color info, updated by CameraView.
    @State private var detectedColor: ColorInfo?
    // Tracks if color detection is in progress to manage UI state.
    @State private var isDetecting = false
    
    var body: some View {
        // GeometryReader enables adaptive layout based on screen size.
        GeometryReader { geometry in
            ZStack {
                // CameraView streams live camera input.
                // Passing bindings allows updates to color and detection state.
                CameraView(detectedColor: $detectedColor, isDetecting: $isDetecting)
                    .ignoresSafeArea()
                
                VStack {
                    Spacer()
                    
                    // Shows the color info card if a color has been detected.
                    if let colorInfo = detectedColor {
                        EnhancedColorDisplayCard(colorInfo: colorInfo)
                            .padding()
                            // Animates the card when it appears/disappears.
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    // DetectButton starts color detection.
                    // Disabled and shows spinner while detecting.
                    DetectButton(isDetecting: $isDetecting)
                        .padding(.bottom, 50)
                }
                
                // Crosshair overlay helps user align camera on target color.
                CrosshairView()
            }
        }
        // Applies smooth animation when detectedColor changes (card appears/disappears).
        .animation(.easeInOut(duration: 0.3), value: detectedColor != nil)
    }
}

// Draws a stylized crosshair at the view center for aiming.
struct CrosshairView: View {
    var body: some View {
        ZStack {
            // Outer white circle
            Circle()
                .stroke(Color.white, lineWidth: 2)
                .frame(width: 50, height: 50)
            
            // Inner black circle
            Circle()
                .stroke(Color.black, lineWidth: 1)
                .frame(width: 50, height: 50)
            
            // Small filled center dot with white overlay
            Circle()
                .fill(Color.clear)
                .frame(width: 4, height: 4)
                .overlay(
                    Circle()
                        .fill(Color.white)
                        .frame(width: 2, height: 2)
                )
        }
    }
}

// Custom button for triggering color detection.
// Shows a camera icon when idle and spinner when detecting.
struct DetectButton: View {
    // Binding allows parent view to control detection state.
    @Binding var isDetecting: Bool
    
    var body: some View {
        Button(action: {
            // Sets isDetecting to true when button is pressed.
            isDetecting = true
        }) {
            ZStack {
                // Outer filled circle background
                Circle()
                    .fill(Color.white)
                    .frame(width: 80, height: 80)
                    .shadow(radius: 5)
                
                // Inner stroked circle for border effect
                Circle()
                    .stroke(Color.gray, lineWidth: 2)
                    .frame(width: 70, height: 70)
                
                // Progress spinner appears when detecting, otherwise camera icon.
                if isDetecting {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                } else {
                    Image(systemName: "camera.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        }
        // Disables the button while detection is in progress.
        .disabled(isDetecting)
    }
}


// Shows a preview of ContentView in Xcode's preview window.
#Preview {
    ContentView()
}
