//
//  DataManager.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import Foundation
import Combine
import CoreData
import CloudKit

/// Central data manager for Core Data operations with CloudKit sync
@MainActor
class DataManager: ObservableObject {
    static let shared = DataManager()
    
    let container: NSPersistentCloudKitContainer
    let viewContext: NSManagedObjectContext
    
    @Published var isSyncing = false
    @Published var syncError: String?
    
    private init() {
        container = NSPersistentCloudKitContainer(name: "CareSync___Family_Caregiver_Coordination")
        
        // Configure for CloudKit sync
        guard let description = container.persistentStoreDescriptions.first else {
            fatalError("Failed to retrieve persistent store description")
        }
        
        // Enable CloudKit sync
        description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
            containerIdentifier: "iCloud.com.caresync.familycoordination"
        )
        
        // Enable history tracking for sync
        description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        
        container.loadPersistentStores { description, error in
            if let error = error {
                print("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        
        viewContext = container.viewContext
        viewContext.automaticallyMergesChangesFromParent = true
        viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        // Listen for remote changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRemoteChange),
            name: .NSPersistentStoreRemoteChange,
            object: container.persistentStoreCoordinator
        )
    }
    
    @objc private func handleRemoteChange(_ notification: Notification) {
        Task { @MainActor in
            isSyncing = true
            try? await Task.sleep(nanoseconds: 500_000_000)
            isSyncing = false
            NotificationCenter.default.post(name: .syncCompleted, object: nil)
        }
    }
    
    // MARK: - Save
    
    func save() {
        guard viewContext.hasChanges else { return }
        
        do {
            try viewContext.save()
        } catch {
            print("Error saving context: \(error)")
            syncError = error.localizedDescription
        }
    }
    
    // MARK: - Care Recipient CRUD
    
    func createCareRecipient(
        name: String,
        age: Int,
        relationship: String,
        careLevel: String,
        careLocation: String,
        conditions: String? = nil,
        photoData: Data? = nil
    ) -> CareRecipient {
        let recipient = CareRecipient(context: viewContext)
        recipient.id = UUID()
        recipient.name = name
        recipient.age = Int16(age)
        recipient.relationship = relationship
        recipient.careLevel = careLevel
        recipient.careLocation = careLocation
        recipient.conditions = conditions
        recipient.photoData = photoData
        recipient.createdAt = Date()
        save()
        return recipient
    }
    
    func fetchCareRecipients() -> [CareRecipient] {
        let request: NSFetchRequest<CareRecipient> = CareRecipient.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \CareRecipient.name, ascending: true)]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching care recipients: \(error)")
            return []
        }
    }
    
    func fetchCareRecipient(byId id: UUID) -> CareRecipient? {
        let request: NSFetchRequest<CareRecipient> = CareRecipient.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        
        do {
            return try viewContext.fetch(request).first
        } catch {
            print("Error fetching care recipient: \(error)")
            return nil
        }
    }
    
    // MARK: - Caregiver CRUD
    
    func createCaregiver(
        name: String,
        relationship: String,
        role: String,
        phone: String? = nil,
        email: String? = nil,
        isCurrentUser: Bool = false,
        isPrimary: Bool = false,
        colorIndex: Int = 0,
        careRecipient: CareRecipient
    ) -> Caregiver {
        let caregiver = Caregiver(context: viewContext)
        caregiver.id = UUID()
        caregiver.name = name
        caregiver.relationship = relationship
        caregiver.role = role
        caregiver.phone = phone
        caregiver.email = email
        caregiver.isCurrentUser = isCurrentUser
        caregiver.isPrimary = isPrimary
        caregiver.colorIndex = Int16(colorIndex)
        caregiver.inviteStatus = isCurrentUser ? "accepted" : "pending"
        caregiver.careRecipient = careRecipient
        save()
        return caregiver
    }
    
    func fetchCaregivers(for careRecipient: CareRecipient) -> [Caregiver] {
        let request: NSFetchRequest<Caregiver> = Caregiver.fetchRequest()
        request.predicate = NSPredicate(format: "careRecipient == %@", careRecipient)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Caregiver.isPrimary, ascending: false),
            NSSortDescriptor(keyPath: \Caregiver.name, ascending: true)
        ]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching caregivers: \(error)")
            return []
        }
    }
    
    func fetchCurrentCaregiver() -> Caregiver? {
        let request: NSFetchRequest<Caregiver> = Caregiver.fetchRequest()
        request.predicate = NSPredicate(format: "isCurrentUser == YES")
        request.fetchLimit = 1
        
        do {
            return try viewContext.fetch(request).first
        } catch {
            print("Error fetching current caregiver: \(error)")
            return nil
        }
    }
    
    // MARK: - Shift CRUD
    
    func createShift(
        startTime: Date,
        endTime: Date,
        assignedTo: Caregiver,
        careRecipient: CareRecipient,
        status: String = "confirmed",
        isRecurring: Bool = false,
        recurringPattern: String? = nil,
        specialInstructions: String? = nil,
        location: String? = nil
    ) -> Shift {
        let shift = Shift(context: viewContext)
        shift.id = UUID()
        shift.startTime = startTime
        shift.endTime = endTime
        shift.assignedTo = assignedTo
        shift.careRecipient = careRecipient
        shift.status = status
        shift.isRecurring = isRecurring
        shift.recurringPattern = recurringPattern
        shift.specialInstructions = specialInstructions
        shift.location = location
        save()
        return shift
    }
    
    func fetchShifts(for careRecipient: CareRecipient, from startDate: Date, to endDate: Date) -> [Shift] {
        let request: NSFetchRequest<Shift> = Shift.fetchRequest()
        request.predicate = NSPredicate(
            format: "careRecipient == %@ AND startTime >= %@ AND startTime <= %@",
            careRecipient, startDate as NSDate, endDate as NSDate
        )
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Shift.startTime, ascending: true)]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching shifts: \(error)")
            return []
        }
    }
    
    func fetchCurrentShift(for careRecipient: CareRecipient) -> Shift? {
        let now = Date()
        let request: NSFetchRequest<Shift> = Shift.fetchRequest()
        request.predicate = NSPredicate(
            format: "careRecipient == %@ AND startTime <= %@ AND endTime >= %@",
            careRecipient, now as NSDate, now as NSDate
        )
        request.fetchLimit = 1
        
        do {
            return try viewContext.fetch(request).first
        } catch {
            print("Error fetching current shift: \(error)")
            return nil
        }
    }
    
    func fetchTodaysShifts(for careRecipient: CareRecipient) -> [Shift] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? Date()
        
        return fetchShifts(for: careRecipient, from: startOfDay, to: endOfDay)
    }
    
    // MARK: - Care Task CRUD
    
    func createCareTask(
        title: String,
        category: String,
        careRecipient: CareRecipient,
        shift: Shift? = nil,
        scheduledTime: Date? = nil,
        isRecurring: Bool = false,
        recurringPattern: String? = nil
    ) -> CareTask {
        let task = CareTask(context: viewContext)
        task.id = UUID()
        task.title = title
        task.category = category
        task.careRecipient = careRecipient
        task.shift = shift
        task.scheduledTime = scheduledTime
        task.isRecurring = isRecurring
        task.recurringPattern = recurringPattern
        task.isCompleted = false
        task.createdAt = Date()
        save()
        return task
    }
    
    func completeTask(_ task: CareTask, by caregiver: Caregiver, notes: String? = nil) {
        task.isCompleted = true
        task.completedAt = Date()
        task.completedBy = caregiver
        task.notes = notes
        save()
    }
    
    func fetchTasks(for shift: Shift) -> [CareTask] {
        let request: NSFetchRequest<CareTask> = CareTask.fetchRequest()
        request.predicate = NSPredicate(format: "shift == %@", shift)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \CareTask.scheduledTime, ascending: true),
            NSSortDescriptor(keyPath: \CareTask.title, ascending: true)
        ]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching tasks: \(error)")
            return []
        }
    }
    
    // MARK: - Handoff Report CRUD
    
    func createHandoffReport(
        shift: Shift,
        caregiver: Caregiver,
        moodRating: Int,
        painLevel: Int,
        mealsEaten: String,
        fluidIntake: Int,
        bathroomVisits: Int,
        sleepQuality: Int? = nil,
        activities: String? = nil,
        concerns: String? = nil,
        nextCaregiverNotes: String? = nil
    ) -> HandoffReport {
        let report = HandoffReport(context: viewContext)
        report.id = UUID()
        report.shift = shift
        report.caregiver = caregiver
        report.moodRating = Int16(moodRating)
        report.painLevel = Int16(painLevel)
        report.mealsEaten = mealsEaten
        report.fluidIntake = Int16(fluidIntake)
        report.bathroomVisits = Int16(bathroomVisits)
        if let sleepQuality = sleepQuality {
            report.sleepQuality = Int16(sleepQuality)
        }
        report.activities = activities
        report.concerns = concerns
        report.nextCaregiverNotes = nextCaregiverNotes
        report.createdAt = Date()
        save()
        return report
    }
    
    func fetchRecentHandoffReports(for careRecipient: CareRecipient, limit: Int = 10) -> [HandoffReport] {
        let request: NSFetchRequest<HandoffReport> = HandoffReport.fetchRequest()
        request.predicate = NSPredicate(format: "shift.careRecipient == %@", careRecipient)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HandoffReport.createdAt, ascending: false)]
        request.fetchLimit = limit
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching handoff reports: \(error)")
            return []
        }
    }
    
    // MARK: - Medication CRUD
    
    func createMedication(
        name: String,
        dosage: String,
        form: String,
        frequency: String,
        times: String,
        careRecipient: CareRecipient,
        purpose: String? = nil,
        prescribingDoctor: String? = nil,
        pharmacy: String? = nil,
        refillDate: Date? = nil,
        pillPhotoData: Data? = nil
    ) -> Medication {
        let medication = Medication(context: viewContext)
        medication.id = UUID()
        medication.name = name
        medication.dosage = dosage
        medication.form = form
        medication.frequency = frequency
        medication.times = times
        medication.careRecipient = careRecipient
        medication.purpose = purpose
        medication.prescribingDoctor = prescribingDoctor
        medication.pharmacy = pharmacy
        medication.refillDate = refillDate
        medication.pillPhotoData = pillPhotoData
        medication.isActive = true
        save()
        return medication
    }
    
    func fetchMedications(for careRecipient: CareRecipient, activeOnly: Bool = true) -> [Medication] {
        let request: NSFetchRequest<Medication> = Medication.fetchRequest()
        if activeOnly {
            request.predicate = NSPredicate(format: "careRecipient == %@ AND isActive == YES", careRecipient)
        } else {
            request.predicate = NSPredicate(format: "careRecipient == %@", careRecipient)
        }
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Medication.name, ascending: true)]
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching medications: \(error)")
            return []
        }
    }
    
    // MARK: - Medication Log CRUD
    
    func createMedicationLog(
        medication: Medication,
        scheduledTime: Date,
        wasGiven: Bool = false,
        givenAt: Date? = nil,
        givenBy: Caregiver? = nil,
        notes: String? = nil
    ) -> MedicationLog {
        let log = MedicationLog(context: viewContext)
        log.id = UUID()
        log.medication = medication
        log.scheduledTime = scheduledTime
        log.wasGiven = wasGiven
        log.wasMissed = false
        log.givenAt = givenAt
        log.givenBy = givenBy
        log.notes = notes
        save()
        return log
    }
    
    func markMedicationGiven(log: MedicationLog, by caregiver: Caregiver, notes: String? = nil) {
        log.wasGiven = true
        log.givenAt = Date()
        log.givenBy = caregiver
        log.notes = notes
        save()
    }
    
    func markMedicationMissed(log: MedicationLog) {
        log.wasMissed = true
        save()
    }
    
    // MARK: - Vital Sign CRUD
    
    func createVitalSign(
        type: String,
        value: Double,
        secondaryValue: Double? = nil,
        careRecipient: CareRecipient,
        recordedBy: Caregiver,
        notes: String? = nil
    ) -> VitalSign {
        let vital = VitalSign(context: viewContext)
        vital.id = UUID()
        vital.type = type
        vital.value = value
        if let secondary = secondaryValue {
            vital.secondaryValue = secondary
        }
        vital.careRecipient = careRecipient
        vital.recordedBy = recordedBy
        vital.recordedAt = Date()
        vital.notes = notes
        save()
        return vital
    }
    
    func fetchVitalSigns(for careRecipient: CareRecipient, type: String? = nil, limit: Int = 30) -> [VitalSign] {
        let request: NSFetchRequest<VitalSign> = VitalSign.fetchRequest()
        if let type = type {
            request.predicate = NSPredicate(format: "careRecipient == %@ AND type == %@", careRecipient, type)
        } else {
            request.predicate = NSPredicate(format: "careRecipient == %@", careRecipient)
        }
        request.sortDescriptors = [NSSortDescriptor(keyPath: \VitalSign.recordedAt, ascending: false)]
        request.fetchLimit = limit
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching vital signs: \(error)")
            return []
        }
    }
    
    // MARK: - Incident CRUD
    
    func createIncident(
        type: String,
        severity: String,
        description: String,
        careRecipient: CareRecipient,
        reportedBy: Caregiver,
        actionTaken: String? = nil,
        followUpNeeded: Bool = false,
        photoData: Data? = nil
    ) -> Incident {
        let incident = Incident(context: viewContext)
        incident.id = UUID()
        incident.type = type
        incident.severity = severity
        incident.descriptionText = description
        incident.careRecipient = careRecipient
        incident.reportedBy = reportedBy
        incident.occurredAt = Date()
        incident.actionTaken = actionTaken
        incident.followUpNeeded = followUpNeeded
        incident.photoData = photoData
        save()
        return incident
    }
    
    func fetchIncidents(for careRecipient: CareRecipient, limit: Int = 20) -> [Incident] {
        let request: NSFetchRequest<Incident> = Incident.fetchRequest()
        request.predicate = NSPredicate(format: "careRecipient == %@", careRecipient)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Incident.occurredAt, ascending: false)]
        request.fetchLimit = limit
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching incidents: \(error)")
            return []
        }
    }
    
    // MARK: - Appointment CRUD
    
    func createAppointment(
        doctorName: String,
        appointmentDate: Date,
        appointmentType: String,
        careRecipient: CareRecipient,
        assignedCaregiver: Caregiver? = nil,
        location: String? = nil,
        questionsToAsk: String? = nil
    ) -> Appointment {
        let appointment = Appointment(context: viewContext)
        appointment.id = UUID()
        appointment.doctorName = doctorName
        appointment.appointmentDate = appointmentDate
        appointment.appointmentType = appointmentType
        appointment.careRecipient = careRecipient
        appointment.assignedCaregiver = assignedCaregiver
        appointment.location = location
        appointment.questionsToAsk = questionsToAsk
        appointment.followUpNeeded = false
        save()
        return appointment
    }
    
    func fetchUpcomingAppointments(for careRecipient: CareRecipient, limit: Int = 10) -> [Appointment] {
        let request: NSFetchRequest<Appointment> = Appointment.fetchRequest()
        request.predicate = NSPredicate(
            format: "careRecipient == %@ AND appointmentDate >= %@",
            careRecipient, Date() as NSDate
        )
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Appointment.appointmentDate, ascending: true)]
        request.fetchLimit = limit
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching appointments: \(error)")
            return []
        }
    }
    
    // MARK: - Announcement CRUD
    
    func createAnnouncement(
        title: String,
        content: String,
        careRecipient: CareRecipient,
        postedBy: Caregiver,
        isPinned: Bool = false
    ) -> Announcement {
        let announcement = Announcement(context: viewContext)
        announcement.id = UUID()
        announcement.title = title
        announcement.content = content
        announcement.careRecipient = careRecipient
        announcement.postedBy = postedBy
        announcement.isPinned = isPinned
        announcement.createdAt = Date()
        save()
        return announcement
    }
    
    func fetchAnnouncements(for careRecipient: CareRecipient, limit: Int = 20) -> [Announcement] {
        let request: NSFetchRequest<Announcement> = Announcement.fetchRequest()
        request.predicate = NSPredicate(format: "careRecipient == %@", careRecipient)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Announcement.isPinned, ascending: false),
            NSSortDescriptor(keyPath: \Announcement.createdAt, ascending: false)
        ]
        request.fetchLimit = limit
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching announcements: \(error)")
            return []
        }
    }
    
    // MARK: - Delete
    
    func delete(_ object: NSManagedObject) {
        viewContext.delete(object)
        save()
    }
    
    // MARK: - Statistics
    
    func getShiftHours(for caregiver: Caregiver, from startDate: Date, to endDate: Date) -> Double {
        let request: NSFetchRequest<Shift> = Shift.fetchRequest()
        request.predicate = NSPredicate(
            format: "assignedTo == %@ AND startTime >= %@ AND startTime <= %@",
            caregiver, startDate as NSDate, endDate as NSDate
        )
        
        do {
            let shifts = try viewContext.fetch(request)
            return shifts.reduce(0) { total, shift in
                let hours = shift.endTime?.timeIntervalSince(shift.startTime ?? Date()) ?? 0
                return total + (hours / 3600)
            }
        } catch {
            print("Error calculating shift hours: \(error)")
            return 0
        }
    }
    
    func getCoverageGaps(for careRecipient: CareRecipient, from startDate: Date, to endDate: Date) -> [DateInterval] {
        let shifts = fetchShifts(for: careRecipient, from: startDate, to: endDate)
        var gaps: [DateInterval] = []
        
        guard !shifts.isEmpty else {
            return [DateInterval(start: startDate, end: endDate)]
        }
        
        // Sort shifts by start time
        let sortedShifts = shifts.sorted { ($0.startTime ?? Date()) < ($1.startTime ?? Date()) }
        
        // Check gap before first shift
        if let firstShift = sortedShifts.first,
           let firstStart = firstShift.startTime,
           firstStart > startDate {
            gaps.append(DateInterval(start: startDate, end: firstStart))
        }
        
        // Check gaps between shifts
        for i in 0..<(sortedShifts.count - 1) {
            guard let currentEnd = sortedShifts[i].endTime,
                  let nextStart = sortedShifts[i + 1].startTime else { continue }
            
            if nextStart > currentEnd {
                gaps.append(DateInterval(start: currentEnd, end: nextStart))
            }
        }
        
        // Check gap after last shift
        if let lastShift = sortedShifts.last,
           let lastEnd = lastShift.endTime,
           lastEnd < endDate {
            gaps.append(DateInterval(start: lastEnd, end: endDate))
        }
        
        return gaps
    }
}
