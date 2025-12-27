//
//  VitalSignsViews.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI
import Charts

// MARK: - Vital Types

enum VitalType: String, CaseIterable {
    case bloodPressure = "Blood Pressure"
    case heartRate = "Heart Rate"
    case bloodGlucose = "Blood Glucose"
    case weight = "Weight"
    case temperature = "Temperature"
    case oxygenSaturation = "Oxygen (SpO2)"
    
    var icon: String {
        switch self {
        case .bloodPressure: return "heart.fill"
        case .heartRate: return "waveform.path.ecg"
        case .bloodGlucose: return "drop.fill"
        case .weight: return "scalemass.fill"
        case .temperature: return "thermometer"
        case .oxygenSaturation: return "lungs.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .bloodPressure: return .red
        case .heartRate: return .pink
        case .bloodGlucose: return .purple
        case .weight: return .blue
        case .temperature: return .orange
        case .oxygenSaturation: return .cyan
        }
    }
    
    var unit: String {
        switch self {
        case .bloodPressure: return "mmHg"
        case .heartRate: return "BPM"
        case .bloodGlucose: return "mg/dL"
        case .weight: return "lbs"
        case .temperature: return "°F"
        case .oxygenSaturation: return "%"
        }
    }
    
    var normalRange: String {
        switch self {
        case .bloodPressure: return "120/80 or less"
        case .heartRate: return "60-100"
        case .bloodGlucose: return "70-100 (fasting)"
        case .weight: return "Varies"
        case .temperature: return "97.8-99.1"
        case .oxygenSaturation: return "95-100"
        }
    }
    
    var hasSecondaryValue: Bool {
        return self == .bloodPressure
    }
}

// MARK: - Log Vital Sign View

struct LogVitalSignView: View {
    let careRecipient: CareRecipient?
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    @State private var selectedType: VitalType = .bloodPressure
    @State private var primaryValue: String = ""
    @State private var secondaryValue: String = ""
    @State private var notes: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Vital Type") {
                    Picker("Type", selection: $selectedType) {
                        ForEach(VitalType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }
                
                Section("Reading") {
                    HStack {
                        if selectedType.hasSecondaryValue {
                            TextField("Systolic", text: $primaryValue)
                                .keyboardType(.numberPad)
                                .frame(maxWidth: 100)
                            
                            Text("/")
                                .foregroundColor(.csTextSecondary)
                            
                            TextField("Diastolic", text: $secondaryValue)
                                .keyboardType(.numberPad)
                                .frame(maxWidth: 100)
                        } else {
                            TextField("Value", text: $primaryValue)
                                .keyboardType(.decimalPad)
                        }
                        
                        Spacer()
                        
                        Text(selectedType.unit)
                            .foregroundColor(.csTextSecondary)
                    }
                    
                    Text("Normal range: \(selectedType.normalRange)")
                        .font(.csCaption)
                        .foregroundColor(.csTextTertiary)
                }
                
                Section("Notes (Optional)") {
                    TextField("Any observations...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                if let value = Double(primaryValue), isAbnormal(value: value, type: selectedType) {
                    Section {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.csWarning)
                            Text("This reading is outside the normal range")
                                .font(.csBodyMedium)
                                .foregroundColor(.csWarning)
                        }
                    }
                }
            }
            .navigationTitle("Log Vital Sign")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveVitalSign()
                    }
                    .disabled(primaryValue.isEmpty)
                }
            }
        }
    }
    
    private func isAbnormal(value: Double, type: VitalType) -> Bool {
        switch type {
        case .bloodPressure:
            return value > 140 || value < 90
        case .heartRate:
            return value > 100 || value < 60
        case .bloodGlucose:
            return value > 140 || value < 70
        case .temperature:
            return value > 99.5 || value < 97.0
        case .oxygenSaturation:
            return value < 95
        case .weight:
            return false // Weight doesn't have a universal "abnormal" range
        }
    }
    
    private func saveVitalSign() {
        guard let careRecipient = careRecipient,
              let value = Double(primaryValue),
              let caregiver = dataManager.fetchCurrentCaregiver() else { return }
        
        let secondary: Double? = selectedType.hasSecondaryValue ? Double(secondaryValue) : nil
        
        _ = dataManager.createVitalSign(
            type: selectedType.rawValue,
            value: value,
            secondaryValue: secondary,
            careRecipient: careRecipient,
            recordedBy: caregiver,
            notes: notes.isEmpty ? nil : notes
        )
        
        dismiss()
    }
}

// MARK: - Vitals Dashboard View

struct VitalsDashboardView: View {
    let careRecipient: CareRecipient?
    
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedType: VitalType = .bloodPressure
    @State private var showingLogSheet = false
    @State private var vitalSigns: [VitalSign] = []
    @State private var timeRange: TimeRange = .week
    
    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case threeMonths = "3 Months"
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.md) {
                // Quick Stats Cards
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: CSSpacing.sm) {
                    ForEach(VitalType.allCases, id: \.self) { type in
                        VitalQuickCard(
                            type: type,
                            latestReading: getLatestReading(for: type),
                            isSelected: selectedType == type
                        )
                        .onTapGesture {
                            selectedType = type
                            loadVitals()
                        }
                    }
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Time Range Picker
                Picker("Time Range", selection: $timeRange) {
                    ForEach(TimeRange.allCases, id: \.self) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, CSSpacing.md)
                .onChange(of: timeRange) { _ in
                    loadVitals()
                }
                
                // Chart
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.sm) {
                        HStack {
                            Image(systemName: selectedType.icon)
                                .foregroundColor(selectedType.color)
                            Text(selectedType.rawValue)
                                .font(.csHeadingSmall)
                            Spacer()
                            Text(selectedType.unit)
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                        }
                        
                        if filteredVitals.isEmpty {
                            CSEmptyState(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "No Data",
                                message: "Log your first \(selectedType.rawValue) reading"
                            )
                            .frame(height: 200)
                        } else {
                            VitalChart(vitals: filteredVitals, type: selectedType)
                                .frame(height: 200)
                        }
                    }
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Recent Readings
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.sm) {
                        Text("Recent Readings")
                            .font(.csHeadingSmall)
                        
                        if filteredVitals.isEmpty {
                            Text("No readings yet")
                                .font(.csBodyMedium)
                                .foregroundColor(.csTextSecondary)
                        } else {
                            ForEach(filteredVitals.prefix(5), id: \.id) { vital in
                                VitalReadingRow(vital: vital, type: selectedType)
                            }
                        }
                    }
                }
                .padding(.horizontal, CSSpacing.md)
            }
            .padding(.vertical, CSSpacing.md)
        }
        .background(Color.csBackground)
        .navigationTitle("Vitals")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingLogSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.csPrimary)
                }
            }
        }
        .sheet(isPresented: $showingLogSheet) {
            LogVitalSignView(careRecipient: careRecipient)
        }
        .onAppear {
            loadVitals()
        }
    }
    
    private var filteredVitals: [VitalSign] {
        vitalSigns.filter { $0.type == selectedType.rawValue }
    }
    
    private func getLatestReading(for type: VitalType) -> VitalSign? {
        vitalSigns.first { $0.type == type.rawValue }
    }
    
    private func loadVitals() {
        guard let careRecipient = careRecipient else { return }
        vitalSigns = dataManager.fetchVitalSigns(for: careRecipient, limit: 100)
    }
}

// MARK: - Vital Quick Card

struct VitalQuickCard: View {
    let type: VitalType
    let latestReading: VitalSign?
    let isSelected: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: CSSpacing.xs) {
            HStack {
                Image(systemName: type.icon)
                    .font(.title3)
                    .foregroundColor(type.color)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.csPrimary)
                }
            }
            
            Text(type.rawValue)
                .font(.csCaption)
                .foregroundColor(.csTextSecondary)
                .lineLimit(1)
            
            if let vital = latestReading {
                if type.hasSecondaryValue {
                    Text("\(Int(vital.value))/\(Int(vital.secondaryValue))")
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                } else {
                    Text(String(format: "%.1f", vital.value))
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                }
                
                if let recordedAt = vital.recordedAt {
                    Text(recordedAt.formatted(.relative(presentation: .named)))
                        .font(.csCaption)
                        .foregroundColor(.csTextTertiary)
                }
            } else {
                Text("--")
                    .font(.csHeadingSmall)
                    .foregroundColor(.csTextTertiary)
                Text("No data")
                    .font(.csCaption)
                    .foregroundColor(.csTextTertiary)
            }
        }
        .padding(CSSpacing.sm)
        .background(isSelected ? Color.csPrimary.opacity(0.1) : Color.csSurfaceSecondary)
        .cornerRadius(CSRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: CSRadius.medium)
                .stroke(isSelected ? Color.csPrimary : Color.clear, lineWidth: 2)
        )
    }
}

// MARK: - Vital Chart

struct VitalChart: View {
    let vitals: [VitalSign]
    let type: VitalType
    
    var body: some View {
        Chart {
            ForEach(vitals.sorted(by: { ($0.recordedAt ?? Date()) < ($1.recordedAt ?? Date()) }), id: \.id) { vital in
                LineMark(
                    x: .value("Date", vital.recordedAt ?? Date()),
                    y: .value("Value", vital.value)
                )
                .foregroundStyle(type.color)
                .symbol(Circle())
                
                PointMark(
                    x: .value("Date", vital.recordedAt ?? Date()),
                    y: .value("Value", vital.value)
                )
                .foregroundStyle(type.color)
            }
        }
        .chartYScale(domain: yAxisDomain)
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
            }
        }
    }
    
    private var yAxisDomain: ClosedRange<Double> {
        let values = vitals.map { $0.value }
        guard let min = values.min(), let max = values.max() else {
            return 0...100
        }
        let padding = (max - min) * 0.1
        return (min - padding)...(max + padding)
    }
}

// MARK: - Vital Reading Row

struct VitalReadingRow: View {
    let vital: VitalSign
    let type: VitalType
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                if type.hasSecondaryValue {
                    Text("\(Int(vital.value))/\(Int(vital.secondaryValue)) \(type.unit)")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextPrimary)
                } else {
                    Text("\(String(format: "%.1f", vital.value)) \(type.unit)")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextPrimary)
                }
                
                if let date = vital.recordedAt {
                    Text(date.formatted(date: .abbreviated, time: .shortened))
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
            }
            
            Spacer()
            
            if let notes = vital.notes, !notes.isEmpty {
                Image(systemName: "note.text")
                    .foregroundColor(.csTextTertiary)
            }
            
            // Status indicator
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
        }
        .padding(CSSpacing.sm)
        .background(Color.csSurfaceSecondary.opacity(0.5))
        .cornerRadius(CSRadius.small)
    }
    
    private var statusColor: Color {
        switch type {
        case .bloodPressure:
            return vital.value > 140 || vital.value < 90 ? .csWarning : .csSuccess
        case .heartRate:
            return vital.value > 100 || vital.value < 60 ? .csWarning : .csSuccess
        case .bloodGlucose:
            return vital.value > 140 || vital.value < 70 ? .csWarning : .csSuccess
        case .temperature:
            return vital.value > 99.5 || vital.value < 97.0 ? .csWarning : .csSuccess
        case .oxygenSaturation:
            return vital.value < 95 ? .csDanger : .csSuccess
        case .weight:
            return .csSuccess
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        VitalsDashboardView(careRecipient: nil)
            .environmentObject(DataManager.shared)
    }
}
