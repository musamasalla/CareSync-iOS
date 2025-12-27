//
//  CalendarService.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import Foundation
import Combine
import EventKit

/// Service for integrating with the system Calendar
@MainActor
class CalendarService: ObservableObject {
    static let shared = CalendarService()
    
    private let eventStore = EKEventStore()
    @Published var hasCalendarAccess = false
    
    private init() {
        checkCalendarAccess()
    }
    
    // MARK: - Permission
    
    func checkCalendarAccess() {
        let status = EKEventStore.authorizationStatus(for: .event)
        hasCalendarAccess = status == .fullAccess || status == .authorized
    }
    
    func requestCalendarAccess() async -> Bool {
        do {
            if #available(iOS 17.0, *) {
                let granted = try await eventStore.requestFullAccessToEvents()
                await MainActor.run {
                    hasCalendarAccess = granted
                }
                return granted
            } else {
                let granted = try await eventStore.requestAccess(to: .event)
                await MainActor.run {
                    hasCalendarAccess = granted
                }
                return granted
            }
        } catch {
            print("Calendar access error: \(error)")
            return false
        }
    }
    
    // MARK: - Add Appointment to Calendar
    
    func addAppointmentToCalendar(
        title: String,
        location: String?,
        startDate: Date,
        notes: String?,
        careRecipientName: String
    ) async -> Bool {
        if !hasCalendarAccess {
            let granted = await requestCalendarAccess()
            if !granted { return false }
        }
        
        let event = EKEvent(eventStore: eventStore)
        event.title = "🏥 \(title) - \(careRecipientName)"
        event.location = location
        event.startDate = startDate
        event.endDate = Calendar.current.date(byAdding: .hour, value: 1, to: startDate)
        event.notes = notes
        event.calendar = eventStore.defaultCalendarForNewEvents
        
        // Add reminder 1 day before
        let dayBeforeAlarm = EKAlarm(relativeOffset: -86400) // 24 hours before
        event.addAlarm(dayBeforeAlarm)
        
        // Add reminder 2 hours before
        let twoHourAlarm = EKAlarm(relativeOffset: -7200) // 2 hours before
        event.addAlarm(twoHourAlarm)
        
        do {
            try eventStore.save(event, span: .thisEvent)
            return true
        } catch {
            print("Failed to save calendar event: \(error)")
            return false
        }
    }
    
    // MARK: - Add Shift to Calendar
    
    func addShiftToCalendar(
        caregiverName: String,
        careRecipientName: String,
        startTime: Date,
        endTime: Date,
        location: String?,
        notes: String?
    ) async -> Bool {
        if !hasCalendarAccess {
            let granted = await requestCalendarAccess()
            if !granted { return false }
        }
        
        let event = EKEvent(eventStore: eventStore)
        event.title = "🏠 Care Shift: \(careRecipientName)"
        event.location = location
        event.startDate = startTime
        event.endDate = endTime
        event.notes = "Caregiver: \(caregiverName)\n\n\(notes ?? "")"
        event.calendar = eventStore.defaultCalendarForNewEvents
        
        // Add reminder 1 hour before
        let alarm = EKAlarm(relativeOffset: -3600)
        event.addAlarm(alarm)
        
        do {
            try eventStore.save(event, span: .thisEvent)
            return true
        } catch {
            print("Failed to save shift to calendar: \(error)")
            return false
        }
    }
    
    // MARK: - Remove Event from Calendar
    
    func removeEventFromCalendar(eventIdentifier: String) -> Bool {
        guard let event = eventStore.event(withIdentifier: eventIdentifier) else {
            return false
        }
        
        do {
            try eventStore.remove(event, span: .thisEvent)
            return true
        } catch {
            print("Failed to remove calendar event: \(error)")
            return false
        }
    }
}
