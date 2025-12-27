//
//  ContentView.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        Group {
            if appState.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingContainerView()
            }
        }
        .animation(.easeInOut, value: appState.hasCompletedOnboarding)
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var dataManager: DataManager
    @State private var careRecipient: CareRecipient?
    
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            ScheduleView(careRecipient: careRecipient)
                .tabItem {
                    Label("Schedule", systemImage: "calendar")
                }
                .tag(AppState.TabItem.schedule)
            
            TodayView(careRecipient: careRecipient)
                .tabItem {
                    Label("Today", systemImage: "checkmark.circle.fill")
                }
                .tag(AppState.TabItem.today)
            
            MedsView(careRecipient: careRecipient)
                .tabItem {
                    Label("Meds", systemImage: "pills.fill")
                }
                .tag(AppState.TabItem.meds)
            
            FamilyView(careRecipient: careRecipient)
                .tabItem {
                    Label("Family", systemImage: "person.3.fill")
                }
                .tag(AppState.TabItem.family)
            
            MoreView()
                .tabItem {
                    Label("More", systemImage: "ellipsis")
                }
                .tag(AppState.TabItem.more)
        }
        .tint(.csPrimary)
        .onAppear {
            loadCareRecipient()
        }
    }
    
    private func loadCareRecipient() {
        let recipients = dataManager.fetchCareRecipients()
        careRecipient = recipients.first
    }
}

// MARK: - Placeholder Views (to be implemented)

struct ScheduleView: View {
    let careRecipient: CareRecipient?
    @State private var selectedView: CalendarViewType = .week
    
    enum CalendarViewType: String, CaseIterable {
        case week = "Week"
        case month = "Month"
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // View toggle
                Picker("View", selection: $selectedView) {
                    ForEach(CalendarViewType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, CSSpacing.md)
                .padding(.vertical, CSSpacing.sm)
                
                if selectedView == .week {
                    WeeklyCalendarView(careRecipient: careRecipient)
                } else {
                    MonthlyCalendarView(careRecipient: careRecipient)
                }
            }
            .background(Color.csBackground)
            .navigationTitle("Schedule")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        // Add shift
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.csPrimary)
                    }
                }
            }
        }
    }
}

struct TodayView: View {
    let careRecipient: CareRecipient?
    @EnvironmentObject var dataManager: DataManager
    @State private var currentShift: Shift?
    @State private var showingHandoffForm = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.md) {
                    // Current Shift Card
                    CurrentShiftCard(shift: currentShift)
                    
                    // Previous Handoff Summary
                    if let careRecipient = careRecipient {
                        PreviousHandoffCard(careRecipient: careRecipient)
                    }
                    
                    // Today's Tasks
                    TodayTasksCard(shift: currentShift)
                    
                    // Quick Actions
                    QuickActionsCard(
                        showingHandoffForm: $showingHandoffForm,
                        hasActiveShift: currentShift != nil
                    )
                }
                .padding(CSSpacing.md)
            }
            .background(Color.csBackground)
            .navigationTitle("Today")
            .onAppear {
                loadCurrentShift()
            }
            .sheet(isPresented: $showingHandoffForm) {
                if let shift = currentShift {
                    HandoffFormView(shift: shift)
                }
            }
        }
    }
    
    private func loadCurrentShift() {
        guard let careRecipient = careRecipient else { return }
        currentShift = dataManager.fetchCurrentShift(for: careRecipient)
    }
}

struct MedsView: View {
    let careRecipient: CareRecipient?
    @EnvironmentObject var dataManager: DataManager
    @State private var medications: [Medication] = []
    @State private var showingAddMedication = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.md) {
                    // Today's Schedule
                    MedicationScheduleCard(medications: medications)
                    
                    // Medication List
                    MedicationListCard(medications: medications)
                }
                .padding(CSSpacing.md)
            }
            .background(Color.csBackground)
            .navigationTitle("Medications")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddMedication = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.csPrimary)
                    }
                }
            }
            .onAppear {
                loadMedications()
            }
            .sheet(isPresented: $showingAddMedication) {
                AddMedicationView(careRecipient: careRecipient)
            }
        }
    }
    
    private func loadMedications() {
        guard let careRecipient = careRecipient else { return }
        medications = dataManager.fetchMedications(for: careRecipient)
    }
}

struct FamilyView: View {
    let careRecipient: CareRecipient?
    @EnvironmentObject var dataManager: DataManager
    @State private var caregivers: [Caregiver] = []
    @State private var showingAddCaregiver = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.md) {
                    // Care Circle Members
                    CareCircleCard(caregivers: caregivers)
                    
                    // Announcements
                    if let careRecipient = careRecipient {
                        AnnouncementBoardCard(careRecipient: careRecipient)
                    }
                }
                .padding(CSSpacing.md)
            }
            .background(Color.csBackground)
            .navigationTitle("Family")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddCaregiver = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                            .font(.title2)
                            .foregroundColor(.csPrimary)
                    }
                }
            }
            .onAppear {
                loadCaregivers()
            }
            .sheet(isPresented: $showingAddCaregiver) {
                AddCaregiverView(careRecipient: careRecipient)
            }
        }
    }
    
    private func loadCaregivers() {
        guard let careRecipient = careRecipient else { return }
        caregivers = dataManager.fetchCaregivers(for: careRecipient)
    }
}

struct MoreView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    
    var body: some View {
        NavigationStack {
            List {
                // Care Recipients Section
                Section {
                    NavigationLink {
                        CareRecipientsListView()
                    } label: {
                        Label("Care Recipients", systemImage: "person.fill")
                    }
                }
                
                // Premium Section
                if !subscriptionManager.isPremium {
                    Section {
                        NavigationLink {
                            PremiumView()
                        } label: {
                            HStack {
                                Label("Upgrade to Premium", systemImage: "star.fill")
                                    .foregroundColor(.csWarning)
                                Spacer()
                                Text(subscriptionManager.monthlyPrice)
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                            }
                        }
                    }
                } else {
                    Section {
                        Label("Premium Active", systemImage: "checkmark.seal.fill")
                            .foregroundColor(.csSuccess)
                    }
                }
                
                // Reports Section (Premium)
                Section("Reports") {
                    NavigationLink {
                        ReportsView()
                    } label: {
                        Label("Care Reports", systemImage: "doc.text.fill")
                    }
                    
                    NavigationLink {
                        VitalsDashboardView(careRecipient: nil)
                    } label: {
                        Label("Vital Signs History", systemImage: "heart.text.square.fill")
                    }
                    
                    NavigationLink {
                        IncidentsHistoryView(careRecipient: nil)
                    } label: {
                        Label("Incident Reports", systemImage: "exclamationmark.triangle.fill")
                    }
                }
                
                // Settings Section
                Section("Settings") {
                    NavigationLink {
                        NotificationSettingsView()
                    } label: {
                        Label("Notifications", systemImage: "bell.fill")
                    }
                    
                    Toggle(isOn: $appState.isDarkMode) {
                        Label("Dark Mode", systemImage: "moon.fill")
                    }
                    
                    NavigationLink {
                        SecuritySettingsView()
                    } label: {
                        Label("Security", systemImage: "lock.fill")
                    }
                }
                
                // Help Section
                Section("Help") {
                    NavigationLink {
                        HelpCenterView()
                    } label: {
                        Label("Help Center", systemImage: "questionmark.circle.fill")
                    }
                    
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About", systemImage: "info.circle.fill")
                    }
                }
                
                // Debug Section (development only)
                #if DEBUG
                Section("Debug") {
                    Button("Reset Onboarding") {
                        appState.resetOnboarding()
                    }
                    .foregroundColor(.csDanger)
                }
                #endif
            }
            .navigationTitle("More")
        }
    }
}

// MARK: - Placeholder Card Components

struct CurrentShiftCard: View {
    let shift: Shift?
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                HStack {
                    Text("Current Shift")
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                    Spacer()
                    if shift != nil {
                        Text("ACTIVE")
                            .font(.csCaption)
                            .foregroundColor(.white)
                            .padding(.horizontal, CSSpacing.xs)
                            .padding(.vertical, 4)
                            .background(Color.csSuccess)
                            .cornerRadius(CSRadius.small)
                    }
                }
                
                if let shift = shift {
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
                    }
                } else {
                    HStack {
                        Image(systemName: "calendar.badge.exclamationmark")
                            .font(.title2)
                            .foregroundColor(.csWarning)
                        
                        Text("No shift currently active")
                            .font(.csBodyMedium)
                            .foregroundColor(.csTextSecondary)
                    }
                    .padding(.vertical, CSSpacing.sm)
                }
            }
        }
    }
}

struct PreviousHandoffCard: View {
    let careRecipient: CareRecipient
    @EnvironmentObject var dataManager: DataManager
    @State private var lastHandoff: HandoffReport?
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("Last Handoff")
                    .font(.csHeadingSmall)
                    .foregroundColor(.csTextPrimary)
                
                if let handoff = lastHandoff {
                    VStack(alignment: .leading, spacing: CSSpacing.xs) {
                        HStack {
                            Text(moodEmoji(handoff.moodRating))
                                .font(.title2)
                            Text("Mood: \(moodLabel(handoff.moodRating))")
                                .font(.csBodyMedium)
                            Spacer()
                            Text("Pain: \(handoff.painLevel)/10")
                                .font(.csBodyMedium)
                                .foregroundColor(painColor(Int(handoff.painLevel)))
                        }
                        
                        if let notes = handoff.nextCaregiverNotes, !notes.isEmpty {
                            Text("Note: \(notes)")
                                .font(.csBodySmall)
                                .foregroundColor(.csTextSecondary)
                                .lineLimit(2)
                        }
                        
                        if let date = handoff.createdAt {
                            Text(date.formatted(date: .abbreviated, time: .shortened))
                                .font(.csCaption)
                                .foregroundColor(.csTextTertiary)
                        }
                    }
                } else {
                    Text("No previous handoff notes")
                        .font(.csBodyMedium)
                        .foregroundColor(.csTextSecondary)
                }
            }
        }
        .onAppear {
            let handoffs = dataManager.fetchRecentHandoffReports(for: careRecipient, limit: 1)
            lastHandoff = handoffs.first
        }
    }
    
    private func moodEmoji(_ rating: Int16) -> String {
        switch rating {
        case 0: return "😢"
        case 1: return "😕"
        case 2: return "😐"
        case 3: return "🙂"
        case 4: return "😊"
        default: return "😐"
        }
    }
    
    private func moodLabel(_ rating: Int16) -> String {
        switch rating {
        case 0: return "Tough"
        case 1: return "Not great"
        case 2: return "Okay"
        case 3: return "Good"
        case 4: return "Great"
        default: return "Okay"
        }
    }
    
    private func painColor(_ level: Int) -> Color {
        switch level {
        case 0...3: return .csSuccess
        case 4...6: return .csWarning
        default: return .csDanger
        }
    }
}

struct TodayTasksCard: View {
    let shift: Shift?
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                HStack {
                    Text("Today's Tasks")
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                    Spacer()
                    Text("0/0")
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
                
                CSEmptyState(
                    icon: "checklist",
                    title: "No Tasks",
                    message: "Tasks will appear when a shift is active"
                )
            }
        }
    }
}

struct QuickActionsCard: View {
    @Binding var showingHandoffForm: Bool
    let hasActiveShift: Bool
    @State private var showingEmergencySOS = false
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("Quick Actions")
                    .font(.csHeadingSmall)
                    .foregroundColor(.csTextPrimary)
                
                HStack(spacing: CSSpacing.md) {
                    // Handoff Button
                    Button {
                        showingHandoffForm = true
                    } label: {
                        VStack(spacing: CSSpacing.xs) {
                            Image(systemName: "arrow.right.arrow.left.circle.fill")
                                .font(.title)
                                .foregroundColor(.csPrimary)
                            Text("Handoff")
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(CSSpacing.md)
                        .background(Color.csSurfaceSecondary)
                        .cornerRadius(CSRadius.medium)
                    }
                    .disabled(!hasActiveShift)
                    
                    // Emergency SOS Button
                    Button {
                        showingEmergencySOS = true
                    } label: {
                        VStack(spacing: CSSpacing.xs) {
                            Image(systemName: "sos.circle.fill")
                                .font(.title)
                                .foregroundColor(.csDanger)
                            Text("Emergency")
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(CSSpacing.md)
                        .background(Color.csSurfaceSecondary)
                        .cornerRadius(CSRadius.medium)
                    }
                }
            }
        }
        .sheet(isPresented: $showingEmergencySOS) {
            EmergencySOSView()
        }
    }
}
// Note: MedicationScheduleCard, MedicationListCard, and MedicationRow are implemented in Views/Meds/MedicationViews.swift

struct CareCircleCard: View {
    let caregivers: [Caregiver]
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                Text("Care Circle")
                    .font(.csHeadingSmall)
                    .foregroundColor(.csTextPrimary)
                
                if caregivers.isEmpty {
                    CSEmptyState(
                        icon: "person.3",
                        title: "No Caregivers",
                        message: "Add family members to your care circle"
                    )
                } else {
                    ForEach(caregivers, id: \.id) { caregiver in
                        CaregiverRow(caregiver: caregiver)
                    }
                }
            }
        }
    }
}

struct CaregiverRow: View {
    let caregiver: Caregiver
    
    var body: some View {
        HStack(spacing: CSSpacing.md) {
            CSAvatar(
                name: caregiver.name ?? "?",
                imageData: caregiver.photoData,
                colorIndex: Int(caregiver.colorIndex)
            )
            
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(caregiver.name ?? "Unknown")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextPrimary)
                    
                    if caregiver.isPrimary {
                        Text("PRIMARY")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.csPrimary)
                            .cornerRadius(4)
                    }
                }
                
                Text("\(caregiver.relationship ?? "") • \(caregiver.role ?? "")")
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
            }
            
            Spacer()
            
            // Status indicator
            Circle()
                .fill(caregiver.inviteStatus == "accepted" ? Color.csSuccess : Color.csWarning)
                .frame(width: 10, height: 10)
        }
        .padding(CSSpacing.sm)
        .background(Color.csSurfaceSecondary.opacity(0.5))
        .cornerRadius(CSRadius.small)
    }
}

struct AnnouncementBoardCard: View {
    let careRecipient: CareRecipient
    @EnvironmentObject var dataManager: DataManager
    @State private var announcements: [Announcement] = []
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                HStack {
                    Text("Announcements")
                        .font(.csHeadingSmall)
                        .foregroundColor(.csTextPrimary)
                    Spacer()
                    Button {
                        // Add announcement
                    } label: {
                        Image(systemName: "plus")
                            .foregroundColor(.csPrimary)
                    }
                }
                
                if announcements.isEmpty {
                    Text("No announcements yet")
                        .font(.csBodyMedium)
                        .foregroundColor(.csTextSecondary)
                        .padding(.vertical, CSSpacing.md)
                } else {
                    ForEach(announcements, id: \.id) { announcement in
                        AnnouncementRow(announcement: announcement)
                    }
                }
            }
        }
        .onAppear {
            announcements = dataManager.fetchAnnouncements(for: careRecipient, limit: 5)
        }
    }
}

struct AnnouncementRow: View {
    let announcement: Announcement
    
    var body: some View {
        VStack(alignment: .leading, spacing: CSSpacing.xxs) {
            HStack {
                if announcement.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.caption)
                        .foregroundColor(.csWarning)
                }
                Text(announcement.title ?? "")
                    .font(.csBodyLarge)
                    .foregroundColor(.csTextPrimary)
            }
            
            Text(announcement.content ?? "")
                .font(.csBodySmall)
                .foregroundColor(.csTextSecondary)
                .lineLimit(2)
            
            HStack {
                if let postedBy = announcement.postedBy {
                    Text("By \(postedBy.name ?? "Unknown")")
                }
                Spacer()
                if let date = announcement.createdAt {
                    Text(date.formatted(date: .abbreviated, time: .shortened))
                }
            }
            .font(.csCaption)
            .foregroundColor(.csTextTertiary)
        }
        .padding(CSSpacing.sm)
        .background(Color.csSurfaceSecondary.opacity(0.5))
        .cornerRadius(CSRadius.small)
    }
}

// MARK: - Full View Implementations Reference
// The following views are implemented in their dedicated files:
// - AddCaregiverView → Views/Family/FamilyViews.swift
// - EmergencySOSView → Views/Emergency/EmergencyViews.swift
// - PremiumView → Views/More/MoreViews.swift
// - NotificationSettingsView → Views/More/MoreViews.swift
// - HelpCenterView → Views/More/MoreViews.swift
// - AboutView → Views/More/MoreViews.swift
// - VitalsDashboardView → Views/Health/VitalSignsViews.swift
// - IncidentsHistoryView → Views/Emergency/EmergencyViews.swift
// - AppointmentsListView → Views/Appointments/AppointmentViews.swift
// - MedicalContactsView → Views/Appointments/AppointmentViews.swift

struct CareRecipientsListView: View {
    var body: some View {
        Text("Care Recipients List Coming Soon")
            .navigationTitle("Care Recipients")
    }
}

struct ReportsView: View {
    var body: some View {
        Text("Reports Coming Soon")
            .navigationTitle("Reports")
    }
}

struct SecuritySettingsView: View {
    var body: some View {
        Text("Security Settings Coming Soon")
            .navigationTitle("Security")
    }
}



// MARK: - Preview

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(DataManager.shared)
        .environmentObject(NotificationManager.shared)
        .environmentObject(SubscriptionManager.shared)
}
