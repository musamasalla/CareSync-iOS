//
//  EmergencyViews.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI
import CoreLocation
import PhotosUI

// MARK: - Emergency SOS View

struct EmergencySOSView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var notificationManager: NotificationManager
    @EnvironmentObject var dataManager: DataManager
    
    @State private var isConfirming = false
    @State private var sosSent = false
    @State private var countdown = 5
    @State private var timer: Timer?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: CSSpacing.xl) {
                Spacer()
                
                if sosSent {
                    // SOS Sent Confirmation
                    VStack(spacing: CSSpacing.lg) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.csSuccess)
                        
                        Text("SOS Sent!")
                            .font(.csDisplayMedium)
                            .foregroundColor(.csTextPrimary)
                        
                        Text("All caregivers have been notified")
                            .font(.csBodyLarge)
                            .foregroundColor(.csTextSecondary)
                        
                        Button("Done") {
                            dismiss()
                        }
                        .buttonStyle(CSPrimaryButtonStyle())
                        .frame(width: 200)
                    }
                } else if isConfirming {
                    // Countdown
                    VStack(spacing: CSSpacing.lg) {
                        Text("Sending SOS in...")
                            .font(.csHeadingMedium)
                            .foregroundColor(.csTextSecondary)
                        
                        Text("\(countdown)")
                            .font(.system(size: 80, weight: .bold))
                            .foregroundColor(.csDanger)
                        
                        Button("Cancel") {
                            cancelSOS()
                        }
                        .buttonStyle(CSSecondaryButtonStyle())
                        .frame(width: 200)
                    }
                } else {
                    // Main SOS Button
                    VStack(spacing: CSSpacing.lg) {
                        Text("🚨")
                            .font(.system(size: 80))
                        
                        Text("Emergency SOS")
                            .font(.csDisplayMedium)
                            .foregroundColor(.csDanger)
                        
                        Text("This will immediately alert all caregivers in your care circle with your location")
                            .font(.csBodyMedium)
                            .foregroundColor(.csTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, CSSpacing.xl)
                        
                        Button {
                            startSOS()
                        } label: {
                            Text("SEND SOS")
                                .font(.csHeadingMedium)
                                .foregroundColor(.white)
                                .frame(width: 200, height: 200)
                                .background(
                                    Circle()
                                        .fill(Color.csDanger)
                                        .shadow(color: .csDanger.opacity(0.5), radius: 20)
                                )
                        }
                        .padding(.top, CSSpacing.xl)
                    }
                }
                
                Spacer()
                
                // Quick Actions
                if !sosSent && !isConfirming {
                    VStack(spacing: CSSpacing.sm) {
                        Text("Or call directly:")
                            .font(.csCaption)
                            .foregroundColor(.csTextTertiary)
                        
                        HStack(spacing: CSSpacing.lg) {
                            Button {
                                callEmergency()
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: "phone.fill")
                                        .font(.title2)
                                    Text("911")
                                        .font(.csCaption)
                                }
                                .foregroundColor(.csDanger)
                                .frame(width: 70, height: 70)
                                .background(Color.csDanger.opacity(0.1))
                                .cornerRadius(CSRadius.medium)
                            }
                            
                            Button {
                                // Call primary caregiver
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: "person.fill")
                                        .font(.title2)
                                    Text("Primary")
                                        .font(.csCaption)
                                }
                                .foregroundColor(.csPrimary)
                                .frame(width: 70, height: 70)
                                .background(Color.csPrimary.opacity(0.1))
                                .cornerRadius(CSRadius.medium)
                            }
                        }
                    }
                    .padding(.bottom, CSSpacing.xl)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.csBackground)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if !isConfirming {
                        Button("Cancel") { dismiss() }
                    }
                }
            }
        }
    }
    
    private func startSOS() {
        isConfirming = true
        countdown = 5
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if countdown > 1 {
                countdown -= 1
            } else {
                sendSOS()
            }
        }
    }
    
    private func cancelSOS() {
        timer?.invalidate()
        timer = nil
        isConfirming = false
        countdown = 5
    }
    
    private func sendSOS() {
        timer?.invalidate()
        timer = nil
        
        // Get current caregiver name
        let caregiverName = dataManager.fetchCurrentCaregiver()?.name ?? "A caregiver"
        let recipientName = dataManager.fetchCareRecipients().first?.name ?? "your loved one"
        
        // Send emergency notification
        notificationManager.sendEmergencySOS(
            caregiverName: caregiverName,
            recipientName: recipientName,
            location: nil // TODO: Add GPS location
        )
        
        sosSent = true
    }
    
    private func callEmergency() {
        if let url = URL(string: "tel://911") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Incident Report View

struct IncidentReportView: View {
    let careRecipient: CareRecipient?
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    @State private var incidentType: String = "Fall"
    @State private var severity: String = "Minor"
    @State private var description: String = ""
    @State private var actionTaken: String = ""
    @State private var followUpNeeded: Bool = false
    @State private var photoData: Data?
    @State private var selectedPhoto: PhotosPickerItem?
    
    private let incidentTypes = [
        "Fall", "Confusion", "Pain", "Breathing Difficulty",
        "Medication Issue", "Bathroom Accident", "Wandering",
        "Aggression", "Injury", "Other"
    ]
    
    private let severityLevels = ["Minor", "Moderate", "Serious", "Critical"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Incident Type") {
                    Picker("Type", selection: $incidentType) {
                        ForEach(incidentTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    .pickerStyle(.navigationLink)
                    
                    Picker("Severity", selection: $severity) {
                        ForEach(severityLevels, id: \.self) { level in
                            HStack {
                                Circle()
                                    .fill(colorForSeverity(level))
                                    .frame(width: 12, height: 12)
                                Text(level)
                            }
                            .tag(level)
                        }
                    }
                }
                
                Section("What Happened?") {
                    TextEditor(text: $description)
                        .frame(minHeight: 100)
                }
                
                Section("Action Taken") {
                    TextEditor(text: $actionTaken)
                        .frame(minHeight: 80)
                }
                
                Section("Photo Documentation") {
                    if let photoData = photoData, let uiImage = UIImage(data: photoData) {
                        HStack {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 80, height: 80)
                                .cornerRadius(CSRadius.small)
                            
                            Spacer()
                            
                            Button("Remove") {
                                self.photoData = nil
                                self.selectedPhoto = nil
                            }
                            .foregroundColor(.csDanger)
                        }
                    }
                    
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(photoData == nil ? "Add Photo" : "Change Photo", systemImage: "camera")
                    }
                    .onChange(of: selectedPhoto) { newValue in
                        Task {
                            if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                photoData = data
                            }
                        }
                    }
                }
                
                Section {
                    Toggle("Follow-up Required", isOn: $followUpNeeded)
                }
            }
            .navigationTitle("Report Incident")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveIncident()
                    }
                    .disabled(description.isEmpty)
                }
            }
        }
    }
    
    private func colorForSeverity(_ severity: String) -> Color {
        switch severity {
        case "Minor": return .csSuccess
        case "Moderate": return .csWarning
        case "Serious": return .orange
        case "Critical": return .csDanger
        default: return .csTextSecondary
        }
    }
    
    private func saveIncident() {
        guard let careRecipient = careRecipient,
              let caregiver = dataManager.fetchCurrentCaregiver() else { return }
        
        _ = dataManager.createIncident(
            type: incidentType,
            severity: severity,
            description: description,
            careRecipient: careRecipient,
            reportedBy: caregiver,
            actionTaken: actionTaken.isEmpty ? nil : actionTaken,
            followUpNeeded: followUpNeeded,
            photoData: photoData
        )
        
        dismiss()
    }
}

// MARK: - Incidents History View

struct IncidentsHistoryView: View {
    let careRecipient: CareRecipient?
    
    @EnvironmentObject var dataManager: DataManager
    @State private var incidents: [Incident] = []
    @State private var showingReportSheet = false
    @State private var selectedIncident: Incident?
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.md) {
                if incidents.isEmpty {
                    CSEmptyState(
                        icon: "exclamationmark.triangle",
                        title: "No Incidents",
                        message: "Incident reports will appear here"
                    )
                    .padding(.top, 60)
                } else {
                    ForEach(incidents, id: \.id) { incident in
                        IncidentCard(incident: incident)
                            .onTapGesture {
                                selectedIncident = incident
                            }
                    }
                    .padding(.horizontal, CSSpacing.md)
                }
            }
            .padding(.vertical, CSSpacing.md)
        }
        .background(Color.csBackground)
        .navigationTitle("Incidents")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingReportSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.csPrimary)
                }
            }
        }
        .sheet(isPresented: $showingReportSheet) {
            IncidentReportView(careRecipient: careRecipient)
        }
        .sheet(item: $selectedIncident) { incident in
            IncidentDetailView(incident: incident)
        }
        .onAppear {
            loadIncidents()
        }
    }
    
    private func loadIncidents() {
        guard let careRecipient = careRecipient else { return }
        incidents = dataManager.fetchIncidents(for: careRecipient)
    }
}

// MARK: - Incident Card

struct IncidentCard: View {
    let incident: Incident
    
    var body: some View {
        CSCard {
            HStack(spacing: CSSpacing.md) {
                // Severity Indicator
                Circle()
                    .fill(severityColor)
                    .frame(width: 12, height: 12)
                
                VStack(alignment: .leading, spacing: CSSpacing.xs) {
                    HStack {
                        Text(incident.type ?? "Incident")
                            .font(.csBodyLarge)
                            .foregroundColor(.csTextPrimary)
                        
                        if incident.followUpNeeded {
                            Image(systemName: "exclamationmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.csWarning)
                        }
                    }
                    
                    if let date = incident.occurredAt {
                        Text(date.formatted(date: .abbreviated, time: .shortened))
                            .font(.csCaption)
                            .foregroundColor(.csTextSecondary)
                    }
                    
                    if let desc = incident.descriptionText {
                        Text(desc)
                            .font(.csCaption)
                            .foregroundColor(.csTextSecondary)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                if incident.photoData != nil {
                    Image(systemName: "photo")
                        .foregroundColor(.csTextTertiary)
                }
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.csTextTertiary)
            }
        }
    }
    
    private var severityColor: Color {
        switch incident.severity {
        case "Minor": return .csSuccess
        case "Moderate": return .csWarning
        case "Serious": return .orange
        case "Critical": return .csDanger
        default: return .csTextSecondary
        }
    }
}

// MARK: - Incident Detail View

struct IncidentDetailView: View {
    let incident: Incident
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.md) {
                    // Header
                    CSCard {
                        VStack(spacing: CSSpacing.sm) {
                            HStack {
                                Circle()
                                    .fill(severityColor)
                                    .frame(width: 16, height: 16)
                                Text(incident.severity ?? "Unknown")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                            }
                            
                            Text(incident.type ?? "Incident")
                                .font(.csHeadingMedium)
                            
                            if let date = incident.occurredAt {
                                Text(date.formatted(date: .long, time: .shortened))
                                    .font(.csBodyMedium)
                                    .foregroundColor(.csTextSecondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, CSSpacing.md)
                    
                    // Photo
                    if let photoData = incident.photoData,
                       let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(CSRadius.medium)
                            .padding(.horizontal, CSSpacing.md)
                    }
                    
                    // Description
                    if let desc = incident.descriptionText {
                        CSCard {
                            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                                Text("What Happened")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                                Text(desc)
                                    .font(.csBodyMedium)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, CSSpacing.md)
                    }
                    
                    // Action Taken
                    if let action = incident.actionTaken {
                        CSCard {
                            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                                Text("Action Taken")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                                Text(action)
                                    .font(.csBodyMedium)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, CSSpacing.md)
                    }
                    
                    // Follow-up
                    if incident.followUpNeeded {
                        CSCard {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.csWarning)
                                Text("Follow-up Required")
                                    .font(.csBodyMedium)
                                Spacer()
                            }
                        }
                        .padding(.horizontal, CSSpacing.md)
                    }
                    
                    // Reported By
                    if let reporter = incident.reportedBy {
                        CSCard {
                            HStack {
                                Text("Reported by")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                                Spacer()
                                Text(reporter.name ?? "Unknown")
                                    .font(.csBodyMedium)
                            }
                        }
                        .padding(.horizontal, CSSpacing.md)
                    }
                }
                .padding(.vertical, CSSpacing.md)
            }
            .background(Color.csBackground)
            .navigationTitle("Incident Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private var severityColor: Color {
        switch incident.severity {
        case "Minor": return .csSuccess
        case "Moderate": return .csWarning
        case "Serious": return .orange
        case "Critical": return .csDanger
        default: return .csTextSecondary
        }
    }
}

// MARK: - Preview

#Preview {
    EmergencySOSView()
        .environmentObject(NotificationManager.shared)
        .environmentObject(DataManager.shared)
}
