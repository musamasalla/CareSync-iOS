//
//  ContentView.swift
//  CareSync Watch App
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI

// MARK: - Watch Data Models

struct WatchMedication: Identifiable {
    let id = UUID()
    let name: String
    let dosage: String
    let time: Date
    let isOverdue: Bool
}

struct WatchShift: Identifiable {
    let id = UUID()
    let caregiverName: String
    let startTime: Date
    let endTime: Date
}

// MARK: - Main Content View

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MedicationsWatchView()
                .tag(0)
            
            ShiftWatchView()
                .tag(1)
            
            QuickActionsView()
                .tag(2)
        }
        .tabViewStyle(.verticalPage)
    }
}

// MARK: - Medications Watch View

struct MedicationsWatchView: View {
    @State private var medications: [WatchMedication] = [
        WatchMedication(name: "Lisinopril", dosage: "10mg", time: Date().addingTimeInterval(1800), isOverdue: false),
        WatchMedication(name: "Metformin", dosage: "500mg", time: Date().addingTimeInterval(7200), isOverdue: false),
        WatchMedication(name: "Aspirin", dosage: "81mg", time: Date().addingTimeInterval(-3600), isOverdue: true)
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Header
                    HStack {
                        Image(systemName: "pills.fill")
                            .foregroundColor(.blue)
                        Text("Medications")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Next medication
                    if let next = nextMedication {
                        NextMedicationCard(medication: next)
                    }
                    
                    // Overdue alert
                    if hasOverdue {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text("\(overdueCount) overdue")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.red.opacity(0.2))
                        .cornerRadius(8)
                    }
                    
                    // Medication list
                    ForEach(medications) { med in
                        MedicationWatchRow(medication: med)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var nextMedication: WatchMedication? {
        medications.filter { !$0.isOverdue && $0.time > Date() }.sorted { $0.time < $1.time }.first
    }
    
    private var hasOverdue: Bool {
        medications.contains { $0.isOverdue }
    }
    
    private var overdueCount: Int {
        medications.filter { $0.isOverdue }.count
    }
}

// MARK: - Next Medication Card

struct NextMedicationCard: View {
    let medication: WatchMedication
    
    var body: some View {
        VStack(spacing: 6) {
            Text("NEXT")
                .font(.caption2)
                .foregroundColor(.secondary)
            
            Text(medication.name)
                .font(.headline)
            
            Text(medication.dosage)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(timeString)
                .font(.title3.monospacedDigit())
                .foregroundColor(.orange)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
    }
    
    private var timeString: String {
        let minutes = Int(medication.time.timeIntervalSince(Date()) / 60)
        if minutes < 60 {
            return "in \(minutes)m"
        }
        return "in \(minutes / 60)h \(minutes % 60)m"
    }
}

// MARK: - Medication Watch Row

struct MedicationWatchRow: View {
    let medication: WatchMedication
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(medication.name)
                    .font(.subheadline)
                Text(medication.dosage)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(medication.time.formatted(date: .omitted, time: .shortened))
                .font(.caption.monospacedDigit())
                .foregroundColor(medication.isOverdue ? .red : .orange)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(medication.isOverdue ? .red.opacity(0.15) : .clear)
        .cornerRadius(8)
    }
}

// MARK: - Shift Watch View

struct ShiftWatchView: View {
    @State private var currentShift = WatchShift(
        caregiverName: "You",
        startTime: Date().addingTimeInterval(-7200),
        endTime: Date().addingTimeInterval(14400)
    )
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Header
                HStack {
                    Image(systemName: "calendar.badge.clock")
                        .foregroundColor(.green)
                    Text("On Duty")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Current Shift Card
                VStack(spacing: 8) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.blue)
                    
                    Text(currentShift.caregiverName)
                        .font(.headline)
                    
                    Text("until \(currentShift.endTime.formatted(date: .omitted, time: .shortened))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    // Time remaining
                    Text(timeRemaining)
                        .font(.title3.monospacedDigit())
                        .foregroundColor(.green)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(12)
                
                // Shift Progress
                ProgressView(value: shiftProgress)
                    .tint(.green)
            }
            .padding(.horizontal)
        }
    }
    
    private var timeRemaining: String {
        let remaining = Int(currentShift.endTime.timeIntervalSince(Date()) / 60)
        let hours = remaining / 60
        let minutes = remaining % 60
        return "\(hours)h \(minutes)m left"
    }
    
    private var shiftProgress: Double {
        let total = currentShift.endTime.timeIntervalSince(currentShift.startTime)
        let elapsed = Date().timeIntervalSince(currentShift.startTime)
        return min(max(elapsed / total, 0), 1)
    }
}

// MARK: - Quick Actions View

struct QuickActionsView: View {
    @State private var showingAlert = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Header
                HStack {
                    Image(systemName: "hand.tap.fill")
                        .foregroundColor(.purple)
                    Text("Quick Actions")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // SOS Button
                Button(role: .destructive) {
                    showingAlert = true
                } label: {
                    HStack {
                        Image(systemName: "sos")
                            .font(.title3)
                        Text("Emergency SOS")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.red)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .alert("Send SOS Alert?", isPresented: $showingAlert) {
                    Button("Cancel", role: .cancel) {}
                    Button("Send SOS", role: .destructive) {
                        sendSOS()
                    }
                } message: {
                    Text("This will notify all caregivers immediately.")
                }
                
                // Log Medication
                Button {
                    // Log medication
                } label: {
                    ActionButton(icon: "checkmark.circle.fill", title: "Log Medication", color: .blue)
                }
                
                // Report Incident
                Button {
                    // Report incident
                } label: {
                    ActionButton(icon: "exclamationmark.triangle.fill", title: "Report Incident", color: .orange)
                }
                
                // Call Primary
                Button {
                    // Call primary caregiver
                } label: {
                    ActionButton(icon: "phone.fill", title: "Call Primary", color: .green)
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func sendSOS() {
        // Send SOS notification
    }
}

// MARK: - Action Button

struct ActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(title)
                .font(.subheadline)
                .foregroundColor(.primary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(10)
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
