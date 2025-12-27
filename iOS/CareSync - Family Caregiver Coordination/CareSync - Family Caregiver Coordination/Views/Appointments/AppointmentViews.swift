//
//  AppointmentViews.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI
import CoreData

// MARK: - Appointments List View

struct AppointmentsListView: View {
    let careRecipient: CareRecipient?
    
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddSheet = false
    @State private var appointments: [Appointment] = []
    @State private var selectedAppointment: Appointment?
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.md) {
                if appointments.isEmpty {
                    CSEmptyState(
                        icon: "calendar.badge.plus",
                        title: "No Appointments",
                        message: "Schedule doctor visits and medical appointments"
                    )
                    .padding(.top, 60)
                } else {
                    // Upcoming Section
                    VStack(alignment: .leading, spacing: CSSpacing.sm) {
                        Text("Upcoming")
                            .font(.csHeadingSmall)
                            .foregroundColor(.csTextPrimary)
                            .padding(.horizontal, CSSpacing.md)
                        
                        ForEach(upcomingAppointments, id: \.id) { appointment in
                            AppointmentCard(appointment: appointment)
                                .onTapGesture {
                                    selectedAppointment = appointment
                                }
                        }
                        .padding(.horizontal, CSSpacing.md)
                    }
                    
                    // Past Section
                    if !pastAppointments.isEmpty {
                        VStack(alignment: .leading, spacing: CSSpacing.sm) {
                            Text("Past")
                                .font(.csHeadingSmall)
                                .foregroundColor(.csTextSecondary)
                                .padding(.horizontal, CSSpacing.md)
                            
                            ForEach(pastAppointments.prefix(5), id: \.id) { appointment in
                                AppointmentCard(appointment: appointment, isPast: true)
                                    .onTapGesture {
                                        selectedAppointment = appointment
                                    }
                            }
                            .padding(.horizontal, CSSpacing.md)
                        }
                    }
                }
            }
            .padding(.vertical, CSSpacing.md)
        }
        .background(Color.csBackground)
        .navigationTitle("Appointments")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.csPrimary)
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddAppointmentView(careRecipient: careRecipient)
        }
        .sheet(item: $selectedAppointment) { appointment in
            AppointmentDetailView(appointment: appointment)
        }
        .onAppear {
            loadAppointments()
        }
    }
    
    private var upcomingAppointments: [Appointment] {
        appointments.filter { ($0.appointmentDate ?? Date()) >= Date() }
    }
    
    private var pastAppointments: [Appointment] {
        appointments.filter { ($0.appointmentDate ?? Date()) < Date() }
    }
    
    private func loadAppointments() {
        guard let careRecipient = careRecipient else { return }
        appointments = dataManager.fetchUpcomingAppointments(for: careRecipient, limit: 50)
    }
}

// MARK: - Appointment Card

struct AppointmentCard: View {
    let appointment: Appointment
    var isPast: Bool = false
    
    var body: some View {
        CSCard {
            HStack(spacing: CSSpacing.md) {
                // Date Box
                VStack(spacing: 2) {
                    if let date = appointment.appointmentDate {
                        Text(date.formatted(.dateTime.month(.abbreviated)))
                            .font(.csCaption)
                            .foregroundColor(isPast ? .csTextTertiary : .csPrimary)
                        Text(date.formatted(.dateTime.day()))
                            .font(.csDisplaySmall)
                            .foregroundColor(isPast ? .csTextSecondary : .csTextPrimary)
                        Text(date.formatted(.dateTime.weekday(.abbreviated)))
                            .font(.csCaption)
                            .foregroundColor(.csTextTertiary)
                    }
                }
                .frame(width: 60)
                .padding(CSSpacing.sm)
                .background(isPast ? Color.csSurfaceSecondary : Color.csPrimary.opacity(0.1))
                .cornerRadius(CSRadius.small)
                
                // Details
                VStack(alignment: .leading, spacing: CSSpacing.xs) {
                    Text(appointment.appointmentType ?? "Appointment")
                        .font(.csBodyLarge)
                        .foregroundColor(isPast ? .csTextSecondary : .csTextPrimary)
                    
                    if let doctor = appointment.doctorName {
                        HStack(spacing: 4) {
                            Image(systemName: "stethoscope")
                                .font(.caption)
                            Text(doctor)
                        }
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                    }
                    
                    if let location = appointment.location {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin")
                                .font(.caption)
                            Text(location)
                        }
                        .font(.csCaption)
                        .foregroundColor(.csTextTertiary)
                    }
                    
                    if let date = appointment.appointmentDate {
                        Text(date.formatted(date: .omitted, time: .shortened))
                            .font(.csCaption)
                            .foregroundColor(.csPrimary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.csTextTertiary)
            }
        }
        .opacity(isPast ? 0.7 : 1.0)
    }
}

// MARK: - Add Appointment View

struct AddAppointmentView: View {
    let careRecipient: CareRecipient?
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @StateObject private var calendarService = CalendarService.shared
    
    @State private var doctorName: String = ""
    @State private var appointmentType: String = "Check-up"
    @State private var appointmentDate = Date()
    @State private var location: String = ""
    @State private var questionsToAsk: String = ""
    @State private var addToCalendar = true
    @State private var isSaving = false
    
    private let appointmentTypes = [
        "Check-up", "Follow-up", "Specialist", "Lab Work",
        "Imaging", "Therapy", "Dental", "Eye Exam", "Other"
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Appointment Details") {
                    TextField("Doctor Name", text: $doctorName)
                    
                    Picker("Type", selection: $appointmentType) {
                        ForEach(appointmentTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    
                    DatePicker("Date & Time", selection: $appointmentDate)
                    
                    TextField("Location/Clinic", text: $location)
                }
                
                Section("Preparation") {
                    TextField("Questions to ask...", text: $questionsToAsk, axis: .vertical)
                        .lineLimit(5...10)
                }
                
                Section("Calendar") {
                    Toggle(isOn: $addToCalendar) {
                        HStack {
                            Image(systemName: "calendar.badge.plus")
                                .foregroundColor(.csPrimary)
                            Text("Add to Calendar")
                        }
                    }
                    
                    if addToCalendar && !calendarService.hasCalendarAccess {
                        Text("Calendar access will be requested when saving")
                            .font(.csCaption)
                            .foregroundColor(.csTextSecondary)
                    }
                }
            }
            .navigationTitle("New Appointment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveAppointment()
                    }
                    .disabled(doctorName.isEmpty || isSaving)
                }
            }
        }
    }
    
    private func saveAppointment() {
        guard let careRecipient = careRecipient else { return }
        isSaving = true
        
        _ = dataManager.createAppointment(
            doctorName: doctorName,
            appointmentDate: appointmentDate,
            appointmentType: appointmentType,
            careRecipient: careRecipient,
            location: location.isEmpty ? nil : location,
            questionsToAsk: questionsToAsk.isEmpty ? nil : questionsToAsk
        )
        
        // Add to calendar if requested
        if addToCalendar {
            Task {
                let title = "\(appointmentType) with \(doctorName)"
                _ = await calendarService.addAppointmentToCalendar(
                    title: title,
                    location: location.isEmpty ? nil : location,
                    startDate: appointmentDate,
                    notes: questionsToAsk.isEmpty ? nil : "Questions: \(questionsToAsk)",
                    careRecipientName: careRecipient.name ?? "Care Recipient"
                )
                
                await MainActor.run {
                    isSaving = false
                    dismiss()
                }
            }
        } else {
            dismiss()
        }
    }
}

// MARK: - Appointment Detail View

struct AppointmentDetailView: View {
    let appointment: Appointment
    
    @Environment(\.dismiss) var dismiss
    @State private var showingNotes = false
    @State private var postNotes: String = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.md) {
                    // Header
                    CSCard {
                        VStack(spacing: CSSpacing.md) {
                            Image(systemName: "calendar.badge.clock")
                                .font(.system(size: 48))
                                .foregroundColor(.csPrimary)
                            
                            Text(appointment.appointmentType ?? "Appointment")
                                .font(.csHeadingMedium)
                            
                            if let date = appointment.appointmentDate {
                                Text(date.formatted(date: .long, time: .shortened))
                                    .font(.csBodyMedium)
                                    .foregroundColor(.csTextSecondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, CSSpacing.md)
                    
                    // Doctor Info
                    CSCard {
                        VStack(alignment: .leading, spacing: CSSpacing.sm) {
                            Label("Doctor", systemImage: "stethoscope")
                                .font(.csCaption)
                                .foregroundColor(.csTextSecondary)
                            
                            Text(appointment.doctorName ?? "Not specified")
                                .font(.csBodyLarge)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, CSSpacing.md)
                    
                    // Location
                    if let location = appointment.location, !location.isEmpty {
                        CSCard {
                            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                                Label("Location", systemImage: "mappin.circle")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                                
                                Text(location)
                                    .font(.csBodyLarge)
                                
                                Button("Get Directions") {
                                    // Open Maps
                                }
                                .font(.csBodyMedium)
                                .foregroundColor(.csPrimary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, CSSpacing.md)
                    }
                    
                    // Questions to Ask
                    if let questions = appointment.questionsToAsk, !questions.isEmpty {
                        CSCard {
                            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                                Label("Questions to Ask", systemImage: "questionmark.circle")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                                
                                Text(questions)
                                    .font(.csBodyMedium)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, CSSpacing.md)
                    }
                    
                    // Actions
                    VStack(spacing: CSSpacing.sm) {
                        Button {
                            showingNotes = true
                        } label: {
                            Label("Add Post-Appointment Notes", systemImage: "note.text.badge.plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(CSSecondaryButtonStyle())
                    }
                    .padding(.horizontal, CSSpacing.md)
                }
                .padding(.vertical, CSSpacing.md)
            }
            .background(Color.csBackground)
            .navigationTitle("Appointment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingNotes) {
                PostAppointmentNotesView(appointment: appointment)
            }
        }
    }
}

// MARK: - Post Appointment Notes View

struct PostAppointmentNotesView: View {
    let appointment: Appointment
    
    @Environment(\.dismiss) var dismiss
    @State private var notes: String = ""
    @State private var followUpNeeded: Bool = false
    @State private var followUpDate: Date = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                Section("What happened at the appointment?") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 150)
                }
                
                Section("Follow-up") {
                    Toggle("Follow-up needed", isOn: $followUpNeeded)
                    
                    if followUpNeeded {
                        DatePicker("Follow-up date", selection: $followUpDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("Post-Appointment Notes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        // Save notes
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Medical Contacts View

struct MedicalContactsView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddSheet = false
    @State private var contacts: [MedicalContact] = []
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.md) {
                if contacts.isEmpty {
                    CSEmptyState(
                        icon: "person.2.badge.gearshape",
                        title: "No Contacts",
                        message: "Add doctors, pharmacies, and emergency contacts"
                    )
                    .padding(.top, 60)
                } else {
                    // Emergency Contacts
                    let emergencyContacts = contacts.filter { $0.isEmergency }
                    if !emergencyContacts.isEmpty {
                        VStack(alignment: .leading, spacing: CSSpacing.sm) {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.csDanger)
                                Text("Emergency")
                                    .font(.csHeadingSmall)
                            }
                            .padding(.horizontal, CSSpacing.md)
                            
                            ForEach(emergencyContacts, id: \.id) { contact in
                                MedicalContactCard(contact: contact)
                            }
                            .padding(.horizontal, CSSpacing.md)
                        }
                    }
                    
                    // Regular Contacts
                    let regularContacts = contacts.filter { !$0.isEmergency }
                    if !regularContacts.isEmpty {
                        VStack(alignment: .leading, spacing: CSSpacing.sm) {
                            Text("Medical Team")
                                .font(.csHeadingSmall)
                                .padding(.horizontal, CSSpacing.md)
                            
                            ForEach(regularContacts, id: \.id) { contact in
                                MedicalContactCard(contact: contact)
                            }
                            .padding(.horizontal, CSSpacing.md)
                        }
                    }
                }
            }
            .padding(.vertical, CSSpacing.md)
        }
        .background(Color.csBackground)
        .navigationTitle("Medical Contacts")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.csPrimary)
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddMedicalContactView()
        }
    }
}

// MARK: - Medical Contact Card

struct MedicalContactCard: View {
    let contact: MedicalContact
    
    var body: some View {
        CSCard {
            HStack(spacing: CSSpacing.md) {
                Circle()
                    .fill(contact.isEmergency ? Color.csDanger.opacity(0.2) : Color.csPrimary.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: iconForType(contact.contactType ?? ""))
                            .font(.title2)
                            .foregroundColor(contact.isEmergency ? .csDanger : .csPrimary)
                    )
                
                VStack(alignment: .leading, spacing: CSSpacing.xs) {
                    Text(contact.name ?? "Unknown")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextPrimary)
                    
                    if let specialty = contact.specialty {
                        Text(specialty)
                            .font(.csCaption)
                            .foregroundColor(.csTextSecondary)
                    }
                    
                    if let phone = contact.phone {
                        Text(phone)
                            .font(.csCaption)
                            .foregroundColor(.csPrimary)
                    }
                }
                
                Spacer()
                
                Button {
                    if let phone = contact.phone, let url = URL(string: "tel://\(phone)") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Image(systemName: "phone.fill")
                        .font(.title2)
                        .foregroundColor(.csSuccess)
                }
            }
        }
    }
    
    private func iconForType(_ type: String) -> String {
        switch type.lowercased() {
        case "doctor": return "stethoscope"
        case "specialist": return "cross.case.fill"
        case "pharmacy": return "pills.fill"
        case "hospital": return "building.2.fill"
        case "insurance": return "doc.text.fill"
        default: return "person.fill"
        }
    }
}

// MARK: - Add Medical Contact View

struct AddMedicalContactView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    @State private var name: String = ""
    @State private var contactType: String = "Doctor"
    @State private var specialty: String = ""
    @State private var phone: String = ""
    @State private var address: String = ""
    @State private var notes: String = ""
    @State private var isEmergency: Bool = false
    
    private let contactTypes = ["Doctor", "Specialist", "Pharmacy", "Hospital", "Insurance", "Other"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Contact Information") {
                    TextField("Name", text: $name)
                    
                    Picker("Type", selection: $contactType) {
                        ForEach(contactTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    
                    TextField("Specialty (if applicable)", text: $specialty)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                    TextField("Address", text: $address)
                }
                
                Section {
                    Toggle("Emergency Contact", isOn: $isEmergency)
                }
                
                Section("Notes") {
                    TextField("Additional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveContact()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveContact() {
        let contact = MedicalContact(context: dataManager.viewContext)
        contact.id = UUID()
        contact.name = name
        contact.contactType = contactType
        contact.specialty = specialty.isEmpty ? nil : specialty
        contact.phone = phone.isEmpty ? nil : phone
        contact.address = address.isEmpty ? nil : address
        contact.notes = notes.isEmpty ? nil : notes
        contact.isEmergency = isEmergency
        
        dataManager.save()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        AppointmentsListView(careRecipient: nil)
            .environmentObject(DataManager.shared)
    }
}
