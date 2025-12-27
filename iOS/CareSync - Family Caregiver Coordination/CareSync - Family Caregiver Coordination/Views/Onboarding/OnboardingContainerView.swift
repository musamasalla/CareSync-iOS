//
//  OnboardingContainerView.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI

struct OnboardingContainerView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var dataManager: DataManager
    
    // Onboarding data
    @State private var recipientName = ""
    @State private var recipientAge = 75
    @State private var recipientRelationship = "Mom"
    @State private var recipientPhotoData: Data?
    @State private var careLocation = "Their home"
    @State private var careLevel = "Moderate care"
    @State private var conditions: [String] = []
    @State private var caregivers: [OnboardingCaregiver] = []
    @State private var currentUserName = ""
    @State private var currentUserRelationship = "Daughter"
    @State private var notificationPreferences = NotificationPrefs()
    
    var body: some View {
        ZStack {
            Color.csBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress indicator
                CSStepIndicator(totalSteps: 4, currentStep: appState.currentOnboardingStep)
                    .padding(.top, CSSpacing.lg)
                    .padding(.bottom, CSSpacing.md)
                
                // Content
                TabView(selection: $appState.currentOnboardingStep) {
                    // Screen 1: Care Recipient
                    CareRecipientSetupView(
                        name: $recipientName,
                        age: $recipientAge,
                        relationship: $recipientRelationship,
                        photoData: $recipientPhotoData,
                        careLocation: $careLocation,
                        onContinue: { appState.nextOnboardingStep() }
                    )
                    .tag(0)
                    
                    // Screen 2: Care Level
                    CareLevelView(
                        careLevel: $careLevel,
                        conditions: $conditions,
                        onContinue: { appState.nextOnboardingStep() },
                        onBack: { appState.previousOnboardingStep() }
                    )
                    .tag(1)
                    
                    // Screen 3: Care Circle
                    CareCircleSetupView(
                        currentUserName: $currentUserName,
                        currentUserRelationship: $currentUserRelationship,
                        caregivers: $caregivers,
                        recipientName: recipientName,
                        onContinue: { appState.nextOnboardingStep() },
                        onBack: { appState.previousOnboardingStep() }
                    )
                    .tag(2)
                    
                    // Screen 4: Notifications
                    NotificationPreferencesView(
                        preferences: $notificationPreferences,
                        onComplete: completeOnboarding,
                        onBack: { appState.previousOnboardingStep() }
                    )
                    .tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: appState.currentOnboardingStep)
            }
        }
    }
    
    private func completeOnboarding() {
        // Create care recipient
        let recipient = dataManager.createCareRecipient(
            name: recipientName.isEmpty ? "Mom" : recipientName,
            age: recipientAge,
            relationship: recipientRelationship,
            careLevel: careLevel,
            careLocation: careLocation,
            conditions: conditions.joined(separator: ","),
            photoData: recipientPhotoData
        )
        
        // Save recipient ID
        appState.currentCareRecipientId = recipient.id
        
        // Create current user as caregiver
        let currentUser = dataManager.createCaregiver(
            name: currentUserName.isEmpty ? "Me" : currentUserName,
            relationship: currentUserRelationship,
            role: "Primary caregiver",
            isCurrentUser: true,
            isPrimary: true,
            colorIndex: 0,
            careRecipient: recipient
        )
        
        appState.currentCaregiverId = currentUser.id
        
        // Create other caregivers
        for (index, caregiver) in caregivers.enumerated() {
            _ = dataManager.createCaregiver(
                name: caregiver.name,
                relationship: caregiver.relationship,
                role: caregiver.role,
                phone: caregiver.phone,
                email: caregiver.email,
                colorIndex: index + 1,
                careRecipient: recipient
            )
        }
        
        // Start trial
        appState.startTrial()
        
        // Complete onboarding
        appState.completeOnboarding()
    }
}

// MARK: - Onboarding Data Models

struct OnboardingCaregiver: Identifiable {
    let id = UUID()
    var name: String
    var relationship: String
    var phone: String
    var email: String
    var role: String
}

struct NotificationPrefs {
    var shiftReminders = true
    var medicationAlerts = true
    var emergencyNotifications = true
    var dailySummary = true
}

// MARK: - Screen 1: Care Recipient Setup

struct CareRecipientSetupView: View {
    @Binding var name: String
    @Binding var age: Int
    @Binding var relationship: String
    @Binding var photoData: Data?
    @Binding var careLocation: String
    let onContinue: () -> Void
    
    @State private var showingPhotoPicker = false
    
    private let relationships = ["Mom", "Dad", "Grandma", "Grandpa", "Spouse", "Parent", "Other"]
    private let locations = ["Their home", "My home", "Care facility", "Other"]
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.lg) {
                // Header
                VStack(spacing: CSSpacing.sm) {
                    Text("Who are you caring for?")
                        .font(.csDisplayMedium)
                        .foregroundColor(.csTextPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text("Tell us about the person you're helping care for")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, CSSpacing.lg)
                
                // Photo (optional)
                Button {
                    showingPhotoPicker = true
                } label: {
                    if let photoData = photoData, let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.csPrimary, lineWidth: 3))
                    } else {
                        ZStack {
                            Circle()
                                .fill(Color.csSurfaceSecondary)
                                .frame(width: 120, height: 120)
                            
                            VStack(spacing: CSSpacing.xs) {
                                Image(systemName: "camera.fill")
                                    .font(.title)
                                Text("Add Photo")
                                    .font(.csCaption)
                            }
                            .foregroundColor(.csTextSecondary)
                        }
                    }
                }
                .padding(.vertical, CSSpacing.md)
                
                // Name
                CSTextField(title: "Their name or nickname", text: $name, placeholder: "e.g., Mom, Dad, Grandma")
                
                // Relationship
                VStack(alignment: .leading, spacing: CSSpacing.xs) {
                    Text("Your relationship")
                        .font(.csLabel)
                        .foregroundColor(.csTextSecondary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: CSSpacing.sm) {
                            ForEach(relationships, id: \.self) { rel in
                                Button {
                                    relationship = rel
                                } label: {
                                    Text(rel)
                                        .font(.csBodyMedium)
                                        .foregroundColor(relationship == rel ? .white : .csTextPrimary)
                                        .padding(.horizontal, CSSpacing.md)
                                        .padding(.vertical, CSSpacing.sm)
                                        .background(
                                            RoundedRectangle(cornerRadius: CSRadius.medium)
                                                .fill(relationship == rel ? Color.csPrimary : Color.csSurfaceSecondary)
                                        )
                                }
                            }
                        }
                    }
                }
                
                // Age
                VStack(alignment: .leading, spacing: CSSpacing.xs) {
                    Text("Their age")
                        .font(.csLabel)
                        .foregroundColor(.csTextSecondary)
                    
                    HStack {
                        Button {
                            if age > 1 { age -= 1 }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.title)
                                .foregroundColor(.csPrimary)
                        }
                        
                        Text("\(age)")
                            .font(.csDisplaySmall)
                            .frame(width: 80)
                        
                        Button {
                            if age < 120 { age += 1 }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title)
                                .foregroundColor(.csPrimary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(CSSpacing.md)
                    .background(Color.csSurfaceSecondary)
                    .cornerRadius(CSRadius.medium)
                }
                
                // Care Location
                VStack(alignment: .leading, spacing: CSSpacing.xs) {
                    Text("Primary care location")
                        .font(.csLabel)
                        .foregroundColor(.csTextSecondary)
                    
                    ForEach(locations, id: \.self) { location in
                        Button {
                            careLocation = location
                        } label: {
                            HStack {
                                Image(systemName: careLocation == location ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(careLocation == location ? .csPrimary : .csTextTertiary)
                                
                                Text(location)
                                    .font(.csBodyLarge)
                                    .foregroundColor(.csTextPrimary)
                                
                                Spacer()
                            }
                            .padding(CSSpacing.md)
                            .background(Color.csSurfaceSecondary)
                            .cornerRadius(CSRadius.medium)
                        }
                    }
                }
                
                Spacer(minLength: CSSpacing.xxl)
                
                // Continue Button
                Button("Continue") {
                    onContinue()
                }
                .buttonStyle(CSPrimaryButtonStyle())
                .disabled(name.isEmpty)
            }
            .padding(CSSpacing.lg)
        }
    }
}

// MARK: - Screen 2: Care Level

struct CareLevelView: View {
    @Binding var careLevel: String
    @Binding var conditions: [String]
    let onContinue: () -> Void
    let onBack: () -> Void
    
    private let careLevels: [(level: String, description: String, icon: String)] = [
        ("Light support", "Check-ins, errands, companionship", "hand.wave.fill"),
        ("Moderate care", "Meals, medication reminders, appointments", "heart.fill"),
        ("Heavy care", "Daily ADLs - bathing, dressing, mobility", "figure.walk"),
        ("24/7 care", "Round-the-clock supervision and assistance", "clock.fill")
    ]
    
    private let commonConditions = [
        "Dementia", "Alzheimer's", "Parkinson's", "Post-surgery",
        "Heart condition", "Diabetes", "Mobility issues", "Vision impairment"
    ]
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.lg) {
                // Header
                VStack(spacing: CSSpacing.sm) {
                    Text("What level of care is needed?")
                        .font(.csDisplayMedium)
                        .foregroundColor(.csTextPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text("This helps us customize the app for your needs")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, CSSpacing.lg)
                
                // Care Level Selection
                VStack(spacing: CSSpacing.sm) {
                    ForEach(careLevels, id: \.level) { level in
                        CSSelectionButton(
                            title: level.level,
                            subtitle: level.description,
                            icon: level.icon,
                            isSelected: careLevel == level.level
                        ) {
                            careLevel = level.level
                        }
                    }
                }
                
                // Conditions (Optional)
                VStack(alignment: .leading, spacing: CSSpacing.sm) {
                    Text("Any specific conditions? (Optional)")
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                    
                    FlowLayout(spacing: CSSpacing.xs) {
                        ForEach(commonConditions, id: \.self) { condition in
                            Button {
                                if conditions.contains(condition) {
                                    conditions.removeAll { $0 == condition }
                                } else {
                                    conditions.append(condition)
                                }
                            } label: {
                                Text(condition)
                                    .font(.csBodySmall)
                                    .foregroundColor(conditions.contains(condition) ? .white : .csTextPrimary)
                                    .padding(.horizontal, CSSpacing.sm)
                                    .padding(.vertical, CSSpacing.xs)
                                    .background(
                                        RoundedRectangle(cornerRadius: CSRadius.small)
                                            .fill(conditions.contains(condition) ? Color.csPrimary : Color.csSurfaceSecondary)
                                    )
                            }
                        }
                    }
                }
                .padding(.top, CSSpacing.md)
                
                Spacer(minLength: CSSpacing.xxl)
                
                // Navigation Buttons
                HStack(spacing: CSSpacing.md) {
                    Button("Back") {
                        onBack()
                    }
                    .buttonStyle(CSSecondaryButtonStyle())
                    
                    Button("Continue") {
                        onContinue()
                    }
                    .buttonStyle(CSPrimaryButtonStyle())
                }
            }
            .padding(CSSpacing.lg)
        }
    }
}

// MARK: - Screen 3: Care Circle Setup

struct CareCircleSetupView: View {
    @Binding var currentUserName: String
    @Binding var currentUserRelationship: String
    @Binding var caregivers: [OnboardingCaregiver]
    let recipientName: String
    let onContinue: () -> Void
    let onBack: () -> Void
    
    @State private var showingAddCaregiver = false
    
    private let relationships = ["Son", "Daughter", "Spouse", "Sibling", "Hired caregiver", "Neighbor", "Friend", "Other"]
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.lg) {
                // Header
                VStack(spacing: CSSpacing.sm) {
                    Text("Who else is helping?")
                        .font(.csDisplayMedium)
                        .foregroundColor(.csTextPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text("Build your care circle - you can invite others later too")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, CSSpacing.lg)
                
                // Current User
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.md) {
                        Text("About you")
                            .font(.csHeadingSmall)
                            .foregroundColor(.csTextPrimary)
                        
                        CSTextField(title: "Your name", text: $currentUserName, placeholder: "Enter your name")
                        
                        VStack(alignment: .leading, spacing: CSSpacing.xs) {
                            Text("Your relationship to \(recipientName.isEmpty ? "them" : recipientName)")
                                .font(.csLabel)
                                .foregroundColor(.csTextSecondary)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: CSSpacing.xs) {
                                    ForEach(relationships, id: \.self) { rel in
                                        Button {
                                            currentUserRelationship = rel
                                        } label: {
                                            Text(rel)
                                                .font(.csCaption)
                                                .foregroundColor(currentUserRelationship == rel ? .white : .csTextPrimary)
                                                .padding(.horizontal, CSSpacing.sm)
                                                .padding(.vertical, CSSpacing.xs)
                                                .background(
                                                    RoundedRectangle(cornerRadius: CSRadius.small)
                                                        .fill(currentUserRelationship == rel ? Color.csPrimary : Color.csSurfaceSecondary)
                                                )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Other Caregivers
                VStack(alignment: .leading, spacing: CSSpacing.sm) {
                    HStack {
                        Text("Other caregivers")
                            .font(.csHeadingSmall)
                            .foregroundColor(.csTextPrimary)
                        
                        Spacer()
                        
                        Button {
                            showingAddCaregiver = true
                        } label: {
                            HStack(spacing: CSSpacing.xxs) {
                                Image(systemName: "plus.circle.fill")
                                Text("Add")
                            }
                            .font(.csButton)
                            .foregroundColor(.csPrimary)
                        }
                    }
                    
                    if caregivers.isEmpty {
                        CSCard {
                            VStack(spacing: CSSpacing.sm) {
                                Image(systemName: "person.badge.plus")
                                    .font(.title)
                                    .foregroundColor(.csTextTertiary)
                                
                                Text("No other caregivers added yet")
                                    .font(.csBodyMedium)
                                    .foregroundColor(.csTextSecondary)
                                
                                Text("You can add them now or later")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextTertiary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(CSSpacing.lg)
                        }
                    } else {
                        ForEach(caregivers) { caregiver in
                            CaregiverCardOnboarding(
                                caregiver: caregiver,
                                onRemove: {
                                    caregivers.removeAll { $0.id == caregiver.id }
                                }
                            )
                        }
                    }
                }
                
                // Info Card
                CSCard {
                    HStack(spacing: CSSpacing.md) {
                        Image(systemName: "info.circle.fill")
                            .font(.title2)
                            .foregroundColor(.csInfo)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Invitations will be sent")
                                .font(.csBodyMedium)
                                .foregroundColor(.csTextPrimary)
                            
                            Text("Added caregivers will receive a text or email to join your care circle")
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                        }
                    }
                }
                
                Spacer(minLength: CSSpacing.xxl)
                
                // Navigation Buttons
                HStack(spacing: CSSpacing.md) {
                    Button("Back") {
                        onBack()
                    }
                    .buttonStyle(CSSecondaryButtonStyle())
                    
                    Button("Continue") {
                        onContinue()
                    }
                    .buttonStyle(CSPrimaryButtonStyle())
                }
            }
            .padding(CSSpacing.lg)
        }
        .sheet(isPresented: $showingAddCaregiver) {
            AddCaregiverOnboardingView(onAdd: { caregiver in
                caregivers.append(caregiver)
            })
        }
    }
}

struct CaregiverCardOnboarding: View {
    let caregiver: OnboardingCaregiver
    let onRemove: () -> Void
    
    var body: some View {
        CSCard {
            HStack(spacing: CSSpacing.md) {
                CSAvatar(name: caregiver.name, colorIndex: 1)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(caregiver.name)
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextPrimary)
                    
                    Text("\(caregiver.relationship) • \(caregiver.role)")
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
                
                Spacer()
                
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.csTextTertiary)
                }
            }
        }
    }
}

struct AddCaregiverOnboardingView: View {
    @Environment(\.dismiss) var dismiss
    let onAdd: (OnboardingCaregiver) -> Void
    
    @State private var name = ""
    @State private var relationship = "Sibling"
    @State private var phone = ""
    @State private var email = ""
    @State private var role = "Backup"
    
    private let relationships = ["Son", "Daughter", "Spouse", "Sibling", "Hired caregiver", "Neighbor", "Friend", "Other"]
    private let roles = ["Primary caregiver", "Backup", "Medical decisions", "Financial"]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.lg) {
                    CSTextField(title: "Name", text: $name, placeholder: "Enter their name")
                    
                    // Relationship
                    VStack(alignment: .leading, spacing: CSSpacing.xs) {
                        Text("Relationship")
                            .font(.csLabel)
                            .foregroundColor(.csTextSecondary)
                        
                        Picker("Relationship", selection: $relationship) {
                            ForEach(relationships, id: \.self) { rel in
                                Text(rel).tag(rel)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(CSSpacing.sm)
                        .background(Color.csSurfaceSecondary)
                        .cornerRadius(CSRadius.medium)
                    }
                    
                    // Role
                    VStack(alignment: .leading, spacing: CSSpacing.xs) {
                        Text("Role")
                            .font(.csLabel)
                            .foregroundColor(.csTextSecondary)
                        
                        Picker("Role", selection: $role) {
                            ForEach(roles, id: \.self) { r in
                                Text(r).tag(r)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(CSSpacing.sm)
                        .background(Color.csSurfaceSecondary)
                        .cornerRadius(CSRadius.medium)
                    }
                    
                    CSTextField(title: "Phone (optional)", text: $phone, placeholder: "For shift reminders")
                        .keyboardType(.phonePad)
                    
                    CSTextField(title: "Email (optional)", text: $email, placeholder: "For invites and reports")
                        .keyboardType(.emailAddress)
                    
                    Spacer(minLength: CSSpacing.xl)
                    
                    Button("Add Caregiver") {
                        let caregiver = OnboardingCaregiver(
                            name: name,
                            relationship: relationship,
                            phone: phone,
                            email: email,
                            role: role
                        )
                        onAdd(caregiver)
                        dismiss()
                    }
                    .buttonStyle(CSPrimaryButtonStyle())
                    .disabled(name.isEmpty)
                }
                .padding(CSSpacing.lg)
            }
            .background(Color.csBackground)
            .navigationTitle("Add Caregiver")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Screen 4: Notification Preferences

struct NotificationPreferencesView: View {
    @Binding var preferences: NotificationPrefs
    let onComplete: () -> Void
    let onBack: () -> Void
    
    @EnvironmentObject var notificationManager: NotificationManager
    @State private var permissionRequested = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.lg) {
                // Header
                VStack(spacing: CSSpacing.sm) {
                    Text("Stay in the loop")
                        .font(.csDisplayMedium)
                        .foregroundColor(.csTextPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text("Notifications keep you informed about important care events")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, CSSpacing.lg)
                
                // Notification Options
                VStack(spacing: CSSpacing.sm) {
                    NotificationToggle(
                        title: "Shift Reminders",
                        description: "Get notified before your shift starts",
                        icon: "calendar.badge.clock",
                        isOn: $preferences.shiftReminders
                    )
                    
                    NotificationToggle(
                        title: "Medication Alerts",
                        description: "Never miss a medication dose",
                        icon: "pills.fill",
                        isOn: $preferences.medicationAlerts
                    )
                    
                    NotificationToggle(
                        title: "Emergency Notifications",
                        description: "Receive SOS alerts from other caregivers",
                        icon: "exclamationmark.triangle.fill",
                        isOn: $preferences.emergencyNotifications
                    )
                    
                    NotificationToggle(
                        title: "Daily Summary",
                        description: "End-of-day care summary",
                        icon: "doc.text.fill",
                        isOn: $preferences.dailySummary
                    )
                }
                
                // Testimonial
                CSCard {
                    VStack(spacing: CSSpacing.sm) {
                        Image(systemName: "quote.opening")
                            .font(.title2)
                            .foregroundColor(.csPrimary)
                        
                        Text("This saved my relationship with my siblings - we were fighting about Mom's care constantly. Now we're finally on the same page.")
                            .font(.csBodyMedium)
                            .foregroundColor(.csTextSecondary)
                            .italic()
                            .multilineTextAlignment(.center)
                        
                        Text("— Sarah M., Family Caregiver")
                            .font(.csCaption)
                            .foregroundColor(.csTextTertiary)
                    }
                    .padding(CSSpacing.md)
                }
                
                // Stats
                CSCard {
                    HStack(spacing: CSSpacing.lg) {
                        VStack {
                            Text("$470B")
                                .font(.csHeadingLarge)
                                .foregroundColor(.csPrimary)
                            Text("saved annually\nby family caregivers")
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                                .multilineTextAlignment(.center)
                        }
                        
                        Divider()
                        
                        VStack {
                            Text("53M")
                                .font(.csHeadingLarge)
                                .foregroundColor(.csPrimary)
                            Text("Americans are\nfamily caregivers")
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                
                Spacer(minLength: CSSpacing.xxl)
                
                // Navigation Buttons
                HStack(spacing: CSSpacing.md) {
                    Button("Back") {
                        onBack()
                    }
                    .buttonStyle(CSSecondaryButtonStyle())
                    
                    Button("Get Started") {
                        requestNotificationPermission()
                    }
                    .buttonStyle(CSPrimaryButtonStyle())
                }
            }
            .padding(CSSpacing.lg)
        }
    }
    
    private func requestNotificationPermission() {
        Task {
            _ = await notificationManager.requestPermission()
            onComplete()
        }
    }
}

struct NotificationToggle: View {
    let title: String
    let description: String
    let icon: String
    @Binding var isOn: Bool
    
    var body: some View {
        CSCard {
            HStack(spacing: CSSpacing.md) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.csPrimary)
                    .frame(width: 44)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextPrimary)
                    
                    Text(description)
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
                
                Spacer()
                
                Toggle("", isOn: $isOn)
                    .tint(.csPrimary)
            }
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in width: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > width && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                
                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
                
                self.size.width = max(self.size.width, x - spacing)
            }
            
            self.size.height = y + rowHeight
        }
    }
}

// MARK: - Preview

#Preview("Onboarding") {
    OnboardingContainerView()
        .environmentObject(AppState())
        .environmentObject(DataManager.shared)
        .environmentObject(NotificationManager.shared)
}
