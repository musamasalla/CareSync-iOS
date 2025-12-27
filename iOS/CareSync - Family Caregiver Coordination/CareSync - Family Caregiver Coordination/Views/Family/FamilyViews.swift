//
//  FamilyViews.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI

// MARK: - Family Hub View

struct FamilyHubView: View {
    let careRecipient: CareRecipient?
    
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var caregivers: [Caregiver] = []
    @State private var announcements: [Announcement] = []
    @State private var showingAddCaregiver = false
    @State private var showingAddAnnouncement = false
    @State private var showingGroupChat = false
    @State private var showingPremiumSheet = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.lg) {
                // Group Chat Button (Premium)
                Button {
                    if subscriptionManager.canAccessGroupChat {
                        showingGroupChat = true
                    } else {
                        showingPremiumSheet = true
                    }
                } label: {
                    CSCard {
                        HStack {
                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                .font(.title2)
                                .foregroundColor(.csPrimary)
                            
                            VStack(alignment: .leading) {
                                Text("Family Chat")
                                    .font(.csBodyLarge)
                                    .foregroundColor(.csTextPrimary)
                                Text("Coordinate with your care circle")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                            }
                            
                            Spacer()
                            
                            if !subscriptionManager.canAccessGroupChat {
                                Image(systemName: "crown.fill")
                                    .foregroundColor(.csWarning)
                            }
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.csTextTertiary)
                        }
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, CSSpacing.md)
                
                // Care Circle Section
                VStack(alignment: .leading, spacing: CSSpacing.sm) {
                    HStack {
                        Text("Care Circle")
                            .font(.csHeadingMedium)
                        
                        Spacer()
                        
                        Button {
                            showingAddCaregiver = true
                        } label: {
                            Image(systemName: "person.badge.plus")
                                .foregroundColor(.csPrimary)
                        }
                    }
                    .padding(.horizontal, CSSpacing.md)
                    
                    if caregivers.isEmpty {
                        CSCard {
                            CSEmptyState(
                                icon: "person.3",
                                title: "No Caregivers",
                                message: "Invite family members to join"
                            )
                        }
                        .padding(.horizontal, CSSpacing.md)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: CSSpacing.md) {
                                ForEach(caregivers, id: \.id) { caregiver in
                                    CaregiverBubble(caregiver: caregiver)
                                }
                            }
                            .padding(.horizontal, CSSpacing.md)
                        }
                    }
                }
                
                // Hours This Week
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.sm) {
                        Text("Hours This Week")
                            .font(.csHeadingSmall)
                        
                        ForEach(caregivers, id: \.id) { caregiver in
                            CaregiverHoursRow(caregiver: caregiver)
                        }
                    }
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Announcements Section
                VStack(alignment: .leading, spacing: CSSpacing.sm) {
                    HStack {
                        Text("Announcements")
                            .font(.csHeadingMedium)
                        
                        Spacer()
                        
                        Button {
                            showingAddAnnouncement = true
                        } label: {
                            Image(systemName: "plus.circle")
                                .foregroundColor(.csPrimary)
                        }
                    }
                    .padding(.horizontal, CSSpacing.md)
                    
                    if announcements.isEmpty {
                        CSCard {
                            CSEmptyState(
                                icon: "megaphone",
                                title: "No Announcements",
                                message: "Share updates with your care circle"
                            )
                        }
                        .padding(.horizontal, CSSpacing.md)
                    } else {
                        ForEach(announcements, id: \.id) { announcement in
                            AnnouncementCard(announcement: announcement)
                        }
                        .padding(.horizontal, CSSpacing.md)
                    }
                }
            }
            .padding(.vertical, CSSpacing.md)
        }
        .background(Color.csBackground)
        .navigationTitle("Family")
        .sheet(isPresented: $showingAddCaregiver) {
            AddCaregiverView(careRecipient: careRecipient)
        }
        .sheet(isPresented: $showingAddAnnouncement) {
            AddAnnouncementView(careRecipient: careRecipient)
        }
        .sheet(isPresented: $showingGroupChat) {
            GroupChatView(careRecipient: careRecipient)
        }
        .sheet(isPresented: $showingPremiumSheet) {
            PremiumView()
        }
        .onAppear {
            loadData()
        }
    }
    
    private func loadData() {
        guard let careRecipient = careRecipient else { return }
        caregivers = dataManager.fetchCaregivers(for: careRecipient)
        announcements = dataManager.fetchAnnouncements(for: careRecipient)
    }
}

// MARK: - Caregiver Bubble

struct CaregiverBubble: View {
    let caregiver: Caregiver
    
    private let colors: [Color] = [.csPrimary, .csSecondary, .purple, .orange, .pink, .teal]
    
    var body: some View {
        VStack(spacing: CSSpacing.xs) {
            ZStack {
                Circle()
                    .fill(colors[Int(caregiver.colorIndex) % colors.count])
                    .frame(width: 60, height: 60)
                
                if let photoData = caregiver.photoData, let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                } else {
                    Text(initials)
                        .font(.csHeadingSmall)
                        .foregroundColor(.white)
                }
                
                // Status indicator
                if caregiver.isCurrentUser {
                    Circle()
                        .fill(Color.csSuccess)
                        .frame(width: 14, height: 14)
                        .overlay(
                            Circle()
                                .stroke(Color.csSurfaceSecondary, lineWidth: 2)
                        )
                        .offset(x: 20, y: 20)
                }
            }
            
            Text(caregiver.name ?? "Unknown")
                .font(.csCaption)
                .foregroundColor(.csTextPrimary)
                .lineLimit(1)
            
            Text(caregiver.relationship ?? "")
                .font(.csCaption)
                .foregroundColor(.csTextTertiary)
        }
        .frame(width: 80)
    }
    
    private var initials: String {
        let name = caregiver.name ?? ""
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))"
        }
        return String(name.prefix(2)).uppercased()
    }
}

// MARK: - Caregiver Hours Row

struct CaregiverHoursRow: View {
    let caregiver: Caregiver
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        HStack {
            Circle()
                .fill(Color.csPrimary.opacity(0.2))
                .frame(width: 36, height: 36)
                .overlay(
                    Text(String(caregiver.name?.prefix(1) ?? "?"))
                        .font(.csBodyMedium)
                        .foregroundColor(.csPrimary)
                )
            
            Text(caregiver.name ?? "Unknown")
                .font(.csBodyMedium)
            
            Spacer()
            
            Text("\(hoursThisWeek, specifier: "%.1f") hrs")
                .font(.csBodyMedium)
                .foregroundColor(.csTextSecondary)
        }
        .padding(.vertical, CSSpacing.xs)
    }
    
    private var hoursThisWeek: Double {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
        let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek) ?? Date()
        
        return dataManager.getShiftHours(for: caregiver, from: startOfWeek, to: endOfWeek)
    }
}

// MARK: - Announcement Card

struct AnnouncementCard: View {
    let announcement: Announcement
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                HStack {
                    if announcement.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.caption)
                            .foregroundColor(.csWarning)
                    }
                    
                    Text(announcement.title ?? "Announcement")
                        .font(.csBodyLarge)
                        .foregroundColor(.csTextPrimary)
                    
                    Spacer()
                    
                    if let date = announcement.createdAt {
                        Text(date.formatted(.relative(presentation: .named)))
                            .font(.csCaption)
                            .foregroundColor(.csTextTertiary)
                    }
                }
                
                if let content = announcement.content {
                    Text(content)
                        .font(.csBodyMedium)
                        .foregroundColor(.csTextSecondary)
                }
                
                if let poster = announcement.postedBy {
                    Text("Posted by \(poster.name ?? "Unknown")")
                        .font(.csCaption)
                        .foregroundColor(.csTextTertiary)
                }
            }
        }
    }
}

// MARK: - Add Caregiver View

struct AddCaregiverView: View {
    let careRecipient: CareRecipient?
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    @State private var name: String = ""
    @State private var relationship: String = "Sibling"
    @State private var role: String = "Caregiver"
    @State private var phone: String = ""
    @State private var email: String = ""
    
    private let relationships = ["Spouse", "Child", "Sibling", "Parent", "Friend", "Professional", "Other"]
    private let roles = ["Primary", "Caregiver", "Backup", "Night Shift", "Weekend"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Contact Information") {
                    TextField("Name", text: $name)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }
                
                Section("Role") {
                    Picker("Relationship", selection: $relationship) {
                        ForEach(relationships, id: \.self) { rel in
                            Text(rel).tag(rel)
                        }
                    }
                    
                    Picker("Role", selection: $role) {
                        ForEach(roles, id: \.self) { r in
                            Text(r).tag(r)
                        }
                    }
                }
                
                Section {
                    Text("An invitation will be sent to join your care circle")
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
            }
            .navigationTitle("Add Caregiver")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send Invite") {
                        addCaregiver()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func addCaregiver() {
        guard let careRecipient = careRecipient else { return }
        
        _ = dataManager.createCaregiver(
            name: name,
            relationship: relationship,
            role: role,
            phone: phone.isEmpty ? nil : phone,
            email: email.isEmpty ? nil : email,
            isCurrentUser: false,
            isPrimary: role == "Primary",
            colorIndex: Int.random(in: 0...5),
            careRecipient: careRecipient
        )
        
        dismiss()
    }
}

// MARK: - Add Announcement View

struct AddAnnouncementView: View {
    let careRecipient: CareRecipient?
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var isPinned: Bool = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Announcement") {
                    TextField("Title", text: $title)
                    
                    TextField("Message", text: $content, axis: .vertical)
                        .lineLimit(5...10)
                }
                
                Section {
                    Toggle("Pin to top", isOn: $isPinned)
                }
            }
            .navigationTitle("New Announcement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        postAnnouncement()
                    }
                    .disabled(title.isEmpty || content.isEmpty)
                }
            }
        }
    }
    
    private func postAnnouncement() {
        guard let careRecipient = careRecipient,
              let caregiver = dataManager.fetchCurrentCaregiver() else { return }
        
        _ = dataManager.createAnnouncement(
            title: title,
            content: content,
            careRecipient: careRecipient,
            postedBy: caregiver,
            isPinned: isPinned
        )
        
        dismiss()
    }
}

// MARK: - Group Chat View

struct GroupChatView: View {
    let careRecipient: CareRecipient?
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var messageText: String = ""
    @State private var messages: [ChatMessage] = []
    
    // Local chat message struct
    struct ChatMessage: Identifiable {
        let id = UUID()
        let senderName: String
        let senderInitials: String
        let content: String
        let timestamp: Date
        let isCurrentUser: Bool
        let color: Color
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Messages List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: CSSpacing.sm) {
                            ForEach(messages) { message in
                                ChatMessageBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding(CSSpacing.md)
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastMessage = messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                Divider()
                
                // Message Input
                HStack(spacing: CSSpacing.sm) {
                    TextField("Type a message...", text: $messageText)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.send)
                        .onSubmit {
                            sendMessage()
                        }
                    
                    Button {
                        sendMessage()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title)
                            .foregroundColor(messageText.isEmpty ? .csTextTertiary : .csPrimary)
                    }
                    .disabled(messageText.isEmpty)
                }
                .padding(CSSpacing.md)
                .background(Color.csSurfaceSecondary)
            }
            .background(Color.csBackground)
            .navigationTitle("Family Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                loadSampleMessages()
            }
        }
    }
    
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let newMessage = ChatMessage(
            senderName: "You",
            senderInitials: "ME",
            content: messageText,
            timestamp: Date(),
            isCurrentUser: true,
            color: .csPrimary
        )
        
        messages.append(newMessage)
        messageText = ""
    }
    
    private func loadSampleMessages() {
        // Sample messages to demonstrate the chat
        messages = [
            ChatMessage(
                senderName: "Sarah",
                senderInitials: "SA",
                content: "Hi everyone! Just wanted to let you know Dad had a good morning. He ate all his breakfast! 🎉",
                timestamp: Date().addingTimeInterval(-3600 * 2),
                isCurrentUser: false,
                color: .csSecondary
            ),
            ChatMessage(
                senderName: "Michael",
                senderInitials: "MI",
                content: "That's great news! Did he take his morning medications?",
                timestamp: Date().addingTimeInterval(-3600 * 1.5),
                isCurrentUser: false,
                color: .purple
            ),
            ChatMessage(
                senderName: "Sarah",
                senderInitials: "SA",
                content: "Yes, all medications given on time. I logged them in the app.",
                timestamp: Date().addingTimeInterval(-3600),
                isCurrentUser: false,
                color: .csSecondary
            ),
            ChatMessage(
                senderName: "Jennifer",
                senderInitials: "JE",
                content: "Perfect! I'll be there at 2pm for my shift. Anything I should know?",
                timestamp: Date().addingTimeInterval(-1800),
                isCurrentUser: false,
                color: .orange
            ),
            ChatMessage(
                senderName: "Sarah",
                senderInitials: "SA",
                content: "He mentioned wanting to go for a short walk if the weather is nice. Doctor said light exercise is good for him.",
                timestamp: Date().addingTimeInterval(-900),
                isCurrentUser: false,
                color: .csSecondary
            )
        ]
    }
}

struct ChatMessageBubble: View {
    let message: GroupChatView.ChatMessage
    
    var body: some View {
        HStack(alignment: .bottom, spacing: CSSpacing.sm) {
            if message.isCurrentUser {
                Spacer()
            } else {
                // Avatar
                Circle()
                    .fill(message.color)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Text(message.senderInitials)
                            .font(.csCaption)
                            .foregroundColor(.white)
                    )
            }
            
            VStack(alignment: message.isCurrentUser ? .trailing : .leading, spacing: 2) {
                if !message.isCurrentUser {
                    Text(message.senderName)
                        .font(.csCaption)
                        .foregroundColor(.csTextSecondary)
                }
                
                Text(message.content)
                    .font(.csBodyMedium)
                    .padding(.horizontal, CSSpacing.sm)
                    .padding(.vertical, CSSpacing.xs)
                    .background(message.isCurrentUser ? Color.csPrimary : Color.csSurfaceSecondary)
                    .foregroundColor(message.isCurrentUser ? .white : .csTextPrimary)
                    .cornerRadius(CSRadius.large)
                
                Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 10))
                    .foregroundColor(.csTextTertiary)
            }
            
            if !message.isCurrentUser {
                Spacer()
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        FamilyHubView(careRecipient: nil)
            .environmentObject(DataManager.shared)
            .environmentObject(SubscriptionManager.shared)
    }
}
