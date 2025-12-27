//
//  AppState.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI
import Combine

/// Central app state management
@MainActor
class AppState: ObservableObject {
    // MARK: - Onboarding State
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        }
    }
    
    @Published var currentOnboardingStep: Int = 0
    
    // MARK: - User State
    @Published var currentCaregiverId: UUID? {
        didSet {
            if let id = currentCaregiverId {
                UserDefaults.standard.set(id.uuidString, forKey: "currentCaregiverId")
            }
        }
    }
    
    @Published var currentCareRecipientId: UUID? {
        didSet {
            if let id = currentCareRecipientId {
                UserDefaults.standard.set(id.uuidString, forKey: "currentCareRecipientId")
            }
        }
    }
    
    // MARK: - Premium State
    @Published var isPremium: Bool = false
    @Published var isTrialActive: Bool = false
    @Published var trialEndDate: Date?
    
    // MARK: - UI State
    @Published var selectedTab: TabItem = .today
    @Published var showingEmergencySOS: Bool = false
    @Published var showingMedicationAlert: Bool = false
    @Published var pendingMedicationId: UUID?
    
    // MARK: - Sync State
    @Published var isSyncing: Bool = false
    @Published var lastSyncDate: Date?
    @Published var syncError: String?
    
    // MARK: - Notification State
    @Published var unreadNotifications: Int = 0
    @Published var pendingSwapRequests: Int = 0
    @Published var coverageGaps: Int = 0
    
    // MARK: - Theme
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
    
    @Published var useLargeText: Bool {
        didSet {
            UserDefaults.standard.set(useLargeText, forKey: "useLargeText")
        }
    }
    
    // MARK: - Tab Items
    enum TabItem: String, CaseIterable {
        case schedule = "Schedule"
        case today = "Today"
        case meds = "Meds"
        case family = "Family"
        case more = "More"
        
        var icon: String {
            switch self {
            case .schedule: return "calendar"
            case .today: return "checkmark.circle.fill"
            case .meds: return "pills.fill"
            case .family: return "person.3.fill"
            case .more: return "ellipsis"
            }
        }
        
        var selectedIcon: String {
            switch self {
            case .schedule: return "calendar"
            case .today: return "checkmark.circle.fill"
            case .meds: return "pills.fill"
            case .family: return "person.3.fill"
            case .more: return "ellipsis"
            }
        }
    }
    
    // MARK: - Init
    init() {
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.isDarkMode = UserDefaults.standard.bool(forKey: "isDarkMode")
        self.useLargeText = UserDefaults.standard.bool(forKey: "useLargeText")
        
        if let idString = UserDefaults.standard.string(forKey: "currentCaregiverId") {
            self.currentCaregiverId = UUID(uuidString: idString)
        }
        
        if let idString = UserDefaults.standard.string(forKey: "currentCareRecipientId") {
            self.currentCareRecipientId = UUID(uuidString: idString)
        }
        
        // Check premium/trial status
        checkSubscriptionStatus()
    }
    
    // MARK: - Methods
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        currentOnboardingStep = 0
    }
    
    func resetOnboarding() {
        hasCompletedOnboarding = false
        currentOnboardingStep = 0
    }
    
    func nextOnboardingStep() {
        currentOnboardingStep += 1
    }
    
    func previousOnboardingStep() {
        if currentOnboardingStep > 0 {
            currentOnboardingStep -= 1
        }
    }
    
    private func checkSubscriptionStatus() {
        // Check trial status
        if let trialStart = UserDefaults.standard.object(forKey: "trialStartDate") as? Date {
            let trialEnd = Calendar.current.date(byAdding: .day, value: 14, to: trialStart) ?? Date()
            self.trialEndDate = trialEnd
            self.isTrialActive = Date() < trialEnd
        }
        
        // Check premium status (would be from StoreKit in production)
        self.isPremium = UserDefaults.standard.bool(forKey: "isPremium") || isTrialActive
    }
    
    func startTrial() {
        let now = Date()
        UserDefaults.standard.set(now, forKey: "trialStartDate")
        self.trialEndDate = Calendar.current.date(byAdding: .day, value: 14, to: now)
        self.isTrialActive = true
        self.isPremium = true
    }
    
    // MARK: - Free Tier Limits
    var maxCareRecipients: Int {
        isPremium ? 999 : 1
    }
    
    var maxCareCircleMembers: Int {
        isPremium ? 999 : 3
    }
    
    var historyDaysLimit: Int {
        isPremium ? 999 : 30
    }
    
    var canAccessMedicationAlerts: Bool {
        isPremium
    }
    
    var canAccessVitalTracking: Bool {
        isPremium
    }
    
    var canAccessReports: Bool {
        isPremium
    }
    
    var canAccessGroupChat: Bool {
        isPremium
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let shiftUpdated = Notification.Name("shiftUpdated")
    static let medicationDue = Notification.Name("medicationDue")
    static let emergencySOS = Notification.Name("emergencySOS")
    static let handoffCompleted = Notification.Name("handoffCompleted")
    static let syncCompleted = Notification.Name("syncCompleted")
}
