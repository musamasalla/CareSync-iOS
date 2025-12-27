//
//  CareSync_Widget.swift
//  CareSync Widget
//
//  Created by CareSync Team on 2025/12/27.
//

import WidgetKit
import SwiftUI

// MARK: - Widget Entry

struct CareSyncEntry: TimelineEntry {
    let date: Date
    let nextMedication: MedicationInfo?
    let currentShift: ShiftInfo?
    let upcomingMeds: [MedicationInfo]
}

struct MedicationInfo: Identifiable {
    let id = UUID()
    let name: String
    let time: Date
    let dosage: String
    let icon: String
}

struct ShiftInfo {
    let caregiverName: String
    let startTime: Date
    let endTime: Date
    let isOnDuty: Bool
}

// MARK: - Timeline Provider

struct CareSyncProvider: TimelineProvider {
    func placeholder(in context: Context) -> CareSyncEntry {
        sampleEntry
    }
    
    func getSnapshot(in context: Context, completion: @escaping (CareSyncEntry) -> Void) {
        completion(sampleEntry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<CareSyncEntry>) -> Void) {
        // In a real app, fetch from shared data store
        var entries: [CareSyncEntry] = []
        
        let currentDate = Date()
        
        // Generate entries for the next few hours
        for hourOffset in 0..<3 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            let entry = CareSyncEntry(
                date: entryDate,
                nextMedication: sampleMedication,
                currentShift: sampleShift,
                upcomingMeds: sampleMedications
            )
            entries.append(entry)
        }
        
        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
    
    // Sample data
    private var sampleEntry: CareSyncEntry {
        CareSyncEntry(
            date: Date(),
            nextMedication: sampleMedication,
            currentShift: sampleShift,
            upcomingMeds: sampleMedications
        )
    }
    
    private var sampleMedication: MedicationInfo {
        MedicationInfo(
            name: "Lisinopril",
            time: Calendar.current.date(byAdding: .minute, value: 30, to: Date())!,
            dosage: "10mg",
            icon: "pills.fill"
        )
    }
    
    private var sampleShift: ShiftInfo {
        ShiftInfo(
            caregiverName: "You",
            startTime: Calendar.current.date(byAdding: .hour, value: -2, to: Date())!,
            endTime: Calendar.current.date(byAdding: .hour, value: 4, to: Date())!,
            isOnDuty: true
        )
    }
    
    private var sampleMedications: [MedicationInfo] {
        [
            MedicationInfo(name: "Lisinopril", time: Calendar.current.date(byAdding: .minute, value: 30, to: Date())!, dosage: "10mg", icon: "pills.fill"),
            MedicationInfo(name: "Metformin", time: Calendar.current.date(byAdding: .hour, value: 2, to: Date())!, dosage: "500mg", icon: "pills.circle.fill"),
            MedicationInfo(name: "Aspirin", time: Calendar.current.date(byAdding: .hour, value: 4, to: Date())!, dosage: "81mg", icon: "pill.fill")
        ]
    }
}

// MARK: - Widget Views

struct CareSyncWidgetEntryView: View {
    let entry: CareSyncEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Small Widget

struct SmallWidgetView: View {
    let entry: CareSyncEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack {
                Image(systemName: "heart.circle.fill")
                    .font(.title2)
                    .foregroundColor(.pink)
                Text("CareSync")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Next Medication
            if let med = entry.nextMedication {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Next Medication")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 6) {
                        Image(systemName: med.icon)
                            .font(.headline)
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 1) {
                            Text(med.name)
                                .font(.subheadline.bold())
                                .lineLimit(1)
                            Text(med.dosage)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Text(timeUntil(med.time))
                        .font(.caption.bold())
                        .foregroundColor(.orange)
                }
            } else {
                VStack(alignment: .leading) {
                    Text("No medications")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("scheduled")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
    }
    
    private func timeUntil(_ date: Date) -> String {
        let minutes = Calendar.current.dateComponents([.minute], from: Date(), to: date).minute ?? 0
        if minutes < 60 {
            return "in \(minutes) min"
        } else {
            let hours = minutes / 60
            return "in \(hours) hr"
        }
    }
}

// MARK: - Medium Widget

struct MediumWidgetView: View {
    let entry: CareSyncEntry
    
    var body: some View {
        HStack(spacing: 12) {
            // Left: Shift info
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "heart.circle.fill")
                        .font(.title2)
                        .foregroundColor(.pink)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("CareSync")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        
                        if let shift = entry.currentShift, shift.isOnDuty {
                            Text("On Duty")
                                .font(.caption2.bold())
                                .foregroundColor(.green)
                        }
                    }
                }
                
                Spacer()
                
                if let shift = entry.currentShift {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Current Shift")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(shift.caregiverName)
                            .font(.subheadline.bold())
                        Text("until \(shift.endTime.formatted(date: .omitted, time: .shortened))")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
            
            // Right: Medications
            VStack(alignment: .leading, spacing: 6) {
                Text("Upcoming Meds")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                
                ForEach(entry.upcomingMeds.prefix(3)) { med in
                    HStack(spacing: 6) {
                        Image(systemName: med.icon)
                            .font(.caption)
                            .foregroundColor(.blue)
                        
                        Text(med.name)
                            .font(.caption)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Text(med.time.formatted(date: .omitted, time: .shortened))
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
    }
}

// MARK: - Large Widget

struct LargeWidgetView: View {
    let entry: CareSyncEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "heart.circle.fill")
                    .font(.title)
                    .foregroundColor(.pink)
                
                VStack(alignment: .leading) {
                    Text("CareSync")
                        .font(.headline)
                    Text("Family Caregiver Coordination")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let shift = entry.currentShift, shift.isOnDuty {
                    Text("ON DUTY")
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.green.opacity(0.2))
                        .foregroundColor(.green)
                        .cornerRadius(4)
                }
            }
            
            Divider()
            
            // Current Shift
            if let shift = entry.currentShift {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Shift")
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(.blue)
                        Text(shift.caregiverName)
                            .font(.subheadline.bold())
                        Spacer()
                        Text("\(shift.startTime.formatted(date: .omitted, time: .shortened)) - \(shift.endTime.formatted(date: .omitted, time: .shortened))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Divider()
            
            // Medications
            VStack(alignment: .leading, spacing: 8) {
                Text("Today's Medications")
                    .font(.caption.bold())
                    .foregroundColor(.secondary)
                
                ForEach(entry.upcomingMeds) { med in
                    HStack(spacing: 10) {
                        Image(systemName: med.icon)
                            .font(.subheadline)
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(med.name)
                                .font(.subheadline)
                            Text(med.dosage)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text(med.time.formatted(date: .omitted, time: .shortened))
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.orange.opacity(0.2))
                            .foregroundColor(.orange)
                            .cornerRadius(4)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

// MARK: - Widget Definition

struct CareSync_Widget: Widget {
    let kind: String = "CareSync_Widget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CareSyncProvider()) { entry in
            CareSyncWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("CareSync")
        .description("View upcoming medications and shift info at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    CareSync_Widget()
} timeline: {
    CareSyncEntry(
        date: .now,
        nextMedication: MedicationInfo(name: "Lisinopril", time: Date().addingTimeInterval(1800), dosage: "10mg", icon: "pills.fill"),
        currentShift: ShiftInfo(caregiverName: "You", startTime: Date().addingTimeInterval(-7200), endTime: Date().addingTimeInterval(14400), isOnDuty: true),
        upcomingMeds: []
    )
}

#Preview(as: .systemMedium) {
    CareSync_Widget()
} timeline: {
    CareSyncEntry(
        date: .now,
        nextMedication: MedicationInfo(name: "Lisinopril", time: Date().addingTimeInterval(1800), dosage: "10mg", icon: "pills.fill"),
        currentShift: ShiftInfo(caregiverName: "You", startTime: Date().addingTimeInterval(-7200), endTime: Date().addingTimeInterval(14400), isOnDuty: true),
        upcomingMeds: [
            MedicationInfo(name: "Lisinopril", time: Date().addingTimeInterval(1800), dosage: "10mg", icon: "pills.fill"),
            MedicationInfo(name: "Metformin", time: Date().addingTimeInterval(7200), dosage: "500mg", icon: "pills.circle.fill"),
            MedicationInfo(name: "Aspirin", time: Date().addingTimeInterval(14400), dosage: "81mg", icon: "pill.fill")
        ]
    )
}
