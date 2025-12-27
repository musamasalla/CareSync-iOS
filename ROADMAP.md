# CareSync v1.1 Roadmap

## Release Timeline
**Target Release**: Q1 2025

---

## Phase 1: Critical Gaps (Sprint 1-2)

### 1.1 GPS Location for Emergency SOS
**Priority**: 🔴 High  
**Effort**: 2 days

Add CoreLocation to capture and send location with SOS alerts.

**Tasks**:
- [ ] Add CoreLocation framework
- [ ] Request location permissions in onboarding
- [ ] Capture location when SOS triggered
- [ ] Include Google Maps/Apple Maps link in notification
- [ ] Show location in SOS confirmation screen

**Files to modify**:
- `EmergencyViews.swift` - Add LocationManager
- `NotificationManager.swift` - Include location in payload
- `Info.plist` - Location usage description

---

### 1.2 Medication Interaction Checker (Premium)
**Priority**: 🔴 High  
**Effort**: 5 days

Alert users when medications may have dangerous interactions.

**Tasks**:
- [ ] Research drug interaction APIs (DrugBank, RxNav, OpenFDA)
- [ ] Create `DrugInteractionService.swift`
- [ ] Check interactions when adding new medication
- [ ] Display warning alert with interaction details
- [ ] Allow user to acknowledge and proceed
- [ ] Log acknowledged interactions

**Files to create**:
- `Services/DrugInteractionService.swift`

**Files to modify**:
- `MedicationViews.swift` - Add interaction check UI
- `SubscriptionManager.swift` - Gate behind premium

---

## Phase 2: User-Requested Features (Sprint 3-4)

### 2.1 Voice Memos for Incidents
**Priority**: 🟡 Medium  
**Effort**: 3 days

Allow audio recording for incident reports and handoff notes.

**Tasks**:
- [ ] Add AVFoundation for audio recording
- [ ] Create `AudioRecorderView` component
- [ ] Save audio to local storage
- [ ] Sync audio files via CloudKit
- [ ] Playback UI for recorded memos

**Files to create**:
- `Services/AudioService.swift`
- `Views/Components/AudioRecorderView.swift`

---

### 2.2 Private Notes
**Priority**: 🟡 Medium  
**Effort**: 2 days

Notes visible only to primary caregiver.

**Tasks**:
- [ ] Add `isPrivate` flag to Announcement entity
- [ ] Create private notes section in Family tab
- [ ] Filter notes based on current user's role
- [ ] Show lock icon on private notes

**Files to modify**:
- `CoreDataModels.swift` - Add isPrivate field
- `FamilyViews.swift` - Add private notes section
- `DataManager.swift` - Filter private notes

---

### 2.3 Holiday Conflict Detection
**Priority**: 🟡 Medium  
**Effort**: 2 days

Warn when shifts overlap with holidays.

**Tasks**:
- [ ] Create holiday calendar (US holidays initially)
- [ ] Check shift dates against holidays
- [ ] Show warning badge on conflicting shifts
- [ ] Add "Holiday Schedule" mode for recurring shifts

**Files to create**:
- `Services/HolidayService.swift`

**Files to modify**:
- `WeeklyCalendarView.swift` - Show holiday indicators
- `CreateShiftView.swift` - Holiday conflict warning

---

## Phase 3: Enhanced Experience (Sprint 5-6)

### 3.1 Rich Media in Group Chat
**Priority**: 🟢 Low  
**Effort**: 4 days

Photos and voice messages in chat.

**Tasks**:
- [ ] Add PhotosPicker to chat
- [ ] Add voice recording button
- [ ] Store media in CloudKit
- [ ] Display images inline in chat
- [ ] Audio playback in chat bubbles

**Files to modify**:
- `FamilyViews.swift` - Update GroupChatView
- Create CoreData entity for ChatMessage with media

---

### 3.2 Caregiver Burnout Tracker
**Priority**: 🟢 Low  
**Effort**: 3 days

Track hours and warn about overwork.

**Tasks**:
- [ ] Calculate weekly/monthly hours per caregiver
- [ ] Set threshold (e.g., 40 hrs/week warning)
- [ ] Show burnout warning in app
- [ ] Weekly notification: "You've worked X hours - remember self-care"
- [ ] Suggest redistributing shifts

**Files to create**:
- `Views/More/BurnoutTrackerView.swift`

**Files to modify**:
- `NotificationManager.swift` - Add burnout notifications
- `MoreView.swift` - Add burnout tracker link

---

### 3.3 Siri Shortcuts
**Priority**: 🟢 Low  
**Effort**: 3 days

Voice commands for common actions.

**Shortcuts**:
- "Who's on shift today?"
- "When is the next medication?"
- "Mark medication as given"
- "Start handoff report"

**Tasks**:
- [ ] Add App Intents framework
- [ ] Create `ShiftIntent`, `MedicationIntent`
- [ ] Donate shortcuts to Siri
- [ ] Handle shortcut execution

**Files to create**:
- `Intents/` folder with intent definitions

---

## Phase 4: Growth Features (Sprint 7-8)

### 4.1 Care Recipient Profile Photo Sync
**Priority**: 🟢 Low  
**Effort**: 1 day

Show care recipient photo across app consistently.

---

### 4.2 Multiple Language Support
**Priority**: 🟡 Medium  
**Effort**: 5 days

Localization for Spanish, French, Mandarin.

**Tasks**:
- [ ] Extract all strings to Localizable.strings
- [ ] Create Spanish translation
- [ ] Create French translation
- [ ] Create Mandarin translation
- [ ] Test RTL layout (if adding Arabic)

---

### 4.3 Export to Apple Health
**Priority**: 🟢 Low  
**Effort**: 3 days

Write vital signs to HealthKit.

**Tasks**:
- [ ] Add HealthKit capability
- [ ] Map vital types to HKQuantityType
- [ ] Export option in Vitals view
- [ ] Request HealthKit permissions

---

### 4.4 Family Billing Split (Premium)
**Priority**: 🟢 Low  
**Effort**: 4 days

Allow family members to split subscription cost.

**Tasks**:
- [ ] Create family group subscription
- [ ] Invite flow for cost sharing
- [ ] Payment splitting logic
- [ ] In-app management of contributors

---

## Technical Improvements

### Performance
- [ ] Lazy load heavy views (charts, reports)
- [ ] Image caching for medications/photos
- [ ] Background refresh optimization
- [ ] Reduce app launch time

### Testing
- [ ] Add unit tests for DataManager
- [ ] Add unit tests for SubscriptionManager
- [ ] UI tests for critical flows (onboarding, medication, SOS)
- [ ] Snapshot tests for design consistency

### Analytics
- [ ] Add analytics SDK (privacy-focused)
- [ ] Track feature usage
- [ ] Monitor crash-free sessions
- [ ] Conversion funnel: trial → premium

---

## Version Summary

| Version | Focus | Target |
|---------|-------|--------|
| v1.0 | Core features release | Current |
| v1.1 | Bug fixes, GPS, interactions | +4 weeks |
| v1.2 | Voice, private notes, holidays | +8 weeks |
| v2.0 | Rich chat, Siri, localization | +16 weeks |

---

## Success Metrics

| Metric | v1.0 Baseline | v1.1 Target |
|--------|---------------|-------------|
| App Store Rating | - | 4.5+ |
| Trial to Premium | - | 15% |
| Daily Active Users | - | Track |
| Avg Handoff Time | - | <60s |
| Medication Compliance | - | 90%+ |
