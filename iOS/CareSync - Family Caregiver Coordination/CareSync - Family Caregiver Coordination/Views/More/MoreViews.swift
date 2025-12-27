//
//  MoreViews.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import SwiftUI
import StoreKit

// MARK: - More View (Settings Hub)

struct MoreHubView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var showingPremiumSheet = false
    
    var body: some View {
        List {
            // Premium Section
            Section {
                Button {
                    showingPremiumSheet = true
                } label: {
                    HStack {
                        Image(systemName: subscriptionManager.isPremium ? "crown.fill" : "crown")
                            .font(.title2)
                            .foregroundColor(.csWarning)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(subscriptionManager.isPremium ? "Premium Active" : "Upgrade to Premium")
                                .font(.csBodyLarge)
                                .foregroundColor(.csTextPrimary)
                            
                            if subscriptionManager.isTrialActive {
                                Text("\(subscriptionManager.trialDaysRemaining) days left in trial")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                            } else if !subscriptionManager.isPremium {
                                Text("Unlock all features")
                                    .font(.csCaption)
                                    .foregroundColor(.csTextSecondary)
                            }
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.csTextTertiary)
                    }
                }
            }
            
            // Reports Section
            Section("Reports") {
                NavigationLink {
                    WeeklyReportView()
                } label: {
                    Label("Weekly Summary", systemImage: "chart.bar.doc.horizontal")
                }
                
                NavigationLink {
                    MonthlyReportView()
                } label: {
                    Label("Monthly Report", systemImage: "calendar.badge.clock")
                }
                
                NavigationLink {
                    CareBurdenAnalysisView()
                } label: {
                    Label("Care Burden Analysis", systemImage: "chart.pie")
                }
                
                Button {
                    // Export as PDF
                } label: {
                    Label("Export to PDF", systemImage: "doc.richtext")
                }
            }
            
            // Settings Section
            Section("Settings") {
                NavigationLink {
                    NotificationSettingsView()
                } label: {
                    Label("Notifications", systemImage: "bell.badge")
                }
                
                NavigationLink {
                    AppearanceSettingsView()
                } label: {
                    Label("Appearance", systemImage: "paintbrush")
                }
                
                NavigationLink {
                    PrivacySecurityView()
                } label: {
                    Label("Privacy & Security", systemImage: "lock.shield")
                }
            }
            
            // Account Section
            Section("Account") {
                NavigationLink {
                    ProfileView()
                } label: {
                    Label("My Profile", systemImage: "person.circle")
                }
                
                NavigationLink {
                    CareRecipientSettingsView()
                } label: {
                    Label("Care Recipient Settings", systemImage: "heart.circle")
                }
            }
            
            // Support Section
            Section("Support") {
                NavigationLink {
                    HelpCenterView()
                } label: {
                    Label("Help Center", systemImage: "questionmark.circle")
                }
                
                Button {
                    // Open email
                    if let url = URL(string: "mailto:support@caresync.app") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label("Contact Support", systemImage: "envelope")
                }
                
                NavigationLink {
                    AboutView()
                } label: {
                    Label("About CareSync", systemImage: "info.circle")
                }
            }
            
            // App Info
            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.csTextSecondary)
                }
            }
        }
        .navigationTitle("More")
        .sheet(isPresented: $showingPremiumSheet) {
            PremiumView()
        }
    }
}

// MARK: - Premium View

struct PremiumView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CSSpacing.xl) {
                    // Header
                    VStack(spacing: CSSpacing.md) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.csWarning)
                        
                        Text("CareSync Premium")
                            .font(.csDisplayMedium)
                        
                        Text("Unlock the full potential of family caregiving")
                            .font(.csBodyMedium)
                            .foregroundColor(.csTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, CSSpacing.xl)
                    
                    // Features
                    VStack(alignment: .leading, spacing: CSSpacing.md) {
                        PremiumFeatureRow(icon: "person.3.fill", title: "Unlimited Caregivers", subtitle: "Add your entire care circle")
                        PremiumFeatureRow(icon: "chart.bar.fill", title: "Advanced Reports", subtitle: "Weekly, monthly & care burden analysis")
                        PremiumFeatureRow(icon: "doc.richtext", title: "PDF Export", subtitle: "Share reports with doctors")
                        PremiumFeatureRow(icon: "bell.badge.fill", title: "Priority Alerts", subtitle: "Critical notifications")
                        PremiumFeatureRow(icon: "icloud.fill", title: "Cloud Backup", subtitle: "Never lose your data")
                        PremiumFeatureRow(icon: "message.fill", title: "Group Chat", subtitle: "Real-time family messaging")
                    }
                    .padding(.horizontal, CSSpacing.lg)
                    
                    // Pricing
                    VStack(spacing: CSSpacing.md) {
                        ForEach(subscriptionManager.products, id: \.id) { product in
                            Button {
                                Task {
                                    try? await subscriptionManager.purchase(product)
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(product.displayName)
                                            .font(.csBodyLarge)
                                        Text(product.description)
                                            .font(.csCaption)
                                            .foregroundColor(.csTextSecondary)
                                    }
                                    Spacer()
                                    Text(product.displayPrice)
                                        .font(.csHeadingSmall)
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.csSurfaceSecondary)
                                .cornerRadius(CSRadius.medium)
                                .overlay(
                                    RoundedRectangle(cornerRadius: CSRadius.medium)
                                        .stroke(Color.csPrimary, lineWidth: 2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, CSSpacing.lg)
                    
                    // Restore
                    Button("Restore Purchases") {
                        Task {
                            await subscriptionManager.restorePurchases()
                        }
                    }
                    .font(.csBodyMedium)
                    .foregroundColor(.csPrimary)
                    
                    Spacer()
                }
            }
            .background(Color.csBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Premium Feature Row

struct PremiumFeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: CSSpacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.csPrimary)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.csBodyLarge)
                    .foregroundColor(.csTextPrimary)
                Text(subtitle)
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
            }
        }
    }
}

// MARK: - Placeholder Views

struct WeeklyReportView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.lg) {
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.sm) {
                        Text("Weekly Summary")
                            .font(.csHeadingMedium)
                        Text("Week of \(Date().formatted(.dateTime.month().day()))")
                            .font(.csBodyMedium)
                            .foregroundColor(.csTextSecondary)
                        
                        Divider()
                        
                        HStack {
                            ReportStatBox(title: "Shifts", value: "12")
                            ReportStatBox(title: "Hours", value: "84")
                            ReportStatBox(title: "Tasks", value: "47")
                        }
                    }
                }
                .padding(.horizontal, CSSpacing.md)
            }
            .padding(.vertical, CSSpacing.md)
        }
        .background(Color.csBackground)
        .navigationTitle("Weekly Report")
    }
}

struct ReportStatBox: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(value)
                .font(.csDisplaySmall)
                .foregroundColor(.csPrimary)
            Text(title)
                .font(.csCaption)
                .foregroundColor(.csTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct MonthlyReportView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedMonth: Date = Date()
    @State private var showingExport = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.lg) {
                // Month Selector
                HStack {
                    Button {
                        selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title2)
                            .foregroundColor(.csPrimary)
                    }
                    
                    Spacer()
                    
                    Text(selectedMonth.formatted(.dateTime.month(.wide).year()))
                        .font(.csHeadingMedium)
                    
                    Spacer()
                    
                    Button {
                        let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                        if nextMonth <= Date() {
                            selectedMonth = nextMonth
                        }
                    } label: {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.title2)
                            .foregroundColor(.csPrimary)
                    }
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Summary Cards
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: CSSpacing.md) {
                    MonthlyStatCard(title: "Total Hours", value: "342", icon: "clock.fill", color: .csPrimary)
                    MonthlyStatCard(title: "Shifts Completed", value: "48", icon: "calendar.badge.checkmark", color: .csSuccess)
                    MonthlyStatCard(title: "Medications Given", value: "186", icon: "pills.fill", color: .csSecondary)
                    MonthlyStatCard(title: "Incidents", value: "2", icon: "exclamationmark.triangle.fill", color: .csWarning)
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Caregiver Breakdown
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.sm) {
                        Text("Caregiver Contributions")
                            .font(.csHeadingSmall)
                        
                        CaregiverContributionRow(name: "You", hours: 120, percentage: 0.35, color: .csPrimary)
                        CaregiverContributionRow(name: "Sarah", hours: 98, percentage: 0.29, color: .csSecondary)
                        CaregiverContributionRow(name: "Michael", hours: 72, percentage: 0.21, color: .purple)
                        CaregiverContributionRow(name: "Jennifer", hours: 52, percentage: 0.15, color: .orange)
                    }
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Activity Summary
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.sm) {
                        Text("Activity Highlights")
                            .font(.csHeadingSmall)
                        
                        ActivityHighlightRow(icon: "stethoscope", text: "12 doctor appointments")
                        ActivityHighlightRow(icon: "heart.text.square", text: "45 vital sign readings")
                        ActivityHighlightRow(icon: "figure.walk", text: "28 physical therapy sessions")
                        ActivityHighlightRow(icon: "fork.knife", text: "93 meals prepared")
                    }
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Export Button
                Button {
                    showingExport = true
                } label: {
                    Label("Export as PDF", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CSPrimaryButtonStyle())
                .padding(.horizontal, CSSpacing.md)
            }
            .padding(.vertical, CSSpacing.md)
        }
        .background(Color.csBackground)
        .navigationTitle("Monthly Report")
        .sheet(isPresented: $showingExport) {
            PDFExportView(reportType: .monthly, date: selectedMonth)
        }
    }
}

struct MonthlyStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        CSCard {
            VStack(spacing: CSSpacing.sm) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(color)
                
                Text(value)
                    .font(.csDisplaySmall)
                    .foregroundColor(.csTextPrimary)
                
                Text(title)
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, CSSpacing.sm)
        }
    }
}

struct CaregiverContributionRow: View {
    let name: String
    let hours: Int
    let percentage: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: CSSpacing.xs) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 12, height: 12)
                Text(name)
                    .font(.csBodyMedium)
                Spacer()
                Text("\(hours) hrs")
                    .font(.csBodyMedium)
                    .foregroundColor(.csTextSecondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.csSurfaceSecondary)
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geometry.size.width * percentage, height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding(.vertical, CSSpacing.xxs)
    }
}

struct ActivityHighlightRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: CSSpacing.sm) {
            Image(systemName: icon)
                .foregroundColor(.csPrimary)
                .frame(width: 24)
            Text(text)
                .font(.csBodyMedium)
            Spacer()
        }
    }
}

struct CareBurdenAnalysisView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: CSSpacing.lg) {
                // Overall Score
                CSCard {
                    VStack(spacing: CSSpacing.md) {
                        Text("Care Burden Score")
                            .font(.csHeadingSmall)
                        
                        ZStack {
                            Circle()
                                .stroke(Color.csSurfaceSecondary, lineWidth: 12)
                                .frame(width: 150, height: 150)
                            
                            Circle()
                                .trim(from: 0, to: 0.65)
                                .stroke(
                                    LinearGradient(
                                        colors: [.csSuccess, .csWarning],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                                )
                                .frame(width: 150, height: 150)
                                .rotationEffect(.degrees(-90))
                            
                            VStack {
                                Text("65")
                                    .font(.csDisplayLarge)
                                    .foregroundColor(.csTextPrimary)
                                Text("Moderate")
                                    .font(.csCaption)
                                    .foregroundColor(.csWarning)
                            }
                        }
                        
                        Text("Your care load is moderate. Consider delegating some tasks.")
                            .font(.csBodySmall)
                            .foregroundColor(.csTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CSSpacing.md)
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Burden Factors
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.md) {
                        Text("Contributing Factors")
                            .font(.csHeadingSmall)
                        
                        BurdenFactorRow(factor: "Time Commitment", level: 0.8, description: "40+ hrs/week")
                        BurdenFactorRow(factor: "Physical Demands", level: 0.5, description: "Moderate lifting")
                        BurdenFactorRow(factor: "Emotional Stress", level: 0.6, description: "Some anxiety")
                        BurdenFactorRow(factor: "Sleep Disruption", level: 0.3, description: "Occasional")
                        BurdenFactorRow(factor: "Work-Life Balance", level: 0.7, description: "Affected")
                    }
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Recommendations
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.md) {
                        HStack {
                            Image(systemName: "lightbulb.fill")
                                .foregroundColor(.csWarning)
                            Text("Recommendations")
                                .font(.csHeadingSmall)
                        }
                        
                        RecommendationRow(text: "Schedule regular respite care breaks")
                        RecommendationRow(text: "Join a caregiver support group")
                        RecommendationRow(text: "Delegate weekend shifts to family")
                        RecommendationRow(text: "Consider professional care services")
                    }
                }
                .padding(.horizontal, CSSpacing.md)
                
                // Resources
                CSCard {
                    VStack(alignment: .leading, spacing: CSSpacing.sm) {
                        Text("Helpful Resources")
                            .font(.csHeadingSmall)
                        
                        ResourceLink(title: "Caregiver Self-Care Guide", icon: "heart.fill")
                        ResourceLink(title: "Local Respite Services", icon: "mappin.circle.fill")
                        ResourceLink(title: "Support Groups Near You", icon: "person.3.fill")
                    }
                }
                .padding(.horizontal, CSSpacing.md)
            }
            .padding(.vertical, CSSpacing.md)
        }
        .background(Color.csBackground)
        .navigationTitle("Care Burden")
    }
}

struct BurdenFactorRow: View {
    let factor: String
    let level: Double
    let description: String
    
    var levelColor: Color {
        if level < 0.4 { return .csSuccess }
        if level < 0.7 { return .csWarning }
        return .csDanger
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: CSSpacing.xs) {
            HStack {
                Text(factor)
                    .font(.csBodyMedium)
                Spacer()
                Text(description)
                    .font(.csCaption)
                    .foregroundColor(.csTextSecondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.csSurfaceSecondary)
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(levelColor)
                        .frame(width: geometry.size.width * level, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
}

struct RecommendationRow: View {
    let text: String
    
    var body: some View {
        HStack(spacing: CSSpacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.csSuccess)
            Text(text)
                .font(.csBodyMedium)
        }
    }
}

struct ResourceLink: View {
    let title: String
    let icon: String
    
    var body: some View {
        Button {
            // Open resource
        } label: {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.csPrimary)
                Text(title)
                    .font(.csBodyMedium)
                    .foregroundColor(.csTextPrimary)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption)
                    .foregroundColor(.csTextTertiary)
            }
            .padding(CSSpacing.sm)
            .background(Color.csSurfaceSecondary.opacity(0.5))
            .cornerRadius(CSRadius.small)
        }
    }
}

// MARK: - PDF Export View

struct PDFExportView: View {
    enum ReportType: String {
        case weekly = "Weekly"
        case monthly = "Monthly"
    }
    
    let reportType: ReportType
    let date: Date
    
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var includeVitals = true
    @State private var includeMedications = true
    @State private var includeIncidents = true
    @State private var includeNotes = true
    @State private var isExporting = false
    @State private var showingShareSheet = false
    @State private var pdfURL: URL?
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Report Details") {
                    HStack {
                        Text("Report Type")
                        Spacer()
                        Text("\(reportType.rawValue) Report")
                            .foregroundColor(.csTextSecondary)
                    }
                    
                    HStack {
                        Text("Period")
                        Spacer()
                        Text(date.formatted(.dateTime.month().year()))
                            .foregroundColor(.csTextSecondary)
                    }
                }
                
                Section("Include in Report") {
                    Toggle("Vital Signs", isOn: $includeVitals)
                    Toggle("Medications", isOn: $includeMedications)
                    Toggle("Incidents", isOn: $includeIncidents)
                    Toggle("Care Notes", isOn: $includeNotes)
                }
                
                Section {
                    Button {
                        exportPDF()
                    } label: {
                        HStack {
                            Spacer()
                            if isExporting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                            } else {
                                Label("Generate PDF", systemImage: "doc.fill")
                            }
                            Spacer()
                        }
                    }
                    .disabled(isExporting)
                }
            }
            .navigationTitle("Export Report")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let url = pdfURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }
    
    private func exportPDF() {
        isExporting = true
        
        Task {
            let url = await generatePDF()
            await MainActor.run {
                pdfURL = url
                isExporting = false
                showingShareSheet = true
            }
        }
    }
    
    private func generatePDF() async -> URL {
        let format = UIGraphicsPDFRendererFormat()
        let pageWidth: CGFloat = 612 // Letter size
        let pageHeight: CGFloat = 792
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let margin: CGFloat = 50
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let fileName = "CareSync_\(reportType.rawValue)_Report_\(date.formatted(.dateTime.year().month())).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        try? renderer.writePDF(to: url) { context in
            context.beginPage()
            
            var yPosition: CGFloat = margin
            
            // Title
            let titleFont = UIFont.boldSystemFont(ofSize: 24)
            let title = "CareSync \(reportType.rawValue) Care Report"
            let titleAttributes: [NSAttributedString.Key: Any] = [.font: titleFont]
            title.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: titleAttributes)
            yPosition += 40
            
            // Date range
            let dateFont = UIFont.systemFont(ofSize: 14)
            let dateText = "Report Period: \(date.formatted(.dateTime.month(.wide).year()))"
            dateText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: dateFont, .foregroundColor: UIColor.gray])
            yPosition += 30
            
            // Generated date
            let generatedText = "Generated: \(Date().formatted(date: .long, time: .shortened))"
            generatedText.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: dateFont, .foregroundColor: UIColor.gray])
            yPosition += 40
            
            // Summary section
            let sectionFont = UIFont.boldSystemFont(ofSize: 18)
            "Summary".draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: sectionFont])
            yPosition += 30
            
            let bodyFont = UIFont.systemFont(ofSize: 12)
            let summaryLines = [
                "• Total Care Hours: 342 hours",
                "• Shifts Completed: 48",
                "• Medications Administered: 186",
                "• Incidents Reported: 2",
                "• Appointments Attended: 12"
            ]
            
            for line in summaryLines {
                line.draw(at: CGPoint(x: margin + 20, y: yPosition), withAttributes: [.font: bodyFont])
                yPosition += 20
            }
            yPosition += 20
            
            // Medications section
            if includeMedications {
                "Medications".draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: sectionFont])
                yPosition += 30
                
                let meds = [
                    "• Metformin 500mg - Twice daily - 100% compliance",
                    "• Lisinopril 10mg - Once daily - 98% compliance",
                    "• Aspirin 81mg - Once daily - 100% compliance"
                ]
                
                for med in meds {
                    med.draw(at: CGPoint(x: margin + 20, y: yPosition), withAttributes: [.font: bodyFont])
                    yPosition += 20
                }
                yPosition += 20
            }
            
            // Vitals section
            if includeVitals {
                "Vital Signs Overview".draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: sectionFont])
                yPosition += 30
                
                let vitals = [
                    "• Blood Pressure: Average 128/82 mmHg (Normal)",
                    "• Heart Rate: Average 72 bpm (Normal)",
                    "• Blood Sugar: Average 112 mg/dL (Pre-diabetic range)",
                    "• Weight: Stable at 165 lbs"
                ]
                
                for vital in vitals {
                    vital.draw(at: CGPoint(x: margin + 20, y: yPosition), withAttributes: [.font: bodyFont])
                    yPosition += 20
                }
                yPosition += 20
            }
            
            // Incidents section
            if includeIncidents {
                "Incidents".draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: sectionFont])
                yPosition += 30
                
                let incidents = [
                    "• Dec 15 - Minor confusion episode, resolved in 10 minutes",
                    "• Dec 22 - Near fall in bathroom, grab bar installed"
                ]
                
                for incident in incidents {
                    incident.draw(at: CGPoint(x: margin + 20, y: yPosition), withAttributes: [.font: bodyFont])
                    yPosition += 20
                }
                yPosition += 20
            }
            
            // Caregiver contributions
            "Caregiver Contributions".draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: sectionFont])
            yPosition += 30
            
            let contributions = [
                "• You: 120 hours (35%)",
                "• Sarah: 98 hours (29%)",
                "• Michael: 72 hours (21%)",
                "• Jennifer: 52 hours (15%)"
            ]
            
            for contribution in contributions {
                contribution.draw(at: CGPoint(x: margin + 20, y: yPosition), withAttributes: [.font: bodyFont])
                yPosition += 20
            }
            yPosition += 30
            
            // Notes section
            if includeNotes {
                "Notes & Observations".draw(at: CGPoint(x: margin, y: yPosition), withAttributes: [.font: sectionFont])
                yPosition += 30
                
                let notes = "Overall, care recipient has maintained stable health this period. Mobility has improved with daily exercises. Appetite remains good with regular meal intake. Recommend follow-up with cardiologist for blood pressure monitoring."
                
                let notesRect = CGRect(x: margin + 20, y: yPosition, width: pageWidth - 2 * margin - 20, height: 100)
                notes.draw(in: notesRect, withAttributes: [.font: bodyFont])
                yPosition += 80
            }
            
            // Footer
            let footerY = pageHeight - margin
            let footerText = "Generated by CareSync - Family Caregiver Coordination"
            footerText.draw(at: CGPoint(x: margin, y: footerY), withAttributes: [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.lightGray])
        }
        
        return url
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct NotificationSettingsView: View {
    @AppStorage("notifyShiftReminders") private var shiftReminders = true
    @AppStorage("notifyMedications") private var medications = true
    @AppStorage("notifyHandoffs") private var handoffs = true
    @AppStorage("notifyEmergency") private var emergency = true
    
    var body: some View {
        Form {
            Section("Alerts") {
                Toggle("Shift Reminders", isOn: $shiftReminders)
                Toggle("Medication Alerts", isOn: $medications)
                Toggle("Handoff Reminders", isOn: $handoffs)
            }
            
            Section("Emergency") {
                Toggle("Emergency SOS Alerts", isOn: $emergency)
                    .tint(.csDanger)
            }
        }
        .navigationTitle("Notifications")
    }
}

struct AppearanceSettingsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Form {
            Section("Theme") {
                Toggle("Dark Mode", isOn: $appState.isDarkMode)
            }
            
            Section("Accessibility") {
                Toggle("Large Text", isOn: $appState.useLargeText)
            }
        }
        .navigationTitle("Appearance")
    }
}

struct PrivacySecurityView: View {
    @AppStorage("useBiometrics") private var useBiometrics = false
    
    var body: some View {
        Form {
            Section("Security") {
                Toggle("Face ID / Touch ID", isOn: $useBiometrics)
            }
            
            Section("Data") {
                NavigationLink("Privacy Policy") {
                    Text("Privacy Policy Content")
                }
                NavigationLink("Terms of Service") {
                    Text("Terms of Service Content")
                }
            }
        }
        .navigationTitle("Privacy & Security")
    }
}

struct ProfileView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        Form {
            Section("Your Profile") {
                if let caregiver = dataManager.fetchCurrentCaregiver() {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(caregiver.name ?? "Not set")
                            .foregroundColor(.csTextSecondary)
                    }
                    HStack {
                        Text("Role")
                        Spacer()
                        Text(caregiver.role ?? "Caregiver")
                            .foregroundColor(.csTextSecondary)
                    }
                }
            }
        }
        .navigationTitle("Profile")
    }
}

struct CareRecipientSettingsView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        Form {
            Section("Care Recipient") {
                if let recipient = dataManager.fetchCareRecipients().first {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(recipient.name ?? "Not set")
                            .foregroundColor(.csTextSecondary)
                    }
                    HStack {
                        Text("Care Level")
                        Spacer()
                        Text(recipient.careLevel ?? "Not set")
                            .foregroundColor(.csTextSecondary)
                    }
                }
            }
        }
        .navigationTitle("Care Recipient")
    }
}

struct HelpCenterView: View {
    var body: some View {
        List {
            Section("Getting Started") {
                NavigationLink("Setting up your care circle") {
                    Text("Tutorial content")
                }
                NavigationLink("Scheduling shifts") {
                    Text("Tutorial content")
                }
                NavigationLink("Managing medications") {
                    Text("Tutorial content")
                }
            }
            
            Section("FAQs") {
                NavigationLink("How do invites work?") {
                    Text("FAQ content")
                }
                NavigationLink("How is data synced?") {
                    Text("FAQ content")
                }
            }
        }
        .navigationTitle("Help Center")
    }
}

struct AboutView: View {
    var body: some View {
        VStack(spacing: CSSpacing.lg) {
            Spacer()
            
            Image(systemName: "heart.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.csPrimary)
            
            Text("CareSync")
                .font(.csDisplayMedium)
            
            Text("Family Caregiver Coordination")
                .font(.csBodyMedium)
                .foregroundColor(.csTextSecondary)
            
            Text("Version 1.0.0")
                .font(.csCaption)
                .foregroundColor(.csTextTertiary)
            
            Spacer()
            
            Text("Made with ❤️ for caregivers everywhere")
                .font(.csCaption)
                .foregroundColor(.csTextTertiary)
                .padding(.bottom, CSSpacing.xl)
        }
        .frame(maxWidth: .infinity)
        .background(Color.csBackground)
        .navigationTitle("About")
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        MoreHubView()
            .environmentObject(AppState())
            .environmentObject(SubscriptionManager.shared)
    }
}
