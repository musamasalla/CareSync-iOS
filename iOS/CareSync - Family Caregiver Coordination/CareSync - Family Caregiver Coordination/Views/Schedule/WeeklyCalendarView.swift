//
//  WeeklyCalendarView.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI

struct WeeklyCalendarView: View {
    let careRecipient: CareRecipient?
    @EnvironmentObject var dataManager: DataManager
    
    @State private var selectedDate = Date()
    @State private var shifts: [Shift] = []
    @State private var showingCreateShift = false
    @State private var selectedShift: Shift?
    
    private let shiftSlots = ["Morning", "Afternoon", "Evening", "Overnight"]
    private let slotTimeRanges = [
        "Morning": (6, 12),
        "Afternoon": (12, 18),
        "Evening": (18, 24),
        "Overnight": (0, 6)
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Week Navigation
            WeekNavigationBar(selectedDate: $selectedDate)
            
            // Days Header
            WeekDaysHeader(weekDates: weekDates)
            
            // Shift Grid
            ScrollView {
                VStack(spacing: 1) {
                    ForEach(shiftSlots, id: \.self) { slot in
                        ShiftSlotRow(
                            slot: slot,
                            weekDates: weekDates,
                            shifts: shifts,
                            onTapSlot: { date in
                                // Create shift for this slot
                                showingCreateShift = true
                            },
                            onTapShift: { shift in
                                selectedShift = shift
                            }
                        )
                    }
                }
                .background(Color.csSurfaceSecondary)
                
                // Legend & Stats
                ShiftLegend(shifts: shifts, selectedDate: selectedDate, careRecipient: careRecipient)
                    .padding(CSSpacing.md)
            }
        }
        .background(Color.csBackground)
        .onAppear {
            loadShifts()
        }
        .onChange(of: selectedDate) { _, _ in
            loadShifts()
        }
        .sheet(isPresented: $showingCreateShift) {
            CreateShiftView(careRecipient: careRecipient, selectedDate: selectedDate)
        }
        .sheet(item: $selectedShift) { shift in
            ShiftDetailView(shift: shift)
        }
    }
    
    private var weekDates: [Date] {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)) ?? selectedDate
        
        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: startOfWeek)
        }
    }
    
    private func loadShifts() {
        guard let careRecipient = careRecipient else { return }
        let calendar = Calendar.current
        let startOfWeek = weekDates.first ?? Date()
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek) ?? Date()
        
        shifts = dataManager.fetchShifts(for: careRecipient, from: startOfWeek, to: endOfWeek)
    }
}

// MARK: - Week Navigation

struct WeekNavigationBar: View {
    @Binding var selectedDate: Date
    
    var body: some View {
        HStack {
            Button {
                moveWeek(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.csPrimary)
                    .padding(CSSpacing.sm)
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(weekRangeText)
                    .font(.csHeadingSmall)
                    .foregroundColor(.csTextPrimary)
                
                if isCurrentWeek {
                    Text("This Week")
                        .font(.csCaption)
                        .foregroundColor(.csPrimary)
                }
            }
            
            Spacer()
            
            Button {
                moveWeek(by: 1)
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
    
    private var weekRangeText: String {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)) ?? selectedDate
        let endOfWeek = calendar.date(byAdding: .day, value: 6, to: startOfWeek) ?? selectedDate
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        
        return "\(formatter.string(from: startOfWeek)) - \(formatter.string(from: endOfWeek))"
    }
    
    private var isCurrentWeek: Bool {
        let calendar = Calendar.current
        return calendar.isDate(selectedDate, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    private func moveWeek(by weeks: Int) {
        if let newDate = Calendar.current.date(byAdding: .weekOfYear, value: weeks, to: selectedDate) {
            selectedDate = newDate
        }
    }
}

// MARK: - Week Days Header

struct WeekDaysHeader: View {
    let weekDates: [Date]
    
    var body: some View {
        HStack(spacing: 1) {
            // Time column header
            Text("")
                .frame(width: 70)
            
            ForEach(weekDates, id: \.self) { date in
                DayHeaderCell(date: date)
            }
        }
        .background(Color.csCardBackground)
    }
}

struct DayHeaderCell: View {
    let date: Date
    
    var body: some View {
        let calendar = Calendar.current
        let isToday = calendar.isDateInToday(date)
        
        VStack(spacing: 2) {
            Text(dayOfWeek)
                .font(.csCaption)
                .foregroundColor(isToday ? .csPrimary : .csTextSecondary)
            
            Text(dayNumber)
                .font(.csHeadingSmall)
                .foregroundColor(isToday ? .white : .csTextPrimary)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(isToday ? Color.csPrimary : Color.clear)
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, CSSpacing.sm)
    }
    
    private var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date).uppercased()
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
}

// MARK: - Shift Slot Row

struct ShiftSlotRow: View {
    let slot: String
    let weekDates: [Date]
    let shifts: [Shift]
    let onTapSlot: (Date) -> Void
    let onTapShift: (Shift) -> Void
    
    var body: some View {
        HStack(spacing: 1) {
            // Time label
            Text(slot)
                .font(.csCaption)
                .foregroundColor(.csTextSecondary)
                .frame(width: 70)
                .padding(.vertical, CSSpacing.md)
                .background(Color.csCardBackground)
            
            // Day cells
            ForEach(weekDates, id: \.self) { date in
                ShiftCell(
                    shift: shiftForSlot(date: date, slot: slot),
                    onTapEmpty: { onTapSlot(date) },
                    onTapShift: onTapShift
                )
            }
        }
    }
    
    private func shiftForSlot(date: Date, slot: String) -> Shift? {
        let calendar = Calendar.current
        
        return shifts.first { shift in
            guard let startTime = shift.startTime else { return false }
            
            // Check if same day
            guard calendar.isDate(startTime, inSameDayAs: date) else { return false }
            
            // Check if matches slot
            let hour = calendar.component(.hour, from: startTime)
            switch slot {
            case "Morning": return hour >= 6 && hour < 12
            case "Afternoon": return hour >= 12 && hour < 18
            case "Evening": return hour >= 18 && hour < 24
            case "Overnight": return hour >= 0 && hour < 6
            default: return false
            }
        }
    }
}

// MARK: - Shift Cell

struct ShiftCell: View {
    let shift: Shift?
    let onTapEmpty: () -> Void
    let onTapShift: (Shift) -> Void
    
    var body: some View {
        Group {
            if let shift = shift {
                FilledShiftCell(shift: shift)
                    .onTapGesture { onTapShift(shift) }
            } else {
                EmptyShiftCell()
                    .onTapGesture { onTapEmpty() }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 60)
    }
}

struct FilledShiftCell: View {
    let shift: Shift
    
    var body: some View {
        let caregiver = shift.assignedTo
        let colorIndex = Int(caregiver?.colorIndex ?? 0)
        let status = shift.status ?? "confirmed"
        
        VStack(spacing: 2) {
            CSAvatar(
                name: caregiver?.name ?? "?",
                imageData: caregiver?.photoData,
                size: 28,
                colorIndex: colorIndex
            )
            
            Text(caregiver?.name?.prefix(6) ?? "")
                .font(.system(size: 10))
                .foregroundColor(.csTextPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundColor(for: status, colorIndex: colorIndex))
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(borderColor(for: status), lineWidth: status == "needs_coverage" ? 2 : 0)
        )
    }
    
    private func backgroundColor(for status: String, colorIndex: Int) -> Color {
        switch status {
        case "confirmed":
            return Color.caregiverColors[colorIndex % Color.caregiverColors.count].opacity(0.2)
        case "pending":
            return Color.csPending.opacity(0.2)
        case "needs_coverage":
            return Color.csDanger.opacity(0.1)
        default:
            return Color.csCardBackground
        }
    }
    
    private func borderColor(for status: String) -> Color {
        switch status {
        case "needs_coverage":
            return .csDanger
        default:
            return .clear
        }
    }
}

struct EmptyShiftCell: View {
    var body: some View {
        VStack {
            Image(systemName: "plus")
                .font(.caption)
                .foregroundColor(.csTextTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.csCardBackground)
    }
}

// MARK: - Shift Legend

struct ShiftLegend: View {
    let shifts: [Shift]
    let selectedDate: Date
    let careRecipient: CareRecipient?
    
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var notificationManager: NotificationManager
    
    @State private var showingCopyConfirmation = false
    @State private var showingBackupAlert = false
    @State private var copiedCount = 0
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.md) {
                Text("This Week's Coverage")
                    .font(.csHeadingSmall)
                    .foregroundColor(.csTextPrimary)
                
                // Coverage stats
                HStack(spacing: CSSpacing.lg) {
                    StatBox(value: "\(shifts.count)", label: "Shifts")
                    StatBox(value: "\(confirmedCount)", label: "Confirmed")
                    StatBox(value: "\(pendingCount)", label: "Pending", color: .csWarning)
                    StatBox(value: "\(gapsCount)", label: "Gaps", color: .csDanger)
                }
                
                // Quick actions
                HStack(spacing: CSSpacing.sm) {
                    Button {
                        copyWeekToNextWeek()
                    } label: {
                        Label("Copy to Next Week", systemImage: "doc.on.doc")
                            .font(.csCaption)
                    }
                    .buttonStyle(CSSmallButtonStyle(color: .csSecondary))
                    
                    Spacer()
                    
                    Button {
                        showingBackupAlert = true
                    } label: {
                        Label("Need Backup", systemImage: "bell.badge")
                            .font(.csCaption)
                    }
                    .buttonStyle(CSSmallButtonStyle(color: .csWarning))
                }
            }
        }
        .alert("Week Copied!", isPresented: $showingCopyConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("\(copiedCount) shifts have been copied to next week.")
        }
        .alert("Request Backup?", isPresented: $showingBackupAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Send to Everyone", role: .destructive) {
                sendBackupRequest()
            }
        } message: {
            Text("This will notify all caregivers that you need help covering shifts this week.")
        }
    }
    
    private var confirmedCount: Int {
        shifts.filter { $0.status == "confirmed" }.count
    }
    
    private var pendingCount: Int {
        shifts.filter { $0.status == "pending" }.count
    }
    
    private var gapsCount: Int {
        // Simplified - count slots without shifts
        return max(0, 28 - shifts.count) // 7 days * 4 slots
    }
    
    private func copyWeekToNextWeek() {
        guard let careRecipient = careRecipient else { return }
        
        var copied = 0
        let calendar = Calendar.current
        
        for shift in shifts {
            guard let startTime = shift.startTime,
                  let endTime = shift.endTime,
                  let assignedTo = shift.assignedTo else { continue }
            
            // Add 7 days to shift times
            if let newStartTime = calendar.date(byAdding: .day, value: 7, to: startTime),
               let newEndTime = calendar.date(byAdding: .day, value: 7, to: endTime) {
                
                _ = dataManager.createShift(
                    startTime: newStartTime,
                    endTime: newEndTime,
                    assignedTo: assignedTo,
                    careRecipient: careRecipient,
                    status: "pending",
                    isRecurring: false,
                    recurringPattern: nil,
                    specialInstructions: shift.specialInstructions,
                    location: shift.location
                )
                copied += 1
            }
        }
        
        copiedCount = copied
        showingCopyConfirmation = true
    }
    
    private func sendBackupRequest() {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)) ?? selectedDate
        let dateStr = startOfWeek.formatted(date: .abbreviated, time: .omitted)
        
        notificationManager.sendLocalNotification(
            title: "📅 Help Needed This Week",
            body: "The care schedule for the week of \(dateStr) needs more coverage. Can you help?",
            category: "SHIFT_BACKUP"
        )
    }
}

struct StatBox: View {
    let value: String
    let label: String
    var color: Color = .csPrimary
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.csHeadingMedium)
                .foregroundColor(color)
            
            Text(label)
                .font(.csCaption)
                .foregroundColor(.csTextSecondary)
        }
    }
}

// MARK: - Create Shift View

struct CreateShiftView: View {
    let careRecipient: CareRecipient?
    let selectedDate: Date
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var selectedCaregiver: Caregiver?
    @State private var caregivers: [Caregiver] = []
    @State private var isRecurring = false
    @State private var recurringPattern = "Weekly"
    @State private var specialInstructions = ""
    @State private var location = ""
    
    private let recurringOptions = ["Daily", "Weekly", "Bi-weekly", "Monthly"]
    
    var body: some View {
        NavigationStack {
            Form {
                // Date & Time
                Section("Date & Time") {
                    DatePicker("Start Time", selection: $startTime)
                    DatePicker("End Time", selection: $endTime)
                }
                
                // Assign Caregiver
                Section("Assign To") {
                    if caregivers.isEmpty {
                        Text("No caregivers in care circle")
                            .foregroundColor(.csTextSecondary)
                    } else {
                        ForEach(caregivers, id: \.id) { caregiver in
                            Button {
                                selectedCaregiver = caregiver
                            } label: {
                                HStack {
                                    CSAvatar(name: caregiver.name ?? "?", colorIndex: Int(caregiver.colorIndex))
                                    
                                    VStack(alignment: .leading) {
                                        Text(caregiver.name ?? "Unknown")
                                            .foregroundColor(.csTextPrimary)
                                        Text(caregiver.role ?? "")
                                            .font(.csCaption)
                                            .foregroundColor(.csTextSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    if selectedCaregiver?.id == caregiver.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.csPrimary)
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Recurring
                Section("Recurring") {
                    Toggle("Repeat this shift", isOn: $isRecurring)
                    
                    if isRecurring {
                        Picker("Frequency", selection: $recurringPattern) {
                            ForEach(recurringOptions, id: \.self) { option in
                                Text(option).tag(option)
                            }
                        }
                    }
                }
                
                // Instructions
                Section("Details") {
                    TextField("Special instructions (optional)", text: $specialInstructions, axis: .vertical)
                        .lineLimit(3...6)
                    
                    TextField("Location (if different from usual)", text: $location)
                }
            }
            .navigationTitle("Create Shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveShift()
                    }
                    .disabled(selectedCaregiver == nil)
                }
            }
            .onAppear {
                setupDates()
                loadCaregivers()
            }
        }
    }
    
    private func setupDates() {
        let calendar = Calendar.current
        startTime = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        endTime = calendar.date(bySettingHour: 17, minute: 0, second: 0, of: selectedDate) ?? selectedDate
    }
    
    private func loadCaregivers() {
        guard let careRecipient = careRecipient else { return }
        caregivers = dataManager.fetchCaregivers(for: careRecipient)
    }
    
    private func saveShift() {
        guard let careRecipient = careRecipient,
              let caregiver = selectedCaregiver else { return }
        
        _ = dataManager.createShift(
            startTime: startTime,
            endTime: endTime,
            assignedTo: caregiver,
            careRecipient: careRecipient,
            status: "confirmed",
            isRecurring: isRecurring,
            recurringPattern: isRecurring ? recurringPattern : nil,
            specialInstructions: specialInstructions.isEmpty ? nil : specialInstructions,
            location: location.isEmpty ? nil : location
        )
        
        dismiss()
    }
}

// MARK: - Shift Detail View

struct ShiftDetailView: View {
    let shift: Shift

    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var notificationManager: NotificationManager
    @State private var showingSwapRequest = false
    @State private var showingNeedBackupAlert = false
    @State private var backupSent = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.md) {
                    // Caregiver Info
                    CSCard {
                        HStack(spacing: CSSpacing.md) {
                            if let caregiver = shift.assignedTo {
                                CSAvatar(name: caregiver.name ?? "?", size: 56, colorIndex: Int(caregiver.colorIndex))
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(caregiver.name ?? "Unknown")
                                        .font(.csHeadingMedium)
                                        .foregroundColor(.csTextPrimary)
                                    
                                    Text(caregiver.relationship ?? "")
                                        .font(.csCaption)
                                        .foregroundColor(.csTextSecondary)
                                }
                            }
                            
                            Spacer()
                            
                            StatusBadge(status: shift.status ?? "pending")
                        }
                    }
                    
                    // Time Info
                    CSCard {
                        VStack(alignment: .leading, spacing: CSSpacing.sm) {
                            Label("Shift Time", systemImage: "clock")
                                .font(.csHeadingSmall)
                                .foregroundColor(.csTextPrimary)
                            
                            if let start = shift.startTime, let end = shift.endTime {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(start.formatted(date: .abbreviated, time: .omitted))
                                            .font(.csBodyLarge)
                                        Text("\(start.formatted(date: .omitted, time: .shortened)) - \(end.formatted(date: .omitted, time: .shortened))")
                                            .font(.csHeadingSmall)
                                            .foregroundColor(.csPrimary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text(duration)
                                        .font(.csHeadingMedium)
                                        .foregroundColor(.csTextSecondary)
                                }
                            }
                        }
                    }
                    
                    // Special Instructions
                    if let instructions = shift.specialInstructions, !instructions.isEmpty {
                        CSCard {
                            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                                Label("Instructions", systemImage: "note.text")
                                    .font(.csHeadingSmall)
                                    .foregroundColor(.csTextPrimary)
                                
                                Text(instructions)
                                    .font(.csBodyMedium)
                                    .foregroundColor(.csTextSecondary)
                            }
                        }
                    }
                    
                    // Backup Sent Confirmation
                    if backupSent {
                        CSCard {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.csSuccess)
                                Text("Backup request sent to all caregivers!")
                                    .font(.csBodyMedium)
                                    .foregroundColor(.csSuccess)
                            }
                        }
                    }
                    
                    // Actions
                    CSCard {
                        VStack(spacing: CSSpacing.sm) {
                            Button {
                                showingSwapRequest = true
                            } label: {
                                Label("I Can't Make It", systemImage: "arrow.triangle.swap")
                            }
                            .buttonStyle(CSSecondaryButtonStyle())
                            
                            Button {
                                showingNeedBackupAlert = true
                            } label: {
                                Label("Need Backup", systemImage: "bell.badge.fill")
                            }
                            .buttonStyle(CSPrimaryButtonStyle())
                        }
                    }
                }
                .padding(CSSpacing.md)
            }
            .background(Color.csBackground)
            .navigationTitle("Shift Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingSwapRequest) {
                ShiftSwapRequestView(shift: shift)
            }
            .alert("Request Backup?", isPresented: $showingNeedBackupAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Send Alert", role: .destructive) {
                    sendBackupRequest()
                }
            } message: {
                Text("This will immediately notify ALL caregivers that you need backup for this shift. They will receive a push notification.")
            }
        }
    }
    
    private var duration: String {
        guard let start = shift.startTime, let end = shift.endTime else { return "" }
        let hours = end.timeIntervalSince(start) / 3600
        return String(format: "%.1f hrs", hours)
    }
    
    private func sendBackupRequest() {
        // Update shift status
        shift.status = "needs_coverage"
        dataManager.save()
        
        // Send notification to all caregivers
        if let start = shift.startTime {
            let dateStr = start.formatted(date: .abbreviated, time: .shortened)
            notificationManager.sendLocalNotification(
                title: "🚨 Backup Needed!",
                body: "\(shift.assignedTo?.name ?? "Someone") needs backup for their shift on \(dateStr). Can you help?",
                category: "SHIFT_BACKUP"
            )
        }
        
        backupSent = true
    }
}

// MARK: - Shift Swap Request View

struct ShiftSwapRequestView: View {
    let shift: Shift
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var notificationManager: NotificationManager
    
    @State private var caregivers: [Caregiver] = []
    @State private var selectedCaregiver: Caregiver?
    @State private var swapType: SwapType = .anyone
    @State private var message = ""
    @State private var requestSent = false
    
    enum SwapType: String, CaseIterable {
        case anyone = "Ask Anyone"
        case specific = "Request Specific Person"
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Request Type
                Section("Who should cover?") {
                    Picker("Request Type", selection: $swapType) {
                        ForEach(SwapType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Specific Person Selection
                if swapType == .specific {
                    Section("Select Caregiver") {
                        ForEach(caregivers.filter { $0.id != shift.assignedTo?.id }, id: \.id) { caregiver in
                            Button {
                                selectedCaregiver = caregiver
                            } label: {
                                HStack {
                                    CSAvatar(name: caregiver.name ?? "?", colorIndex: Int(caregiver.colorIndex))
                                    
                                    VStack(alignment: .leading) {
                                        Text(caregiver.name ?? "Unknown")
                                            .foregroundColor(.csTextPrimary)
                                        
                                        // Show their hours this week
                                        Text("\(caregiverHours(caregiver)) hrs this week")
                                            .font(.csCaption)
                                            .foregroundColor(.csTextSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    if selectedCaregiver?.id == caregiver.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.csPrimary)
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Message
                Section("Message (Optional)") {
                    TextField("Why do you need coverage?", text: $message, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Shift Info
                Section("Shift Details") {
                    if let start = shift.startTime, let end = shift.endTime {
                        HStack {
                            Text("Date")
                            Spacer()
                            Text(start.formatted(date: .abbreviated, time: .omitted))
                                .foregroundColor(.csTextSecondary)
                        }
                        
                        HStack {
                            Text("Time")
                            Spacer()
                            Text("\(start.formatted(date: .omitted, time: .shortened)) - \(end.formatted(date: .omitted, time: .shortened))")
                                .foregroundColor(.csTextSecondary)
                        }
                    }
                }
                
                // Hours Balance Preview
                Section("Care Hours This Week") {
                    ForEach(caregivers, id: \.id) { caregiver in
                        CaregiverHoursBalanceRow(
                            caregiver: caregiver,
                            hours: caregiverHours(caregiver),
                            totalHours: totalWeeklyHours
                        )
                    }
                }
            }
            .navigationTitle("Request Coverage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send Request") {
                        sendSwapRequest()
                    }
                    .disabled(swapType == .specific && selectedCaregiver == nil)
                }
            }
            .onAppear {
                loadCaregivers()
            }
            .alert("Request Sent!", isPresented: $requestSent) {
                Button("OK") { dismiss() }
            } message: {
                Text("Your coverage request has been sent. You'll be notified when someone responds.")
            }
        }
    }
    
    private func loadCaregivers() {
        if let recipient = shift.careRecipient {
            caregivers = dataManager.fetchCaregivers(for: recipient)
        }
    }
    
    private func caregiverHours(_ caregiver: Caregiver) -> Double {
        // Calculate hours for this caregiver this week
        guard let recipient = shift.careRecipient else { return 0 }
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek) ?? Date()
        
        let shifts = dataManager.fetchShifts(for: recipient, from: startOfWeek, to: endOfWeek)
        let caregiverShifts = shifts.filter { $0.assignedTo?.id == caregiver.id }
        
        return caregiverShifts.reduce(0) { total, shift in
            guard let start = shift.startTime, let end = shift.endTime else { return total }
            return total + end.timeIntervalSince(start) / 3600
        }
    }
    
    private var totalWeeklyHours: Double {
        caregivers.reduce(0) { $0 + caregiverHours($1) }
    }
    
    private func sendSwapRequest() {
        // Update shift status
        shift.status = "needs_coverage"
        dataManager.save()
        
        // Build notification message
        var notificationBody = "\(shift.assignedTo?.name ?? "Someone") needs coverage"
        if let start = shift.startTime {
            notificationBody += " for their shift on \(start.formatted(date: .abbreviated, time: .shortened))"
        }
        if !message.isEmpty {
            notificationBody += ". Note: \(message)"
        }
        
        // Send notification
        notificationManager.sendLocalNotification(
            title: "📅 Coverage Request",
            body: notificationBody,
            category: "SHIFT_SWAP"
        )
        
        requestSent = true
    }
}

// MARK: - Caregiver Hours Balance Row

struct CaregiverHoursBalanceRow: View {
    let caregiver: Caregiver
    let hours: Double
    let totalHours: Double
    
    var body: some View {
        HStack {
            CSAvatar(name: caregiver.name ?? "?", size: 32, colorIndex: Int(caregiver.colorIndex))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(caregiver.name ?? "Unknown")
                    .font(.csBodyMedium)
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.csSurfaceSecondary)
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(balanceColor)
                            .frame(width: geometry.size.width * percentage, height: 6)
                    }
                }
                .frame(height: 6)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(String(format: "%.1f hrs", hours))
                    .font(.csBodyMedium)
                    .foregroundColor(balanceColor)
                
                Text(String(format: "%.0f%%", percentage * 100))
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var percentage: Double {
        guard totalHours > 0 else { return 0 }
        return min(hours / totalHours, 1.0)
    }
    
    private var balanceColor: Color {
        // Fair share would be 1/n where n is number of caregivers
        // Show warning if significantly below average
        if percentage < 0.15 {
            return .csDanger
        } else if percentage < 0.25 {
            return .csWarning
        }
        return .csSuccess
    }
}

struct StatusBadge: View {
    let status: String
    
    var body: some View {
        Text(statusText)
            .font(.csCaption)
            .foregroundColor(.white)
            .padding(.horizontal, CSSpacing.sm)
            .padding(.vertical, CSSpacing.xxs)
            .background(statusColor)
            .cornerRadius(CSRadius.small)
    }
    
    private var statusText: String {
        switch status {
        case "confirmed": return "CONFIRMED"
        case "pending": return "PENDING"
        case "needs_coverage": return "NEEDS COVER"
        default: return status.uppercased()
        }
    }
    
    private var statusColor: Color {
        switch status {
        case "confirmed": return .csSuccess
        case "pending": return .csWarning
        case "needs_coverage": return .csDanger
        default: return .csTextTertiary
        }
    }
}

// MARK: - Preview

#Preview("Weekly Calendar") {
    WeeklyCalendarView(careRecipient: nil)
        .environmentObject(DataManager.shared)
}
