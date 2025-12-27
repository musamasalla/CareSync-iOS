# CareSync - Family Caregiver Coordination

A comprehensive iOS app for coordinating family caregiving responsibilities, built with SwiftUI and CloudKit.

## Overview

CareSync helps families coordinate care for elderly parents or loved ones by providing:
- **Shift Scheduling** - Weekly/monthly calendar with drag-and-drop assignment
- **Medication Management** - Reminders, logging, and refill tracking
- **Handoff Reports** - Seamless communication between caregivers
- **Health Tracking** - Vital signs with charts and abnormal alerts
- **Emergency SOS** - One-tap emergency alerts to all family members

## App Structure

```
CareSync/
├── App/
│   └── AppState.swift          # Global app state management
├── Models/
│   └── CoreDataModels.swift    # Core Data entities
├── Services/
│   ├── DataManager.swift       # Core Data operations
│   ├── NotificationManager.swift   # Local/push notifications
│   ├── SubscriptionManager.swift   # Premium/free tier handling
│   ├── BiometricAuthService.swift  # Face ID/Touch ID
│   ├── CalendarService.swift       # EventKit integration
│   ├── OfflineSyncManager.swift    # Network monitoring & sync
│   └── AccessibilityManager.swift  # Accessibility features
├── Views/
│   ├── Onboarding/             # 4-screen onboarding flow
│   ├── Schedule/               # Weekly/Monthly calendar
│   ├── Today/                  # Current shift & handoff
│   ├── Meds/                   # Medication management
│   ├── Family/                 # Care circle & group chat
│   ├── Health/                 # Vital signs tracking
│   ├── Appointments/           # Medical appointments
│   ├── Emergency/              # SOS & incident reporting
│   ├── More/                   # Settings, reports, premium
│   └── Components/             # Reusable UI components
├── Widget/                     # Home screen widgets (3 sizes)
└── Watch App/                  # Apple Watch companion
```

## Core Data Models

| Entity | Description |
|--------|-------------|
| CareRecipient | The person receiving care |
| Caregiver | Family members providing care |
| Shift | Scheduled care shifts |
| Medication | Medications with schedules |
| MedicationLog | Medication administration logs |
| Appointment | Doctor appointments |
| HandoffReport | Shift handoff notes |
| VitalSign | Health vitals tracking |
| Incident | Incident reports |
| Announcement | Care circle announcements |
| CareTask | Daily recurring tasks |
| MedicalContact | Doctors/pharmacies |

## Features

### Free Tier
- 1 care recipient
- 3 care circle members
- 7-day calendar view
- 30-day history
- Basic medication list

### Premium ($9.99/month or $99.99/year)
- Unlimited care recipients
- Unlimited care circle members
- 365-day calendar view
- Unlimited history
- Medication alerts & reminders
- Vital signs tracking with charts
- Group chat
- PDF report export
- Photo documentation
- CloudKit sync

## Technical Stack

- **UI Framework**: SwiftUI
- **Data Persistence**: Core Data + CloudKit
- **Notifications**: UserNotifications
- **Calendar**: EventKit
- **Charts**: Swift Charts
- **Authentication**: LocalAuthentication (Face ID/Touch ID)
- **Networking**: Network framework (NWPathMonitor)
- **Payments**: StoreKit 2

## Build Requirements

- Xcode 15+
- iOS 16+
- watchOS 9+
- Apple Developer account (for CloudKit)

## Installation

1. Clone the repository
2. Open `CareSync - Family Caregiver Coordination.xcodeproj`
3. Configure signing & capabilities
4. Build and run on simulator or device

## Extensions

### Widget
Three sizes showing:
- **Small**: Next medication due
- **Medium**: Current shift + next medications
- **Large**: Full day overview

### Watch App
- Medication list with overdue alerts
- Current shift status
- Quick actions (Mark medication, SOS)

## Design System

The app uses a custom design system:
- **Colors**: Calming blue/green palette with semantic colors
- **Typography**: Large, readable fonts (accessibility-first)
- **Spacing**: Consistent spacing tokens
- **Components**: CSCard, CSButton, CSTextField, etc.

## Privacy & Security

- Face ID/Touch ID protection
- CloudKit encryption
- HIPAA considerations
- Role-based permissions

## License

Proprietary - All rights reserved

## Version History

### v1.0.0 (Current)
- Initial release
- All core features implemented
- Widget & Watch app included
