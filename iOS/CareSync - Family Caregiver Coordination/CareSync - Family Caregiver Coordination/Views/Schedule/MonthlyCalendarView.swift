//
//  MonthlyCalendarView.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI

struct MonthlyCalendarView: View {
    let careRecipient: CareRecipient?
    @EnvironmentObject var dataManager: DataManager
    
    @State private var selectedMonth = Date()
    @State private var shifts: [Shift] = []
    @State private var selectedDate: Date?
    @State private var showingDayDetail = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Month Navigation
            MonthNavigationBar(selectedMonth: $selectedMonth)
            
            // Weekday Headers
            WeekdayLabels()
            
            // Calendar Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 1), count: 7), spacing: 1) {
                ForEach(calendarDays, id: \.self) { date in
                    MonthDayCell(
                        date: date,
                        shifts: shiftsForDate(date),
                        isCurrentMonth: isInCurrentMonth(date),
                        isToday: Calendar.current.isDateInToday(date)
                    )
                    .onTapGesture {
                        selectedDate = date
                        showingDayDetail = true
                    }
                }
            }
            .background(Color.csSurfaceSecondary)
            
            // Coverage Summary
            CoverageSummaryCard(shifts: shifts, careRecipient: careRecipient)
                .padding(CSSpacing.md)
            
            Spacer()
        }
        .background(Color.csBackground)
        .onAppear {
            loadShifts()
        }
        .onChange(of: selectedMonth) { _, _ in
            loadShifts()
        }
        .sheet(isPresented: $showingDayDetail) {
            if let date = selectedDate {
                DayDetailView(date: date, shifts: shiftsForDate(date), careRecipient: careRecipient)
            }
        }
    }
    
    private var calendarDays: [Date] {
        let calendar = Calendar.current
        
        // Get first day of month
        let components = calendar.dateComponents([.year, .month], from: selectedMonth)
        guard let firstOfMonth = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: selectedMonth) else {
            return []
        }
        
        // Get weekday of first day (0 = Sunday in US locale)
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth) - 1
        
        // Calculate days to show (including padding)
        var days: [Date] = []
        
        // Add padding days from previous month
        for offset in (0..<firstWeekday).reversed() {
            if let date = calendar.date(byAdding: .day, value: -(offset + 1), to: firstOfMonth) {
                days.append(date)
            }
        }
        
        // Add days of current month
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                days.append(date)
            }
        }
        
        // Add padding days for next month to complete the grid
        while days.count < 42 { // 6 weeks
            if let lastDay = days.last,
               let nextDay = calendar.date(byAdding: .day, value: 1, to: lastDay) {
                days.append(nextDay)
            } else {
                break
            }
        }
        
        return days
    }
    
    private func isInCurrentMonth(_ date: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(date, equalTo: selectedMonth, toGranularity: .month)
    }
    
    private func shiftsForDate(_ date: Date) -> [Shift] {
        let calendar = Calendar.current
        return shifts.filter { shift in
            guard let startTime = shift.startTime else { return false }
            return calendar.isDate(startTime, inSameDayAs: date)
        }
    }
    
    private func loadShifts() {
        guard let careRecipient = careRecipient else { return }
        let calendar = Calendar.current
        
        let components = calendar.dateComponents([.year, .month], from: selectedMonth)
        guard let firstOfMonth = calendar.date(from: components),
              let lastOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: firstOfMonth) else {
            return
        }
        
        shifts = dataManager.fetchShifts(for: careRecipient, from: firstOfMonth, to: lastOfMonth)
    }
}

// MARK: - Month Navigation

struct MonthNavigationBar: View {
    @Binding var selectedMonth: Date
    
    var body: some View {
        HStack {
            Button {
                moveMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.csPrimary)
                    .padding(CSSpacing.sm)
            }
            
            Spacer()
            
            Text(monthYearText)
                .font(.csHeadingMedium)
                .foregroundColor(.csTextPrimary)
            
            Spacer()
            
            Button {
                moveMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(.csPrimary)
                    .padding(CSSpacing.sm)
            }
        }
        .padding(.horizontal, CSSpacing.md)
        .padding(.vertical, CSSpacing.sm)
        .background(Color.csCardBackground)
    }
    
    private var monthYearText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: selectedMonth)
    }
    
    private func moveMonth(by months: Int) {
        if let newDate = Calendar.current.date(byAdding: .month, value: months, to: selectedMonth) {
            selectedMonth = newDate
        }
    }
}

// MARK: - Weekday Labels

struct WeekdayLabels: View {
    private let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    
    var body: some View {
        HStack(spacing: 1) {
            ForEach(weekdays, id: \.self) { day in
                Text(day)
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CSSpacing.xs)
            }
        }
        .background(Color.csCardBackground)
    }
}

// MARK: - Month Day Cell

struct MonthDayCell: View {
    let date: Date
    let shifts: [Shift]
    let isCurrentMonth: Bool
    let isToday: Bool
    
    var body: some View {
        VStack(spacing: 2) {
            // Day number
            Text(dayNumber)
                .font(.csBodySmall)
                .foregroundColor(textColor)
                .frame(width: 24, height: 24)
                .background(
                    Circle()
                        .fill(isToday ? Color.csPrimary : Color.clear)
                )
            
            // Shift indicators
            HStack(spacing: 2) {
                ForEach(shifts.prefix(3), id: \.id) { shift in
                    Circle()
                        .fill(shiftColor(shift))
                        .frame(width: 6, height: 6)
                }
                
                if shifts.count > 3 {
                    Text("+\(shifts.count - 3)")
                        .font(.system(size: 8))
                        .foregroundColor(.csTextTertiary)
                }
            }
            
            if shifts.isEmpty && isCurrentMonth {
                // Gap indicator
                Circle()
                    .stroke(Color.csDanger.opacity(0.3), lineWidth: 1)
                    .frame(width: 6, height: 6)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 56)
        .background(isCurrentMonth ? Color.csCardBackground : Color.csSurfaceSecondary.opacity(0.5))
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private var textColor: Color {
        if isToday {
            return .white
        } else if isCurrentMonth {
            return .csTextPrimary
        } else {
            return .csTextTertiary
        }
    }
    
    private func shiftColor(_ shift: Shift) -> Color {
        guard let status = shift.status else { return .csTextTertiary }
        
        switch status {
        case "confirmed":
            let colorIndex = Int(shift.assignedTo?.colorIndex ?? 0)
            return Color.caregiverColors[colorIndex % Color.caregiverColors.count]
        case "pending":
            return .csWarning
        case "needs_coverage":
            return .csDanger
        default:
            return .csTextTertiary
        }
    }
}

// MARK: - Coverage Summary

struct CoverageSummaryCard: View {
    let shifts: [Shift]
    let careRecipient: CareRecipient?
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.md) {
                HStack {
                    Text("Monthly Summary")
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                    
                    Spacer()
                    
                    if hasImbalance {
                        Text("⚠️ Unbalanced")
                            .font(.csCaption)
                            .foregroundColor(.csWarning)
                    }
                }
                
                // Caregiver Hours
                if let careRecipient = careRecipient {
                    CaregiverHoursBreakdown(careRecipient: careRecipient, shifts: shifts)
                }
            }
        }
    }
    
    private var hasImbalance: Bool {
        // Check if distribution is uneven
        let hoursPerPerson = Dictionary(grouping: shifts) { $0.assignedTo?.id }
            .mapValues { shifts in
                shifts.reduce(0.0) { total, shift in
                    let hours = (shift.endTime?.timeIntervalSince(shift.startTime ?? Date()) ?? 0) / 3600
                    return total + hours
                }
            }
        
        guard let maxHours = hoursPerPerson.values.max(),
              let minHours = hoursPerPerson.values.min(),
              maxHours > 0 else {
            return false
        }
        
        return (maxHours - minHours) / maxHours > 0.5 // More than 50% difference
    }
}

struct CaregiverHoursBreakdown: View {
    let careRecipient: CareRecipient
    let shifts: [Shift]
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        let hoursData = calculateHoursPerCaregiver()
        let totalHours = hoursData.reduce(0) { $0 + $1.hours }
        
        VStack(spacing: CSSpacing.sm) {
            ForEach(hoursData, id: \.caregiverId) { data in
                HStack {
                    CSAvatar(name: data.name, size: 28, colorIndex: data.colorIndex)
                    
                    Text(data.name)
                        .font(.csBodySmall)
                        .foregroundColor(.csTextPrimary)
                    
                    Spacer()
                    
                    Text(String(format: "%.0f hrs", data.hours))
                        .font(.csBodyMedium)
                        .foregroundColor(.csTextSecondary)
                    
                    Text(String(format: "%.0f%%", totalHours > 0 ? (data.hours / totalHours) * 100 : 0))
                        .font(.csCaption)
                        .foregroundColor(.csTextTertiary)
                        .frame(width: 40, alignment: .trailing)
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.csSurfaceSecondary)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.caregiverColors[data.colorIndex % Color.caregiverColors.count])
                            .frame(width: geometry.size.width * CGFloat(totalHours > 0 ? data.hours / totalHours : 0))
                    }
                }
                .frame(height: 4)
            }
        }
    }
    
    private func calculateHoursPerCaregiver() -> [(caregiverId: UUID, name: String, hours: Double, colorIndex: Int)] {
        var hoursDict: [UUID: (name: String, hours: Double, colorIndex: Int)] = [:]
        
        for shift in shifts {
            guard let caregiver = shift.assignedTo,
                  let caregiverId = caregiver.id,
                  let start = shift.startTime,
                  let end = shift.endTime else {
                continue
            }
            
            let hours = end.timeIntervalSince(start) / 3600
            
            if var existing = hoursDict[caregiverId] {
                existing.hours += hours
                hoursDict[caregiverId] = existing
            } else {
                hoursDict[caregiverId] = (
                    name: caregiver.name ?? "Unknown",
                    hours: hours,
                    colorIndex: Int(caregiver.colorIndex)
                )
            }
        }
        
        return hoursDict.map { ($0.key, $0.value.name, $0.value.hours, $0.value.colorIndex) }
            .sorted { $0.2 > $1.2 } // Sort by hours descending
    }
}

// MARK: - Day Detail View

struct DayDetailView: View {
    let date: Date
    let shifts: [Shift]
    let careRecipient: CareRecipient?
    
    @Environment(\.dismiss) var dismiss
    @State private var showingCreateShift = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if shifts.isEmpty {
                    VStack(spacing: CSSpacing.lg) {
                        Spacer()
                        
                        CSEmptyState(
                            icon: "calendar.badge.exclamationmark",
                            title: "No Coverage",
                            message: "No shifts scheduled for this day",
                            buttonTitle: "Add Shift"
                        ) {
                            showingCreateShift = true
                        }
                        
                        Spacer()
                    }
                } else {
                    ScrollView {
                        VStack(spacing: CSSpacing.md) {
                            ForEach(shifts, id: \.id) { shift in
                                ShiftSummaryCard(shift: shift)
                            }
                        }
                        .padding(CSSpacing.md)
                    }
                }
            }
            .background(Color.csBackground)
            .navigationTitle(dateTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingCreateShift = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateShift) {
                CreateShiftView(careRecipient: careRecipient, selectedDate: date)
            }
        }
    }
    
    private var dateTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }
}

struct ShiftSummaryCard: View {
    let shift: Shift
    
    var body: some View {
        CSStatusCard(statusColor: statusColor) {
            HStack(spacing: CSSpacing.md) {
                if let caregiver = shift.assignedTo {
                    CSAvatar(name: caregiver.name ?? "?", colorIndex: Int(caregiver.colorIndex))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(caregiver.name ?? "Unknown")
                            .font(.csBodyLarge)
                            .foregroundColor(.csTextPrimary)
                        
                        if let start = shift.startTime, let end = shift.endTime {
                            Text("\(start.formatted(date: .omitted, time: .shortened)) - \(end.formatted(date: .omitted, time: .shortened))")
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                        }
                    }
                }
                
                Spacer()
                
                StatusBadge(status: shift.status ?? "pending")
            }
        }
    }
    
    private var statusColor: Color {
        switch shift.status {
        case "confirmed": return .csSuccess
        case "pending": return .csWarning
        case "needs_coverage": return .csDanger
        default: return .csTextTertiary
        }
    }
}

// MARK: - Preview

#Preview("Monthly Calendar") {
    MonthlyCalendarView(careRecipient: nil)
        .environmentObject(DataManager.shared)
}
