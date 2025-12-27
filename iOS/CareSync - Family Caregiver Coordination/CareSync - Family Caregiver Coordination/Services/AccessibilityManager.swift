//
//  AccessibilityManager.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import Foundation
import SwiftUI
import Combine

/// Manages accessibility settings for the app
@MainActor
class AccessibilityManager: ObservableObject {
    static let shared = AccessibilityManager()
    
    @AppStorage("useLargeText") var useLargeText: Bool = false
    @AppStorage("reduceMotion") var reduceMotion: Bool = false
    @AppStorage("highContrast") var highContrast: Bool = false
    
    // Dynamic Type size multiplier
    var textSizeMultiplier: CGFloat {
        useLargeText ? 1.2 : 1.0
    }
    
    // Animation settings
    var animationDuration: Double {
        reduceMotion ? 0.0 : 0.3
    }
    
    var shouldAnimate: Bool {
        !reduceMotion
    }
}

// MARK: - Accessibility Settings View

struct AccessibilitySettingsView: View {
    @EnvironmentObject var accessibilityManager: AccessibilityManager
    
    var body: some View {
        Form {
            Section {
                Toggle("Large Text", isOn: $accessibilityManager.useLargeText)
                
                if accessibilityManager.useLargeText {
                    Text("Text will be 20% larger throughout the app")
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
            } header: {
                Text("Text Size")
            }
            
            Section {
                Toggle("Reduce Motion", isOn: $accessibilityManager.reduceMotion)
                
                Text("Minimizes animations and motion effects")
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
            } header: {
                Text("Motion")
            }
            
            Section {
                Toggle("High Contrast", isOn: $accessibilityManager.highContrast)
                
                Text("Increases color contrast for better visibility")
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
            } header: {
                Text("Display")
            }
            
            Section {
                HStack {
                    Text("Aa")
                        .font(.title3)
                    Spacer()
                    Text("Sample Text")
                        .font(.system(size: 17 * accessibilityManager.textSizeMultiplier))
                }
            } header: {
                Text("Preview")
            }
        }
        .navigationTitle("Accessibility")
    }
}

// MARK: - View Modifier for Accessibility

struct AccessibleTextModifier: ViewModifier {
    @EnvironmentObject var accessibilityManager: AccessibilityManager
    let baseSize: CGFloat
    
    func body(content: Content) -> some View {
        content
            .font(.system(size: baseSize * accessibilityManager.textSizeMultiplier))
    }
}

extension View {
    func accessibleText(size: CGFloat) -> some View {
        modifier(AccessibleTextModifier(baseSize: size))
    }
    
    func accessibleAnimation<V: Equatable>(_ value: V) -> some View {
        self.animation(
            AccessibilityManager.shared.shouldAnimate ? .easeInOut(duration: AccessibilityManager.shared.animationDuration) : nil,
            value: value
        )
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        AccessibilitySettingsView()
            .environmentObject(AccessibilityManager.shared)
    }
}
