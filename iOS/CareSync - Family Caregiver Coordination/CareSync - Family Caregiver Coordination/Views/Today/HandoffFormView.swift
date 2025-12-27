//
//  HandoffFormView.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI
import CoreData


struct HandoffFormView: View {
    let shift: Shift
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    // Handoff data
    @State private var moodRating = 2 // 0-4 scale
    @State private var painLevel = 3
    @State private var breakfastEaten = 75
    @State private var lunchEaten = 50
    @State private var dinnerEaten = 0
    @State private var fluidIntake = 4 // glasses
    @State private var bathroomVisits = 3
    @State private var sleepQuality = 3 // 0-5 scale
    @State private var activities = ""
    @State private var concerns = ""
    @State private var nextCaregiverNotes = ""
    @State private var isOvernightShift = false
    
    @State private var isSaving = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.lg) {
                    // Shift Info Header
                    ShiftInfoHeader(shift: shift)
                    
                    // Mood
                    CSCard {
                        VStack(alignment: .leading, spacing: CSSpacing.md) {
                            Text("How was \(recipientName) today?")
                                .font(.csHeadingSmall)
                                .foregroundColor(.csTextPrimary)
                            
                            CSMoodSelector(selectedMood: $moodRating)
                        }
                    }
                    
                    // Pain Level
                    CSCard {
                        CSPainScale(painLevel: $painLevel)
                    }
                    
                    // Meals
                    CSCard {
                        VStack(alignment: .leading, spacing: CSSpacing.md) {
                            Text("Meals Eaten")
                                .font(.csHeadingSmall)
                                .foregroundColor(.csTextPrimary)
                            
                            MealSlider(label: "Breakfast", percentage: $breakfastEaten)
                            MealSlider(label: "Lunch", percentage: $lunchEaten)
                            MealSlider(label: "Dinner", percentage: $dinnerEaten)
                        }
                    }
                    
                    // Fluids & Bathroom
                    CSCard {
                        VStack(spacing: CSSpacing.lg) {
                            // Fluid Intake
                            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                                HStack {
                                    Text("Fluid Intake")
                                        .font(.csLabel)
                                        .foregroundColor(.csTextSecondary)
                                    
                                    Spacer()
                                    
                                    Text("\(fluidIntake) glasses")
                                        .font(.csHeadingSmall)
                                        .foregroundColor(.csPrimary)
                                }
                                
                                HStack(spacing: CSSpacing.sm) {
                                    Button {
                                        if fluidIntake > 0 { fluidIntake -= 1 }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.csPrimary)
                                    }
                                    
                                    // Visual glasses
                                    HStack(spacing: 4) {
                                        ForEach(0..<8, id: \.self) { index in
                                            Image(systemName: index < fluidIntake ? "drop.fill" : "drop")
                                                .foregroundColor(index < fluidIntake ? .csInfo : .csTextTertiary)
                                        }
                                    }
                                    
                                    Button {
                                        if fluidIntake < 8 { fluidIntake += 1 }
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.csPrimary)
                                    }
                                }
                            }
                            
                            Divider()
                            
                            // Bathroom Visits
                            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                                HStack {
                                    Text("Bathroom Visits")
                                        .font(.csLabel)
                                        .foregroundColor(.csTextSecondary)
                                    
                                    Spacer()
                                    
                                    Text("\(bathroomVisits)")
                                        .font(.csHeadingSmall)
                                        .foregroundColor(.csPrimary)
                                }
                                
                                Stepper("", value: $bathroomVisits, in: 0...20)
                                    .labelsHidden()
                            }
                        }
                    }
                    
                    // Sleep Quality (if overnight)
                    if isOvernightShift {
                        CSCard {
                            VStack(alignment: .leading, spacing: CSSpacing.md) {
                                Text("Sleep Quality")
                                    .font(.csHeadingSmall)
                                    .foregroundColor(.csTextPrimary)
                                
                                HStack(spacing: CSSpacing.sm) {
                                    ForEach(0..<5, id: \.self) { index in
                                        Button {
                                            sleepQuality = index
                                        } label: {
                                            Image(systemName: index <= sleepQuality ? "star.fill" : "star")
                                                .font(.title2)
                                                .foregroundColor(index <= sleepQuality ? .csWarning : .csTextTertiary)
                                        }
                                    }
                                }
                                
                                Text(sleepQualityLabel)
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                            }
                        }
                    }
                    
                    // Activities
                    CSCard {
                        CSTextEditor(
                            title: "Activities & Notes",
                            text: $activities,
                            placeholder: "What did you do today? (e.g., walked 10 minutes, watched TV, played cards...)",
                            minHeight: 80
                        )
                    }
                    
                    // Concerns
                    CSCard {
                        CSTextEditor(
                            title: "Any Concerns?",
                            text: $concerns,
                            placeholder: "Any issues, incidents, or things to watch...",
                            minHeight: 80
                        )
                    }
                    
                    // Notes for Next Caregiver
                    CSCard {
                        VStack(alignment: .leading, spacing: CSSpacing.sm) {
                            Label("For the Next Caregiver", systemImage: "arrow.right.circle.fill")
                                .font(.csHeadingSmall)
                                .foregroundColor(.csPrimary)
                            
                            CSTextEditor(
                                title: "",
                                text: $nextCaregiverNotes,
                                placeholder: "What should the next caregiver know? (e.g., 'Dad is having a rough pain day - gave Tylenol at 2pm')",
                                minHeight: 100
                            )
                        }
                    }
                    
                    // Submit
                    Button {
                        saveHandoff()
                    } label: {
                        if isSaving {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Submit Handoff Report")
                        }
                    }
                    .buttonStyle(CSPrimaryButtonStyle())
                    .disabled(isSaving)
                    .padding(.bottom, CSSpacing.xl)
                }
                .padding(CSSpacing.md)
            }
            .background(Color.csBackground)
            .navigationTitle("Shift Handoff")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                checkIfOvernight()
            }
        }
    }
    
    private var recipientName: String {
        shift.careRecipient?.name ?? "them"
    }
    
    private var sleepQualityLabel: String {
        switch sleepQuality {
        case 0: return "Very poor sleep"
        case 1: return "Poor sleep"
        case 2: return "Fair sleep"
        case 3: return "Good sleep"
        case 4: return "Excellent sleep"
        default: return ""
        }
    }
    
    private func checkIfOvernight() {
        guard let start = shift.startTime else { return }
        let hour = Calendar.current.component(.hour, from: start)
        isOvernightShift = hour >= 20 || hour < 6
    }
    
    private func saveHandoff() {
        guard let caregiver = dataManager.fetchCurrentCaregiver() else { return }
        
        isSaving = true
        
        // Build meals string
        let mealsEaten = "Breakfast: \(breakfastEaten)%, Lunch: \(lunchEaten)%, Dinner: \(dinnerEaten)%"
        
        _ = dataManager.createHandoffReport(
            shift: shift,
            caregiver: caregiver,
            moodRating: moodRating,
            painLevel: painLevel,
            mealsEaten: mealsEaten,
            fluidIntake: fluidIntake,
            bathroomVisits: bathroomVisits,
            sleepQuality: isOvernightShift ? sleepQuality : nil,
            activities: activities.isEmpty ? nil : activities,
            concerns: concerns.isEmpty ? nil : concerns,
            nextCaregiverNotes: nextCaregiverNotes.isEmpty ? nil : nextCaregiverNotes
        )
        
        // Post notification
        NotificationCenter.default.post(name: .handoffCompleted, object: nil)
        
        isSaving = false
        dismiss()
    }
}

// MARK: - Supporting Views

struct ShiftInfoHeader: View {
    let shift: Shift
    
    var body: some View {
        CSCard {
            HStack(spacing: CSSpacing.md) {
                if let caregiver = shift.assignedTo {
                    CSAvatar(name: caregiver.name ?? "?", size: 48, colorIndex: Int(caregiver.colorIndex))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    if let recipient = shift.careRecipient {
                        Text("Caring for \(recipient.name ?? "Unknown")")
                            .font(.csHeadingSmall)
                            .foregroundColor(.csTextPrimary)
                    }
                    
                    if let start = shift.startTime, let end = shift.endTime {
                        Text("\(start.formatted(date: .abbreviated, time: .shortened)) - \(end.formatted(date: .omitted, time: .shortened))")
                            .font(.csCaption)
                            .foregroundColor(.csTextSecondary)
                    }
                }
                
                Spacer()
            }
        }
    }
}

struct MealSlider: View {
    let label: String
    @Binding var percentage: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: CSSpacing.xs) {
            HStack {
                Text(label)
                    .font(.csLabel)
                    .foregroundColor(.csTextSecondary)
                
                Spacer()
                
                Text("\(percentage)%")
                    .font(.csBodyMedium)
                    .foregroundColor(mealColor)
            }
            
            HStack(spacing: CSSpacing.sm) {
                ForEach([0, 25, 50, 75, 100], id: \.self) { value in
                    Button {
                        percentage = value
                    } label: {
                        Text(labelForValue(value))
                            .font(.csCaption)
                            .foregroundColor(percentage == value ? .white : .csTextSecondary)
                            .padding(.horizontal, CSSpacing.sm)
                            .padding(.vertical, CSSpacing.xs)
                            .background(
                                RoundedRectangle(cornerRadius: CSRadius.small)
                                    .fill(percentage == value ? mealColor : Color.csSurfaceSecondary)
                            )
                    }
                }
            }
        }
    }
    
    private var mealColor: Color {
        switch percentage {
        case 75...100: return .csSuccess
        case 50...74: return .csWarning
        default: return .csDanger
        }
    }
    
    private func labelForValue(_ value: Int) -> String {
        switch value {
        case 0: return "None"
        case 25: return "Little"
        case 50: return "Half"
        case 75: return "Most"
        case 100: return "All"
        default: return "\(value)%"
        }
    }
}

// MARK: - Preview

#Preview("Handoff Form") {
    // Create a mock shift for preview
    let context = DataManager.shared.viewContext
    let shift = Shift(context: context)
    shift.startTime = Date()
    shift.endTime = Date().addingTimeInterval(8 * 3600)
    
    return HandoffFormView(shift: shift)
        .environmentObject(DataManager.shared)
}
