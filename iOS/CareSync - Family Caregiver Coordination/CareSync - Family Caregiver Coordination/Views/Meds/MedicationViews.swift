//
//  MedicationViews.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI
import PhotosUI

// MARK: - Add Medication View

struct AddMedicationView: View {
    let careRecipient: CareRecipient?
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    
    @State private var name = ""
    @State private var dosage = ""
    @State private var form = "Pill"
    @State private var frequency = "Once daily"
    @State private var times: [Date] = [Date()]
    @State private var purpose = ""
    @State private var prescribingDoctor = ""
    @State private var pharmacy = ""
    @State private var refillDate = Date()
    @State private var hasRefillDate = false
    @State private var pillPhotoData: Data?
    @State private var showingImagePicker = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    
    private let forms = ["Pill", "Tablet", "Capsule", "Liquid", "Injection", "Patch", "Cream", "Inhaler", "Drops"]
    private let frequencies = ["Once daily", "Twice daily", "Three times daily", "Four times daily", "Every 8 hours", "Every 6 hours", "Weekly", "As needed (PRN)"]
    
    var body: some View {
        NavigationStack {
            Form {
                // Basic Info
                Section("Medication Information") {
                    TextField("Medication Name", text: $name)
                    TextField("Dosage (e.g., 10mg, 500mg)", text: $dosage)
                    
                    Picker("Form", selection: $form) {
                        ForEach(forms, id: \.self) { f in
                            Text(f).tag(f)
                        }
                    }
                }
                
                // Schedule
                Section("Schedule") {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(frequencies, id: \.self) { f in
                            Text(f).tag(f)
                        }
                    }
                    
                    ForEach(times.indices, id: \.self) { index in
                        DatePicker("Time \(index + 1)", selection: $times[index], displayedComponents: .hourAndMinute)
                    }
                    
                    if times.count < 4 {
                        Button {
                            times.append(Date())
                        } label: {
                            Label("Add Time", systemImage: "plus.circle")
                        }
                    }
                }
                
                // Purpose
                Section("Purpose (Optional)") {
                    TextField("What is this medication for?", text: $purpose)
                        .lineLimit(2)
                }
                
                // Doctor & Pharmacy
                Section("Prescriber & Pharmacy") {
                    TextField("Prescribing Doctor", text: $prescribingDoctor)
                    TextField("Pharmacy", text: $pharmacy)
                }
                
                // Refill
                Section("Refill Tracking") {
                    Toggle("Track Refill Date", isOn: $hasRefillDate)
                    
                    if hasRefillDate {
                        DatePicker("Next Refill By", selection: $refillDate, displayedComponents: .date)
                    }
                }
                
                // Photo
                Section("Photo of Medication (Optional)") {
                    if let photoData = pillPhotoData, let uiImage = UIImage(data: photoData) {
                        HStack {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 80, height: 80)
                                .cornerRadius(CSRadius.medium)
                            
                            Spacer()
                            
                            Button("Remove") {
                                pillPhotoData = nil
                            }
                            .foregroundColor(.csDanger)
                        }
                    }
                    
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label(pillPhotoData == nil ? "Add Photo" : "Change Photo", systemImage: "camera")
                    }
                    .onChange(of: selectedPhotoItem) { _, newValue in
                        Task {
                            if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                pillPhotoData = data
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveMedication()
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                }
            }
        }
    }
    
    private func saveMedication() {
        guard let careRecipient = careRecipient else { return }
        
        // Format times as string
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let timesString = times.map { formatter.string(from: $0) }.joined(separator: ",")
        
        _ = dataManager.createMedication(
            name: name,
            dosage: dosage,
            form: form,
            frequency: frequency,
            times: timesString,
            careRecipient: careRecipient,
            purpose: purpose.isEmpty ? nil : purpose,
            prescribingDoctor: prescribingDoctor.isEmpty ? nil : prescribingDoctor,
            pharmacy: pharmacy.isEmpty ? nil : pharmacy,
            refillDate: hasRefillDate ? refillDate : nil,
            pillPhotoData: pillPhotoData
        )
        
        dismiss()
    }
}

// MARK: - Medication Detail View

struct MedicationDetailView: View {
    let medication: Medication
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var showingEditSheet = false
    @State private var recentLogs: [MedicationLog] = []
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.md) {
                    // Header Card
                    CSCard {
                        HStack(spacing: CSSpacing.md) {
                            if let photoData = medication.pillPhotoData, let uiImage = UIImage(data: photoData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .cornerRadius(CSRadius.medium)
                            } else {
                                Image(systemName: "pills.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.csPrimary)
                                    .frame(width: 60, height: 60)
                                    .background(Color.csSurfaceSecondary)
                                    .cornerRadius(CSRadius.medium)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(medication.name ?? "Unknown")
                                    .font(.csHeadingMedium)
                                    .foregroundColor(.csTextPrimary)
                                
                                Text(medication.dosage ?? "")
                                    .font(.csBodyLarge)
                                    .foregroundColor(.csTextSecondary)
                                
                                Text(medication.form ?? "")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextTertiary)
                            }
                            
                            Spacer()
                        }
                    }
                    
                    // Schedule
                    CSCard {
                        VStack(alignment: .leading, spacing: CSSpacing.sm) {
                            Label("Schedule", systemImage: "clock")
                                .font(.csHeadingSmall)
                                .foregroundColor(.csTextPrimary)
                            
                            Text(medication.frequency ?? "")
                                .font(.csBodyLarge)
                                .foregroundColor(.csTextSecondary)
                            
                            if let times = medication.times {
                                HStack(spacing: CSSpacing.sm) {
                                    ForEach(times.components(separatedBy: ","), id: \.self) { time in
                                        Text(time)
                                            .font(.csMedTime)
                                            .foregroundColor(.csPrimary)
                                            .padding(.horizontal, CSSpacing.sm)
                                            .padding(.vertical, CSSpacing.xxs)
                                            .background(Color.csSurfaceSecondary)
                                            .cornerRadius(CSRadius.small)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Purpose
                    if let purpose = medication.purpose, !purpose.isEmpty {
                        CSCard {
                            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                                Label("Purpose", systemImage: "heart.text.square")
                                    .font(.csHeadingSmall)
                                    .foregroundColor(.csTextPrimary)
                                
                                Text(purpose)
                                    .font(.csBodyMedium)
                                    .foregroundColor(.csTextSecondary)
                            }
                        }
                    }
                    
                    // Doctor & Pharmacy
                    CSCard {
                        VStack(alignment: .leading, spacing: CSSpacing.md) {
                            if let doctor = medication.prescribingDoctor, !doctor.isEmpty {
                                HStack {
                                    Label("Doctor", systemImage: "stethoscope")
                                        .font(.csLabel)
                                        .foregroundColor(.csTextSecondary)
                                    Spacer()
                                    Text(doctor)
                                        .font(.csBodyMedium)
                                        .foregroundColor(.csTextPrimary)
                                }
                            }
                            
                            if let pharmacy = medication.pharmacy, !pharmacy.isEmpty {
                                HStack {
                                    Label("Pharmacy", systemImage: "cross.case")
                                        .font(.csLabel)
                                        .foregroundColor(.csTextSecondary)
                                    Spacer()
                                    Text(pharmacy)
                                        .font(.csBodyMedium)
                                        .foregroundColor(.csTextPrimary)
                                }
                            }
                        }
                    }
                    
                    // Refill
                    if let refillDate = medication.refillDate {
                        RefillCard(refillDate: refillDate)
                    }
                    
                    // Recent Logs
                    CSCard {
                        VStack(alignment: .leading, spacing: CSSpacing.sm) {
                            Text("Recent Administration")
                                .font(.csHeadingSmall)
                                .foregroundColor(.csTextPrimary)
                            
                            if recentLogs.isEmpty {
                                Text("No logs yet")
                                    .font(.csBodyMedium)
                                    .foregroundColor(.csTextSecondary)
                            } else {
                                ForEach(recentLogs, id: \.id) { log in
                                    MedicationLogRow(log: log)
                                }
                            }
                        }
                    }
                    
                    // Actions
                    Button("Mark as Given Now") {
                        markAsGiven()
                    }
                    .buttonStyle(CSPrimaryButtonStyle())
                }
                .padding(CSSpacing.md)
            }
            .background(Color.csBackground)
            .navigationTitle("Medication Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") {
                        showingEditSheet = true
                    }
                }
            }
        }
    }
    
    private func markAsGiven() {
        guard let caregiver = dataManager.fetchCurrentCaregiver() else { return }
        
        let log = dataManager.createMedicationLog(
            medication: medication,
            scheduledTime: Date(),
            wasGiven: true,
            givenAt: Date(),
            givenBy: caregiver
        )
        
        recentLogs.insert(log, at: 0)
    }
}

struct RefillCard: View {
    let refillDate: Date
    
    var body: some View {
        let daysRemaining = Calendar.current.dateComponents([.day], from: Date(), to: refillDate).day ?? 0
        let isUrgent = daysRemaining <= 7
        
        CSStatusCard(statusColor: isUrgent ? .csWarning : .csInfo) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Refill By")
                        .font(.csLabel)
                        .foregroundColor(.csTextSecondary)
                    
                    Text(refillDate.formatted(date: .abbreviated, time: .omitted))
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("\(max(0, daysRemaining))")
                        .font(.csDisplaySmall)
                        .foregroundColor(isUrgent ? .csWarning : .csInfo)
                    
                    Text("days left")
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
            }
        }
    }
}

struct MedicationLogRow: View {
    let log: MedicationLog
    
    var body: some View {
        HStack {
            Image(systemName: log.wasGiven ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(log.wasGiven ? .csSuccess : .csDanger)
            
            VStack(alignment: .leading, spacing: 2) {
                if let givenAt = log.givenAt {
                    Text(givenAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.csBodySmall)
                        .foregroundColor(.csTextPrimary)
                }
                
                if let givenBy = log.givenBy {
                    Text("by \(givenBy.name ?? "Unknown")")
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
            }
            
            Spacer()
            
            Text(log.wasGiven ? "Given" : "Missed")
                .font(.csCaption)
                .foregroundColor(log.wasGiven ? .csSuccess : .csDanger)
        }
        .padding(CSSpacing.sm)
        .background(Color.csSurfaceSecondary.opacity(0.5))
        .cornerRadius(CSRadius.small)
    }
}

// MARK: - Medication Schedule Card (for Today view)

struct MedicationScheduleCard: View {
    let medications: [Medication]
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                HStack {
                    Text("Today's Medications")
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                    
                    Spacer()
                    
                    Text("\(completedCount)/\(totalDoses)")
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
                
                if medications.isEmpty {
                    CSEmptyState(
                        icon: "pills",
                        title: "No Medications",
                        message: "Add medications to see the schedule"
                    )
                } else {
                    // Timeline view
                    ForEach(sortedSchedule, id: \.time) { item in
                        MedicationTimeSlot(
                            time: item.time,
                            medications: item.medications,
                            isPast: item.isPast
                        )
                    }
                }
            }
        }
    }
    
    private var totalDoses: Int {
        medications.reduce(0) { total, med in
            total + (med.times?.components(separatedBy: ",").count ?? 0)
        }
    }
    
    private var completedCount: Int {
        // In real app, would check logs for today
        0
    }
    
    private var sortedSchedule: [(time: String, medications: [Medication], isPast: Bool)] {
        var schedule: [String: [Medication]] = [:]
        
        for med in medications {
            guard let times = med.times else { continue }
            for time in times.components(separatedBy: ",") {
                let trimmedTime = time.trimmingCharacters(in: .whitespaces)
                if schedule[trimmedTime] == nil {
                    schedule[trimmedTime] = []
                }
                schedule[trimmedTime]?.append(med)
            }
        }
        
        let now = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let currentTime = formatter.string(from: now)
        
        return schedule.sorted { $0.key < $1.key }
            .map { (time: $0.key, medications: $0.value, isPast: $0.key < currentTime) }
    }
}

struct MedicationTimeSlot: View {
    let time: String
    let medications: [Medication]
    let isPast: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: CSSpacing.md) {
            // Time
            Text(formattedTime)
                .font(.csMedTime)
                .foregroundColor(isPast ? .csTextTertiary : .csPrimary)
                .frame(width: 60, alignment: .leading)
            
            // Medications
            VStack(alignment: .leading, spacing: CSSpacing.xs) {
                ForEach(medications, id: \.id) { med in
                    HStack {
                        Image(systemName: isPast ? "checkmark.circle" : "circle")
                            .foregroundColor(isPast ? .csSuccess : .csTextTertiary)
                        
                        Text(med.name ?? "Unknown")
                            .font(.csBodySmall)
                            .foregroundColor(isPast ? .csTextSecondary : .csTextPrimary)
                        
                        Text(med.dosage ?? "")
                            .font(.csCaption)
                            .foregroundColor(.csTextTertiary)
                    }
                }
            }
            
            Spacer()
        }
        .padding(CSSpacing.sm)
        .background(isPast ? Color.clear : Color.csSurfaceSecondary.opacity(0.5))
        .cornerRadius(CSRadius.small)
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        guard let date = formatter.date(from: time) else { return time }
        
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
}

// MARK: - Medication List Card

struct MedicationListCard: View {
    let medications: [Medication]
    @State private var selectedMedication: Medication?
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("All Medications")
                    .font(.csHeadingSmall)
                    .foregroundColor(.csTextPrimary)
                
                if medications.isEmpty {
                    Text("No medications added yet")
                        .font(.csBodyMedium)
                        .foregroundColor(.csTextSecondary)
                        .padding(.vertical, CSSpacing.md)
                } else {
                    ForEach(medications, id: \.id) { med in
                        Button {
                            selectedMedication = med
                        } label: {
                            MedicationRow(medication: med)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
        .sheet(item: $selectedMedication) { med in
            MedicationDetailView(medication: med)
        }
    }
}

struct MedicationRow: View {
    let medication: Medication
    
    var body: some View {
        HStack(spacing: CSSpacing.md) {
            Image(systemName: "pills.fill")
                .font(.title2)
                .foregroundColor(.csPrimary)
                .frame(width: 44, height: 44)
                .background(Color.csSurfaceSecondary)
                .cornerRadius(CSRadius.small)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(medication.name ?? "Unknown")
                    .font(.csBodyLarge)
                    .foregroundColor(.csTextPrimary)
                
                Text("\(medication.dosage ?? "") • \(medication.frequency ?? "")")
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.csTextTertiary)
        }
        .padding(CSSpacing.sm)
        .background(Color.csSurfaceSecondary.opacity(0.5))
        .cornerRadius(CSRadius.small)
    }
}

// MARK: - Preview

#Preview("Add Medication") {
    AddMedicationView(careRecipient: nil)
        .environmentObject(DataManager.shared)
        .environmentObject(SubscriptionManager.shared)
}
