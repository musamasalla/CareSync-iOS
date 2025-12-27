//
//  NotificationManager.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import Foundation
import Combine
import UserNotifications
import SwiftUI

/// Manages all local and push notifications for the app
@MainActor
class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var hasPermission = false
    @Published var pendingNotifications: [UNNotificationRequest] = []
    
    private let center = UNUserNotificationCenter.current()
    
    private init() {
        checkPermission()
    }
    
    // MARK: - Permission
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound, .criticalAlert])
            await MainActor.run {
                self.hasPermission = granted
            }
            return granted
        } catch {
            print("Notification permission error: \(error)")
            return false
        }
    }
    
    func checkPermission() {
        center.getNotificationSettings { settings in
            Task { @MainActor in
                self.hasPermission = settings.authorizationStatus == .authorized
            }
        }
    }
    
    // MARK: - Shift Reminders
    
    func scheduleShiftReminder(shiftId: UUID, shiftStart: Date, caregiverName: String, recipientName: String) {
        let content = UNMutableNotificationContent()
        content.title = "Shift Starting Soon"
        content.body = "Your shift caring for \(recipientName) starts in 1 hour"
        content.sound = .default
        content.categoryIdentifier = "SHIFT_REMINDER"
        content.userInfo = ["shiftId": shiftId.uuidString, "type": "shift_reminder"]
        
        // Schedule 1 hour before
        let triggerDate = Calendar.current.date(byAdding: .hour, value: -1, to: shiftStart) ?? shiftStart
        guard triggerDate > Date() else { return }
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(identifier: "shift-\(shiftId.uuidString)", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling shift reminder: \(error)")
            }
        }
    }
    
    func cancelShiftReminder(shiftId: UUID) {
        center.removePendingNotificationRequests(withIdentifiers: ["shift-\(shiftId.uuidString)"])
    }
    
    // MARK: - Medication Alerts
    
    func scheduleMedicationAlert(medicationId: UUID, medicationName: String, dosage: String, scheduledTime: Date, recipientName: String) {
        let content = UNMutableNotificationContent()
        content.title = "💊 Medication Due"
        content.body = "Give \(recipientName) \(medicationName) \(dosage) now"
        content.sound = .default
        content.categoryIdentifier = "MEDICATION_ALERT"
        content.userInfo = ["medicationId": medicationId.uuidString, "type": "medication_alert"]
        content.interruptionLevel = .timeSensitive
        
        guard scheduledTime > Date() else { return }
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: scheduledTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "med-\(medicationId.uuidString)-\(scheduledTime.timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling medication alert: \(error)")
            }
        }
    }
    
    func scheduleDailyMedicationAlerts(medication: Medication, recipientName: String) {
        guard let times = medication.times else { return }
        
        // Parse times (e.g., "08:00,12:00,20:00")
        let timeStrings = times.components(separatedBy: ",")
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        for timeString in timeStrings {
            guard let time = formatter.date(from: timeString.trimmingCharacters(in: .whitespaces)) else { continue }
            
            let content = UNMutableNotificationContent()
            content.title = "💊 Medication Due"
            content.body = "Give \(recipientName) \(medication.name ?? "") \(medication.dosage ?? "")"
            content.sound = .default
            content.categoryIdentifier = "MEDICATION_ALERT"
            content.userInfo = ["medicationId": medication.id?.uuidString ?? "", "type": "medication_alert"]
            content.interruptionLevel = .timeSensitive
            
            var components = Calendar.current.dateComponents([.hour, .minute], from: time)
            components.second = 0
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            
            let request = UNNotificationRequest(
                identifier: "daily-med-\(medication.id?.uuidString ?? "")-\(timeString)",
                content: content,
                trigger: trigger
            )
            
            center.add(request) { error in
                if let error = error {
                    print("Error scheduling daily medication alert: \(error)")
                }
            }
        }
    }
    
    func cancelMedicationAlerts(medicationId: UUID) {
        center.getPendingNotificationRequests { requests in
            let idsToRemove = requests.filter { $0.identifier.contains(medicationId.uuidString) }.map { $0.identifier }
            self.center.removePendingNotificationRequests(withIdentifiers: idsToRemove)
        }
    }
    
    // MARK: - Handoff Reminder
    
    func scheduleHandoffReminder(shiftId: UUID, shiftEnd: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Shift Ending"
        content.body = "Please complete your handoff notes before you leave"
        content.sound = .default
        content.categoryIdentifier = "HANDOFF_REMINDER"
        content.userInfo = ["shiftId": shiftId.uuidString, "type": "handoff_reminder"]
        
        // Schedule 15 minutes before shift ends
        let triggerDate = Calendar.current.date(byAdding: .minute, value: -15, to: shiftEnd) ?? shiftEnd
        guard triggerDate > Date() else { return }
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(identifier: "handoff-\(shiftId.uuidString)", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling handoff reminder: \(error)")
            }
        }
    }
    
    // MARK: - Coverage Gap Alert
    
    func sendCoverageGapAlert(date: Date, timeSlot: String) {
        let content = UNMutableNotificationContent()
        content.title = "⚠️ Coverage Gap"
        content.body = "No one is assigned for \(timeSlot) - can you help?"
        content.sound = .default
        content.categoryIdentifier = "COVERAGE_GAP"
        content.userInfo = ["type": "coverage_gap"]
        content.interruptionLevel = .timeSensitive
        
        let request = UNNotificationRequest(identifier: "gap-\(UUID().uuidString)", content: content, trigger: nil)
        
        center.add(request) { error in
            if let error = error {
                print("Error sending coverage gap alert: \(error)")
            }
        }
    }
    
    // MARK: - Emergency SOS
    
    func sendEmergencySOS(caregiverName: String, recipientName: String, location: String?) {
        let content = UNMutableNotificationContent()
        content.title = "🚨 EMERGENCY"
        content.body = "\(caregiverName) needs help NOW with \(recipientName)"
        if let location = location {
            content.body += "\nLocation: \(location)"
        }
        content.sound = .defaultCritical
        content.categoryIdentifier = "EMERGENCY_SOS"
        content.userInfo = ["type": "emergency_sos"]
        content.interruptionLevel = .critical
        
        let request = UNNotificationRequest(identifier: "sos-\(UUID().uuidString)", content: content, trigger: nil)
        
        center.add(request) { error in
            if let error = error {
                print("Error sending emergency SOS: \(error)")
            }
        }
    }
    
    // MARK: - Swap Request
    
    func sendSwapRequest(fromCaregiver: String, shiftDate: String, shiftTime: String) {
        let content = UNMutableNotificationContent()
        content.title = "Shift Swap Request"
        content.body = "\(fromCaregiver) is looking for someone to cover \(shiftDate) \(shiftTime)"
        content.sound = .default
        content.categoryIdentifier = "SWAP_REQUEST"
        content.userInfo = ["type": "swap_request"]
        
        let request = UNNotificationRequest(identifier: "swap-\(UUID().uuidString)", content: content, trigger: nil)
        
        center.add(request) { error in
            if let error = error {
                print("Error sending swap request: \(error)")
            }
        }
    }
    
    // MARK: - Daily Summary
    
    func scheduleDailySummary(at time: Date = Calendar.current.date(from: DateComponents(hour: 20, minute: 0)) ?? Date()) {
        let content = UNMutableNotificationContent()
        content.title = "Daily Care Summary"
        content.body = "See how today went and what's coming tomorrow"
        content.sound = .default
        content.categoryIdentifier = "DAILY_SUMMARY"
        content.userInfo = ["type": "daily_summary"]
        
        var components = Calendar.current.dateComponents([.hour, .minute], from: time)
        components.second = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(identifier: "daily-summary", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling daily summary: \(error)")
            }
        }
    }
    
    // MARK: - Refill Reminder
    
    func scheduleRefillReminder(medicationId: UUID, medicationName: String, refillDate: Date) {
        let content = UNMutableNotificationContent()
        content.title = "💊 Refill Needed"
        content.body = "\(medicationName) needs to be refilled soon"
        content.sound = .default
        content.categoryIdentifier = "REFILL_REMINDER"
        content.userInfo = ["medicationId": medicationId.uuidString, "type": "refill_reminder"]
        
        // Schedule 7 days before refill date
        guard let triggerDate = Calendar.current.date(byAdding: .day, value: -7, to: refillDate),
              triggerDate > Date() else { return }
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(identifier: "refill-\(medicationId.uuidString)", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling refill reminder: \(error)")
            }
        }
    }
    
    // MARK: - Appointment Reminder
    
    func scheduleAppointmentReminder(appointmentId: UUID, doctorName: String, appointmentDate: Date) {
        // 1 day before
        scheduleAppointmentNotification(
            appointmentId: appointmentId,
            doctorName: doctorName,
            appointmentDate: appointmentDate,
            daysBefore: 1,
            suffix: "1day"
        )
        
        // 1 hour before
        scheduleAppointmentNotification(
            appointmentId: appointmentId,
            doctorName: doctorName,
            appointmentDate: appointmentDate,
            hoursBefore: 1,
            suffix: "1hour"
        )
    }
    
    private func scheduleAppointmentNotification(
        appointmentId: UUID,
        doctorName: String,
        appointmentDate: Date,
        daysBefore: Int? = nil,
        hoursBefore: Int? = nil,
        suffix: String
    ) {
        let content = UNMutableNotificationContent()
        content.title = "📅 Appointment Reminder"
        
        if let days = daysBefore {
            content.body = "Appointment with \(doctorName) is tomorrow"
        } else if let hours = hoursBefore {
            content.body = "Appointment with \(doctorName) in 1 hour"
        }
        
        content.sound = .default
        content.categoryIdentifier = "APPOINTMENT_REMINDER"
        content.userInfo = ["appointmentId": appointmentId.uuidString, "type": "appointment_reminder"]
        
        var triggerDate = appointmentDate
        if let days = daysBefore {
            triggerDate = Calendar.current.date(byAdding: .day, value: -days, to: appointmentDate) ?? appointmentDate
        } else if let hours = hoursBefore {
            triggerDate = Calendar.current.date(byAdding: .hour, value: -hours, to: appointmentDate) ?? appointmentDate
        }
        
        guard triggerDate > Date() else { return }
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "appt-\(appointmentId.uuidString)-\(suffix)",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling appointment reminder: \(error)")
            }
        }
    }
    
    // MARK: - Generic Local Notification
    
    func sendLocalNotification(title: String, body: String, category: String = "GENERAL") {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = category
        content.userInfo = ["type": category.lowercased()]
        
        let request = UNNotificationRequest(identifier: "\(category.lowercased())-\(UUID().uuidString)", content: content, trigger: nil)
        
        center.add(request) { error in
            if let error = error {
                print("Error sending local notification: \(error)")
            }
        }
    }
    
    // MARK: - Clear All
    
    func clearAllNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
    
    // MARK: - Register Categories
    
    func registerNotificationCategories() {
        // Medication alert actions
        let giveMedAction = UNNotificationAction(identifier: "GIVE_MED", title: "Mark Given", options: [])
        let snoozeMedAction = UNNotificationAction(identifier: "SNOOZE_MED", title: "Snooze 15 min", options: [])
        let medicationCategory = UNNotificationCategory(
            identifier: "MEDICATION_ALERT",
            actions: [giveMedAction, snoozeMedAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Shift reminder actions
        let viewShiftAction = UNNotificationAction(identifier: "VIEW_SHIFT", title: "View Details", options: [.foreground])
        let shiftCategory = UNNotificationCategory(
            identifier: "SHIFT_REMINDER",
            actions: [viewShiftAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Emergency SOS actions
        let callAction = UNNotificationAction(identifier: "CALL_911", title: "Call 911", options: [.foreground])
        let viewEmergencyAction = UNNotificationAction(identifier: "VIEW_EMERGENCY", title: "View Details", options: [.foreground])
        let emergencyCategory = UNNotificationCategory(
            identifier: "EMERGENCY_SOS",
            actions: [callAction, viewEmergencyAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Swap request actions
        let acceptSwapAction = UNNotificationAction(identifier: "ACCEPT_SWAP", title: "I'll Cover", options: [.foreground])
        let swapCategory = UNNotificationCategory(
            identifier: "SWAP_REQUEST",
            actions: [acceptSwapAction],
            intentIdentifiers: [],
            options: []
        )
        
        center.setNotificationCategories([medicationCategory, shiftCategory, emergencyCategory, swapCategory])
    }
}
