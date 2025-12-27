//
//  DesignSystem.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI

// MARK: - Color Palette
/// Calming blue-green palette designed for caregivers
/// Soft, medical-trust colors that reduce stress
extension Color {
    // Primary Colors
    static let csDeepBlue = Color(hex: "2C5F7C")
    static let csTeal = Color(hex: "4A90A4")
    static let csSoftGreen = Color(hex: "6BB5A2")
    static let csMint = Color(hex: "8ECFC0")
    static let csLightMint = Color(hex: "D4EDE8")
    
    // Semantic Colors
    static let csPrimary = Color.csDeepBlue
    static let csSecondary = Color.csTeal
    static let csAccent = Color.csSoftGreen
    
    // Status Colors
    static let csSuccess = Color(hex: "4CAF50")
    static let csWarning = Color(hex: "FF9800")
    static let csDanger = Color(hex: "E53935")
    static let csInfo = Color(hex: "2196F3")
    
    // Shift Status Colors
    static let csConfirmed = Color(hex: "4CAF50")
    static let csPending = Color(hex: "FFC107")
    static let csNeedsCoverage = Color(hex: "E53935")
    
    // Background Colors
    static let csBackground = Color(hex: "F8FAFA")
    static let csCardBackground = Color.white
    static let csSurfaceSecondary = Color(hex: "E8F4F2")
    
    // Text Colors
    static let csTextPrimary = Color(hex: "1A1A2E")
    static let csTextSecondary = Color(hex: "5A6978")
    static let csTextTertiary = Color(hex: "8E99A4")
    
    // Dark Mode Colors
    static let csDarkBackground = Color(hex: "0D1B2A")
    static let csDarkSurface = Color(hex: "1B263B")
    static let csDarkCard = Color(hex: "243447")
    
    // Caregiver Colors (for shift calendar)
    static let caregiverColors: [Color] = [
        Color(hex: "4A90A4"),  // Blue
        Color(hex: "6BB5A2"),  // Green
        Color(hex: "9B7EDE"),  // Purple
        Color(hex: "F4A261"),  // Orange
        Color(hex: "E76F51"),  // Coral
        Color(hex: "2EC4B6"),  // Teal
        Color(hex: "E9C46A"),  // Gold
        Color(hex: "F472B6"),  // Pink
    ]
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography
/// Large, readable fonts optimized for users aged 30-70
extension Font {
    // Display Fonts
    static let csDisplayLarge = Font.system(size: 34, weight: .bold, design: .rounded)
    static let csDisplayMedium = Font.system(size: 28, weight: .bold, design: .rounded)
    static let csDisplaySmall = Font.system(size: 24, weight: .semibold, design: .rounded)
    
    // Heading Fonts
    static let csHeadingLarge = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let csHeadingMedium = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let csHeadingSmall = Font.system(size: 18, weight: .medium, design: .rounded)
    
    // Body Fonts
    static let csBodyLarge = Font.system(size: 17, weight: .regular, design: .default)
    static let csBodyMedium = Font.system(size: 16, weight: .regular, design: .default)
    static let csBodySmall = Font.system(size: 15, weight: .regular, design: .default)
    
    // UI Fonts
    static let csButton = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let csCaption = Font.system(size: 13, weight: .medium, design: .default)
    static let csLabel = Font.system(size: 14, weight: .medium, design: .default)
    
    // Medication/Time Fonts
    static let csMedTime = Font.system(size: 16, weight: .bold, design: .monospaced)
    static let csVitalValue = Font.system(size: 32, weight: .bold, design: .rounded)
}

// MARK: - Spacing
/// Consistent 8pt grid spacing system
enum CSSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
    static let xxxl: CGFloat = 64
}

// MARK: - Corner Radius
enum CSRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let xl: CGFloat = 20
    static let full: CGFloat = 100
}

// MARK: - Shadows
extension View {
    func csShadowLight() -> some View {
        self.shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    func csShadowMedium() -> some View {
        self.shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 8)
    }
    
    func csShadowStrong() -> some View {
        self.shadow(color: Color.black.opacity(0.12), radius: 24, x: 0, y: 12)
    }
}

// MARK: - Button Styles

/// Primary action button - large, prominent
struct CSPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.csButton)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: CSRadius.large)
                    .fill(isEnabled ? Color.csPrimary : Color.csTextTertiary)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Secondary action button - outlined
struct CSSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.csButton)
            .foregroundColor(.csPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: CSRadius.large)
                    .stroke(Color.csPrimary, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Emergency/SOS button - red, attention-grabbing
struct CSEmergencyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.csDisplaySmall)
            .foregroundColor(.white)
            .frame(width: 180, height: 180)
            .background(
                Circle()
                    .fill(Color.csDanger)
                    .shadow(color: Color.csDanger.opacity(0.4), radius: 12, x: 0, y: 6)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Small action button
struct CSSmallButtonStyle: ButtonStyle {
    var color: Color = .csPrimary
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.csLabel)
            .foregroundColor(.white)
            .padding(.horizontal, CSSpacing.md)
            .padding(.vertical, CSSpacing.xs)
            .background(
                RoundedRectangle(cornerRadius: CSRadius.small)
                    .fill(color)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Card Styles

struct CSCard<Content: View>: View {
    let content: Content
    var padding: CGFloat = CSSpacing.md
    
    init(padding: CGFloat = CSSpacing.md, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(Color.csCardBackground)
            .cornerRadius(CSRadius.large)
            .csShadowLight()
    }
}

/// Status indicator card with colored left border
struct CSStatusCard<Content: View>: View {
    let statusColor: Color
    let content: Content
    
    init(statusColor: Color, @ViewBuilder content: () -> Content) {
        self.statusColor = statusColor
        self.content = content()
    }
    
    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(statusColor)
                .frame(width: 4)
            
            content
                .padding(CSSpacing.md)
        }
        .background(Color.csCardBackground)
        .cornerRadius(CSRadius.medium)
        .csShadowLight()
    }
}

// MARK: - Input Fields

struct CSTextField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: CSSpacing.xs) {
            Text(title)
                .font(.csLabel)
                .foregroundColor(.csTextSecondary)
            
            TextField(placeholder, text: $text)
                .font(.csBodyLarge)
                .padding(CSSpacing.md)
                .background(Color.csSurfaceSecondary)
                .cornerRadius(CSRadius.medium)
                .keyboardType(keyboardType)
        }
    }
}

struct CSTextEditor: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var minHeight: CGFloat = 100
    
    var body: some View {
        VStack(alignment: .leading, spacing: CSSpacing.xs) {
            Text(title)
                .font(.csLabel)
                .foregroundColor(.csTextSecondary)
            
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextTertiary)
                        .padding(CSSpacing.md)
                }
                
                TextEditor(text: $text)
                    .font(.csBodyLarge)
                    .frame(minHeight: minHeight)
                    .padding(CSSpacing.xs)
                    .scrollContentBackground(.hidden)
            }
            .background(Color.csSurfaceSecondary)
            .cornerRadius(CSRadius.medium)
        }
    }
}

// MARK: - Selection Components

struct CSSelectionButton: View {
    let title: String
    let subtitle: String?
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    init(title: String, subtitle: String? = nil, icon: String, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: CSSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .white : .csPrimary)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(isSelected ? Color.csPrimary : Color.csSurfaceSecondary)
                    )
                
                VStack(alignment: .leading, spacing: CSSpacing.xxs) {
                    Text(title)
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.csCaption)
                            .foregroundColor(.csTextSecondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .csSuccess : .csTextTertiary)
            }
            .padding(CSSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: CSRadius.large)
                    .fill(Color.csCardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: CSRadius.large)
                            .stroke(isSelected ? Color.csPrimary : Color.clear, lineWidth: 2)
                    )
            )
            .csShadowLight()
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Progress Indicators

struct CSProgressBar: View {
    let progress: Double
    var color: Color = .csPrimary
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: CSRadius.full)
                    .fill(Color.csSurfaceSecondary)
                
                RoundedRectangle(cornerRadius: CSRadius.full)
                    .fill(color)
                    .frame(width: geometry.size.width * CGFloat(min(max(progress, 0), 1)))
            }
        }
        .frame(height: 8)
    }
}

struct CSStepIndicator: View {
    let totalSteps: Int
    let currentStep: Int
    
    var body: some View {
        HStack(spacing: CSSpacing.xs) {
            ForEach(0..<totalSteps, id: \.self) { index in
                if index < currentStep {
                    Circle()
                        .fill(Color.csPrimary)
                        .frame(width: 10, height: 10)
                } else if index == currentStep {
                    Circle()
                        .fill(Color.csPrimary)
                        .frame(width: 12, height: 12)
                } else {
                    Circle()
                        .fill(Color.csTextTertiary.opacity(0.3))
                        .frame(width: 10, height: 10)
                }
            }
        }
    }
}

// MARK: - Mood & Rating Components

struct CSMoodSelector: View {
    @Binding var selectedMood: Int
    
    private let moods: [(emoji: String, label: String)] = [
        ("😢", "Tough"),
        ("😕", "Not great"),
        ("😐", "Okay"),
        ("🙂", "Good"),
        ("😊", "Great")
    ]
    
    var body: some View {
        HStack(spacing: CSSpacing.sm) {
            ForEach(0..<moods.count, id: \.self) { index in
                Button {
                    selectedMood = index
                } label: {
                    VStack(spacing: CSSpacing.xxs) {
                        Text(moods[index].emoji)
                            .font(.system(size: selectedMood == index ? 36 : 28))
                        
                        Text(moods[index].label)
                            .font(.csCaption)
                            .foregroundColor(selectedMood == index ? .csPrimary : .csTextTertiary)
                    }
                    .padding(CSSpacing.xs)
                    .background(
                        RoundedRectangle(cornerRadius: CSRadius.medium)
                            .fill(selectedMood == index ? Color.csSurfaceSecondary : Color.clear)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

struct CSPainScale: View {
    @Binding var painLevel: Int
    
    var body: some View {
        VStack(spacing: CSSpacing.sm) {
            HStack {
                Text("Pain Level")
                    .font(.csLabel)
                    .foregroundColor(.csTextSecondary)
                
                Spacer()
                
                Text("\(painLevel)/10")
                    .font(.csHeadingMedium)
                    .foregroundColor(painColor)
            }
            
            Slider(value: Binding(
                get: { Double(painLevel) },
                set: { painLevel = Int($0) }
            ), in: 0...10, step: 1)
            .tint(painColor)
            
            HStack {
                Text("No pain")
                    .font(.csCaption)
                    .foregroundColor(.csTextTertiary)
                Spacer()
                Text("Severe")
                    .font(.csCaption)
                    .foregroundColor(.csTextTertiary)
            }
        }
    }
    
    private var painColor: Color {
        switch painLevel {
        case 0...3: return .csSuccess
        case 4...6: return .csWarning
        default: return .csDanger
        }
    }
}

// MARK: - Avatar Components

struct CSAvatar: View {
    let name: String
    var imageData: Data? = nil
    var size: CGFloat = 44
    var colorIndex: Int = 0
    
    var body: some View {
        if let imageData = imageData, let uiImage = UIImage(data: imageData) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle()
                    .fill(Color.caregiverColors[colorIndex % Color.caregiverColors.count])
                
                Text(initials)
                    .font(.system(size: size * 0.4, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }
            .frame(width: size, height: size)
        }
    }
    
    private var initials: String {
        let components = name.components(separatedBy: " ")
        let initials = components.compactMap { $0.first }.prefix(2)
        return String(initials).uppercased()
    }
}

// MARK: - Empty State

struct CSEmptyState: View {
    let icon: String
    let title: String
    let message: String
    var buttonTitle: String? = nil
    var buttonAction: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: CSSpacing.lg) {
            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundColor(.csTextTertiary)
            
            VStack(spacing: CSSpacing.xs) {
                Text(title)
                    .font(.csHeadingMedium)
                    .foregroundColor(.csTextPrimary)
                
                Text(message)
                    .font(.csBodyMedium)
                    .foregroundColor(.csTextSecondary)
                    .multilineTextAlignment(.center)
            }
            
            if let buttonTitle = buttonTitle, let action = buttonAction {
                Button(buttonTitle, action: action)
                    .buttonStyle(CSPrimaryButtonStyle())
                    .frame(width: 200)
            }
        }
        .padding(CSSpacing.xl)
    }
}

// MARK: - Loading State

struct CSLoadingView: View {
    var message: String = "Loading..."
    
    var body: some View {
        VStack(spacing: CSSpacing.md) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(.csPrimary)
            
            Text(message)
                .font(.csBodyMedium)
                .foregroundColor(.csTextSecondary)
        }
    }
}

// MARK: - View Extensions

extension View {
    func csBackground() -> some View {
        self
            .background(Color.csBackground)
    }
    
    func csNavigationBar(title: String) -> some View {
        self
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Preview

#Preview("Design System") {
    ScrollView {
        VStack(spacing: CSSpacing.xl) {
            // Colors
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("Colors")
                    .font(.csHeadingLarge)
                
                HStack(spacing: CSSpacing.sm) {
                    Circle().fill(Color.csDeepBlue).frame(width: 44)
                    Circle().fill(Color.csTeal).frame(width: 44)
                    Circle().fill(Color.csSoftGreen).frame(width: 44)
                    Circle().fill(Color.csMint).frame(width: 44)
                }
            }
            
            // Buttons
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("Buttons")
                    .font(.csHeadingLarge)
                
                Button("Primary Action") {}
                    .buttonStyle(CSPrimaryButtonStyle())
                
                Button("Secondary Action") {}
                    .buttonStyle(CSSecondaryButtonStyle())
            }
            
            // Cards
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("Cards")
                    .font(.csHeadingLarge)
                
                CSCard {
                    HStack {
                        CSAvatar(name: "Sarah Johnson", size: 56)
                        VStack(alignment: .leading) {
                            Text("Sarah Johnson")
                                .font(.csHeadingSmall)
                            Text("Primary Caregiver")
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                        }
                        Spacer()
                    }
                }
            }
            
            // Selection
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("Selection")
                    .font(.csHeadingLarge)
                
                CSSelectionButton(
                    title: "Moderate Care",
                    subtitle: "Meals, medication reminders, appointments",
                    icon: "heart.fill",
                    isSelected: true
                ) {}
            }
            
            // Mood & Pain
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("Mood & Pain")
                    .font(.csHeadingLarge)
                
                CSMoodSelector(selectedMood: .constant(3))
                
                CSPainScale(painLevel: .constant(4))
            }
        }
        .padding()
    }
    .csBackground()
}
