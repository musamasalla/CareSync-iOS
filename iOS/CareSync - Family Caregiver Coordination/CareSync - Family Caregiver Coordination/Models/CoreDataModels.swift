//
//  CoreDataModels.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import Foundation
import CoreData

// MARK: - Announcement

@objc(Announcement)
public class Announcement: NSManagedObject {
    @NSManaged public var content: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var isPinned: Bool
    @NSManaged public var title: String?
    @NSManaged public var careRecipient: CareRecipient?
    @NSManaged public var postedBy: Caregiver?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Announcement> {
        return NSFetchRequest<Announcement>(entityName: "Announcement")
    }
}

extension Announcement: Identifiable {}

// MARK: - Appointment

@objc(Appointment)
public class Appointment: NSManagedObject {
    @NSManaged public var appointmentDate: Date?
    @NSManaged public var appointmentType: String?
    @NSManaged public var doctorName: String?
    @NSManaged public var followUpNeeded: Bool
    @NSManaged public var id: UUID?
    @NSManaged public var location: String?
    @NSManaged public var nextAppointmentDate: Date?
    @NSManaged public var notes: String?
    @NSManaged public var questionsToAsk: String?
    @NSManaged public var assignedCaregiver: Caregiver?
    @NSManaged public var careRecipient: CareRecipient?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Appointment> {
        return NSFetchRequest<Appointment>(entityName: "Appointment")
    }
}

extension Appointment: Identifiable {}

// MARK: - CareRecipient

@objc(CareRecipient)
public class CareRecipient: NSManagedObject {
    @NSManaged public var age: Int16
    @NSManaged public var careLevel: String?
    @NSManaged public var careLocation: String?
    @NSManaged public var conditions: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var photoData: Data?
    @NSManaged public var relationship: String?
    @NSManaged public var announcements: NSSet?
    @NSManaged public var appointments: NSSet?
    @NSManaged public var caregivers: NSSet?
    @NSManaged public var careTasks: NSSet?
    @NSManaged public var incidents: NSSet?
    @NSManaged public var medications: NSSet?
    @NSManaged public var shifts: NSSet?
    @NSManaged public var vitalSigns: NSSet?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CareRecipient> {
        return NSFetchRequest<CareRecipient>(entityName: "CareRecipient")
    }
}

extension CareRecipient: Identifiable {}

// MARK: - Caregiver

@objc(Caregiver)
public class Caregiver: NSManagedObject {
    @NSManaged public var colorIndex: Int16
    @NSManaged public var email: String?
    @NSManaged public var id: UUID?
    @NSManaged public var inviteStatus: String?
    @NSManaged public var isCurrentUser: Bool
    @NSManaged public var isPrimary: Bool
    @NSManaged public var name: String?
    @NSManaged public var phone: String?
    @NSManaged public var photoData: Data?
    @NSManaged public var relationship: String?
    @NSManaged public var role: String?
    @NSManaged public var announcements: NSSet?
    @NSManaged public var appointments: NSSet?
    @NSManaged public var careRecipient: CareRecipient?
    @NSManaged public var completedTasks: NSSet?
    @NSManaged public var handoffReports: NSSet?
    @NSManaged public var incidents: NSSet?
    @NSManaged public var medicationLogs: NSSet?
    @NSManaged public var shifts: NSSet?
    @NSManaged public var vitalSigns: NSSet?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Caregiver> {
        return NSFetchRequest<Caregiver>(entityName: "Caregiver")
    }
}

extension Caregiver: Identifiable {}

// MARK: - CareTask

@objc(CareTask)
public class CareTask: NSManagedObject {
    @NSManaged public var category: String?
    @NSManaged public var completedAt: Date?
    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var isCompleted: Bool
    @NSManaged public var isRecurring: Bool
    @NSManaged public var notes: String?
    @NSManaged public var recurringPattern: String?
    @NSManaged public var scheduledTime: Date?
    @NSManaged public var title: String?
    @NSManaged public var careRecipient: CareRecipient?
    @NSManaged public var completedBy: Caregiver?
    @NSManaged public var shift: Shift?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CareTask> {
        return NSFetchRequest<CareTask>(entityName: "CareTask")
    }
}

extension CareTask: Identifiable {}

// MARK: - HandoffReport

@objc(HandoffReport)
public class HandoffReport: NSManagedObject {
    @NSManaged public var activities: String?
    @NSManaged public var bathroomVisits: Int16
    @NSManaged public var concerns: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var fluidIntake: Int16
    @NSManaged public var id: UUID?
    @NSManaged public var mealsEaten: String?
    @NSManaged public var moodRating: Int16
    @NSManaged public var nextCaregiverNotes: String?
    @NSManaged public var painLevel: Int16
    @NSManaged public var sleepQuality: Int16
    @NSManaged public var caregiver: Caregiver?
    @NSManaged public var shift: Shift?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<HandoffReport> {
        return NSFetchRequest<HandoffReport>(entityName: "HandoffReport")
    }
}

extension HandoffReport: Identifiable {}

// MARK: - Incident

@objc(Incident)
public class Incident: NSManagedObject {
    @NSManaged public var actionTaken: String?
    @NSManaged public var descriptionText: String?
    @NSManaged public var followUpNeeded: Bool
    @NSManaged public var id: UUID?
    @NSManaged public var occurredAt: Date?
    @NSManaged public var photoData: Data?
    @NSManaged public var severity: String?
    @NSManaged public var type: String?
    @NSManaged public var careRecipient: CareRecipient?
    @NSManaged public var reportedBy: Caregiver?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Incident> {
        return NSFetchRequest<Incident>(entityName: "Incident")
    }
}

extension Incident: Identifiable {}

// MARK: - MedicalContact

@objc(MedicalContact)
public class MedicalContact: NSManagedObject {
    @NSManaged public var address: String?
    @NSManaged public var contactType: String?
    @NSManaged public var id: UUID?
    @NSManaged public var isEmergency: Bool
    @NSManaged public var name: String?
    @NSManaged public var notes: String?
    @NSManaged public var phone: String?
    @NSManaged public var specialty: String?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<MedicalContact> {
        return NSFetchRequest<MedicalContact>(entityName: "MedicalContact")
    }
}

extension MedicalContact: Identifiable {}

// MARK: - Medication

@objc(Medication)
public class Medication: NSManagedObject {
    @NSManaged public var dosage: String?
    @NSManaged public var form: String?
    @NSManaged public var frequency: String?
    @NSManaged public var id: UUID?
    @NSManaged public var isActive: Bool
    @NSManaged public var name: String?
    @NSManaged public var pharmacy: String?
    @NSManaged public var pillPhotoData: Data?
    @NSManaged public var prescribingDoctor: String?
    @NSManaged public var purpose: String?
    @NSManaged public var refillDate: Date?
    @NSManaged public var times: String?
    @NSManaged public var careRecipient: CareRecipient?
    @NSManaged public var logs: NSSet?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Medication> {
        return NSFetchRequest<Medication>(entityName: "Medication")
    }
}

extension Medication: Identifiable {}

// MARK: - MedicationLog

@objc(MedicationLog)
public class MedicationLog: NSManagedObject {
    @NSManaged public var givenAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var notes: String?
    @NSManaged public var painLevelAfter: Int16
    @NSManaged public var painLevelBefore: Int16
    @NSManaged public var scheduledTime: Date?
    @NSManaged public var wasGiven: Bool
    @NSManaged public var wasMissed: Bool
    @NSManaged public var givenBy: Caregiver?
    @NSManaged public var medication: Medication?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<MedicationLog> {
        return NSFetchRequest<MedicationLog>(entityName: "MedicationLog")
    }
}

extension MedicationLog: Identifiable {}

// MARK: - Shift

@objc(Shift)
public class Shift: NSManagedObject {
    @NSManaged public var endTime: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var isRecurring: Bool
    @NSManaged public var location: String?
    @NSManaged public var recurringPattern: String?
    @NSManaged public var specialInstructions: String?
    @NSManaged public var startTime: Date?
    @NSManaged public var status: String?
    @NSManaged public var assignedTo: Caregiver?
    @NSManaged public var careRecipient: CareRecipient?
    @NSManaged public var handoffReport: HandoffReport?
    @NSManaged public var tasks: NSSet?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Shift> {
        return NSFetchRequest<Shift>(entityName: "Shift")
    }
}

extension Shift: Identifiable {}

// MARK: - VitalSign

@objc(VitalSign)
public class VitalSign: NSManagedObject {
    @NSManaged public var id: UUID?
    @NSManaged public var notes: String?
    @NSManaged public var recordedAt: Date?
    @NSManaged public var secondaryValue: Double
    @NSManaged public var type: String?
    @NSManaged public var value: Double
    @NSManaged public var careRecipient: CareRecipient?
    @NSManaged public var recordedBy: Caregiver?
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<VitalSign> {
        return NSFetchRequest<VitalSign>(entityName: "VitalSign")
    }
}

extension VitalSign: Identifiable {}
